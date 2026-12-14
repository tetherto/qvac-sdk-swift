"""Prepare verified release PRs and drafts. Never merge, publish, or create tags."""
import base64
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

REPOSITORY = "tetherto/qvac-sdk-swift"
SOURCE_REPOSITORY = "tetherto/qvac"
VERSION_RE = re.compile(r"[0-9]+\.[0-9]+\.[0-9]+")
SHA_RE = re.compile(r"[0-9a-f]{40}")


class ReleaseError(Exception):
    pass


def require(condition, message):
    if not condition:
        raise ReleaseError(message)


def command(args, *, cwd=None, env=None, input_text=None):
    result = subprocess.run(args, cwd=cwd, env=env, input=input_text,
                            text=True, capture_output=True, check=False)
    if result.returncode:
        raise ReleaseError(args[0] + " failed: " + result.stderr.strip())
    return result.stdout.strip()


def api(endpoint, method="GET", payload=None, fields=(), paginate=False):
    args = ["gh", "api", endpoint, "--method", method]
    if paginate:
        args += ["--paginate", "--slurp"]
    for field in fields:
        args += ["-f", field]
    if payload is not None:
        args += ["--input", "-"]
    return json.loads(command(args, input_text=json.dumps(payload) if payload is not None else None))


def validate_pr(pr, version):
    require(pr["head"]["repo"]["full_name"] == REPOSITORY, "release PR must come from this repository")
    require(pr["base"]["repo"]["full_name"] == REPOSITORY and pr["base"]["ref"] == "main", "release PR must target main")
    require(pr["head"]["ref"] == "release/" + version, "unexpected release branch")
    require(SHA_RE.fullmatch(pr["head"]["sha"]) is not None, "invalid PR head SHA")


class Flow:
    def __init__(self, repo, package, version, source_commit):
        require(VERSION_RE.fullmatch(version) is not None, "version must be x.y.z")
        require(SHA_RE.fullmatch(source_commit) is not None, "source commit must be a full SHA")
        require(os.environ.get("GITHUB_REPOSITORY") == REPOSITORY, "unexpected repository")
        self.repo, self.package = Path(repo).resolve(), Path(package).resolve()
        self.version, self.source = version, source_commit
        self.branch = "release/" + version
        require(self.git("rev-parse", "--show-toplevel") == str(self.repo), "must run at checkout root")
        require(self.git("config", "--get", "remote.origin.url") in
                ("https://github.com/" + REPOSITORY, "https://github.com/" + REPOSITORY + ".git"), "unexpected origin")

    def git(self, *args, extra_env=None):
        return command(["git", *args], cwd=self.repo, env=dict(os.environ, **(extra_env or {})))

    def assemble(self):
        require((self.package / "Package.swift").is_file(), "verified package is missing Package.swift")
        require(not any((self.package / name).exists() for name in (".git", ".github")), "package contains a reserved directory")
        require(not any(p.is_symlink() for p in self.package.rglob("*")), "package contains a symbolic link")
        require(self.package != self.repo and self.repo not in self.package.parents
                and self.package not in self.repo.parents, "package must be outside the checkout")
        for path in self.repo.iterdir():
            if path.name not in (".git", ".github"):
                if path.is_dir() and not path.is_symlink():
                    shutil.rmtree(path)
                else:
                    path.unlink()
        for path in self.package.iterdir():
            target = self.repo / path.name
            if path.is_dir():
                shutil.copytree(path, target)
            else:
                shutil.copy2(path, target)
        # Build the index from raw archive blobs: .gitignore, attributes and
        # checkout filters must not omit files or change their bytes/modes.
        protected = self.entries("HEAD")
        protected = {name: value for name, value in protected.items() if name.startswith(".github/")}
        self.git("read-tree", "--empty")
        self.package_entries = {}
        for path in sorted(self.package.rglob("*")):
            if not path.is_file():
                continue
            name = path.relative_to(self.package).as_posix()
            data = path.read_bytes()
            expected = hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()
            blob = self.git("hash-object", "-w", "--no-filters", "--", str(path))
            require(blob == expected, "Git changed archive bytes")
            mode = "100755" if path.stat().st_mode & 0o111 else "100644"
            self.package_entries[name] = (mode, "blob", blob)
        for name, (mode, _, blob) in {**protected, **self.package_entries}.items():
            self.git("update-index", "--add", "--cacheinfo", mode, blob, name)
        indexed = self.entries(self.git("write-tree"))
        require(indexed == {**protected, **self.package_entries}, "archive/index mismatch")

    def entries(self, ref):
        entries = {}
        for record in self.git("ls-tree", "-r", "-z", ref).split("\0"):
            if record:
                metadata, name = record.split("\t", 1)
                entries[name] = tuple(metadata.split())
        return entries

    def check_tree(self, sha):
        require(SHA_RE.fullmatch(sha) is not None, "invalid release commit SHA")
        actual = {name: value for name, value in self.entries(sha).items() if not name.startswith(".github/")}
        require(actual == self.package_entries,
                "commit contents differ from the attested package")

    def check_source(self, sha):
        require(self.git("log", "-1", "--format=%(trailers:key=Source,valueonly)", sha) == SOURCE_REPOSITORY + "@" + self.source,
                "release branch records another source commit")

    def tag_target(self):
        refs = self.git("ls-remote", "--tags", "origin", "refs/tags/" + self.version, "refs/tags/" + self.version + "^{}")
        if not refs:
            return None
        parsed = dict(line.split()[::-1] for line in refs.splitlines())
        require(set(parsed) <= {"refs/tags/" + self.version, "refs/tags/" + self.version + "^{}"}, "unexpected tag response")
        target = parsed.get("refs/tags/" + self.version + "^{}", parsed.get("refs/tags/" + self.version))
        require(target is not None and SHA_RE.fullmatch(target) is not None, "invalid tag target")
        return target

    def prepare(self):
        prs = api("repos/" + REPOSITORY + "/pulls", fields=("head=tetherto:" + self.branch, "base=main", "state=all", "per_page=100"))
        require(isinstance(prs, list) and len(prs) <= 1, "multiple release PRs need manual reconciliation")
        pr = prs[0] if prs else None
        if pr:
            validate_pr(pr, self.version)
            if pr.get("merged_at"):
                return self.draft(pr["number"])
            require(pr["state"] == "open", "release PR was closed without merging")
        self.assemble()
        tagged = self.tag_target()
        if tagged:
            self.check_source(tagged)
            self.check_tree(tagged)
            self.git("merge-base", "--is-ancestor", tagged, "origin/main")
            return {"state": "tagged", "sha": tagged}
        remote = self.git("ls-remote", "--heads", "origin", "refs/heads/" + self.branch)
        if remote:
            fields = remote.split()
            require(len(fields) == 2 and fields[1] == "refs/heads/" + self.branch and SHA_RE.fullmatch(fields[0]), "invalid release branch response")
            self.git("fetch", "--no-tags", "origin", "refs/heads/" + self.branch)
            head = self.git("rev-parse", "FETCH_HEAD^{commit}")
            require(head == fields[0], "release branch changed during observation")
            self.check_source(head)
            self.check_tree(head)
            self.git("merge-base", "--is-ancestor", head + "^", "origin/main")
            require(not self.git("diff", head + "^", head, "--", ".github"), "release branch changes .github")
            if pr:
                require(pr["head"]["sha"] == head, "PR head changed during observation")
        else:
            require(pr is None, "open PR has no release branch")
            self.git("switch", "-c", self.branch)
            bot = api("users/github-actions[bot]")
            require(type(bot["id"]) is int and bot["id"] > 0, "invalid bot identity")
            identity = {"GIT_AUTHOR_NAME": "github-actions[bot]", "GIT_COMMITTER_NAME": "github-actions[bot]"}
            email = str(bot["id"]) + "+github-actions[bot]@users.noreply.github.com"
            identity.update(GIT_AUTHOR_EMAIL=email, GIT_COMMITTER_EMAIL=email)
            self.git("commit", "--quiet", "--allow-empty", "-m", "Release " + self.version,
                     "-m", "Source: " + SOURCE_REPOSITORY + "@" + self.source, extra_env=identity)
            head = self.git("rev-parse", "HEAD")
            auth = base64.b64encode(("x-access-token:" + os.environ["GH_TOKEN"]).encode()).decode()
            print("::add-mask::" + auth)
            # An empty expected value is an absent-ref CAS, never permission to
            # replace an existing branch, even if it could fast-forward.
            self.git("push", "--force-with-lease=refs/heads/" + self.branch + ":", "origin",
                     "HEAD:refs/heads/" + self.branch, extra_env={
                "GIT_CONFIG_COUNT": "1", "GIT_CONFIG_KEY_0": "http.https://github.com/.extraheader",
                "GIT_CONFIG_VALUE_0": "AUTHORIZATION: basic " + auth})
        if pr:
            url = pr["html_url"]
        else:
            body = self.repo.parent / "release-pr-body.md"
            body.write_text("Verified Swift package from " + SOURCE_REPOSITORY + "@" + self.source +
                            ".\n\nThe release team must review and merge this PR. After merge, the workflow prepares a draft on the merged commit; the release team publishes it.\n\nSource: " + SOURCE_REPOSITORY + "@" + self.source + "\n")
            url = command(["gh", "pr", "create", "--repo", REPOSITORY, "--base", "main", "--head", self.branch,
                           "--title", "Release " + self.version, "--body-file", str(body)])
        require(re.fullmatch(r"https://github\.com/tetherto/qvac-sdk-swift/pull/[0-9]+", url) is not None, "unexpected PR URL")
        return {"state": "pr", "url": url, "sha": head}

    def draft(self, number):
        require(type(number) is int and number > 0, "invalid PR number")
        pr = api("repos/" + REPOSITORY + "/pulls/" + str(number))
        validate_pr(pr, self.version)
        require(pr.get("merged") is True and pr.get("merged_at") and pr["state"] == "closed", "PR is not merged")
        merged, head = pr["merge_commit_sha"], pr["head"]["sha"]
        require(SHA_RE.fullmatch(merged) is not None, "invalid merge SHA")
        self.git("fetch", "--no-tags", "origin", "refs/pull/" + str(number) + "/head")
        require(self.git("rev-parse", "FETCH_HEAD^{commit}") == head, "PR head changed during observation")
        self.git("merge-base", "--is-ancestor", merged, "origin/main")
        self.assemble()
        self.check_source(head)
        self.check_tree(head)
        self.check_tree(merged)
        tagged = self.tag_target()
        if tagged:
            require(tagged == merged, "existing tag points to another commit")
        expected = {"tag_name": self.version, "target_commitish": merged, "name": self.version,
                    "draft": True, "prerelease": False,
                    "body": "QVAC Swift SDK " + self.version + ".\n\nRelease PR: " + pr["html_url"] +
                    "\nMerged commit: " + merged + "\nSource: " + SOURCE_REPOSITORY + "@" + self.source}
        pages = api("repos/" + REPOSITORY + "/releases", fields=("per_page=100",), paginate=True)
        releases = [release for page in pages for release in page if release["tag_name"] == self.version]
        require(len(releases) <= 1, "multiple releases claim this version")
        if releases and releases[0].get("draft") is False and tagged == merged:
            return {"state": "published", "sha": merged, "url": releases[0]["html_url"]}
        release = releases[0] if releases else api("repos/" + REPOSITORY + "/releases", "POST", expected)
        require(all(type(release.get(k)) is type(v) and release[k] == v for k, v in expected.items())
                and release.get("assets") == [] and type(release.get("id")) is int,
                "existing draft differs; reconcile manually without publishing")
        require(self.tag_target() == tagged, "tag changed while preparing the draft; verify it manually")
        return {"state": "draft", "url": release["html_url"], "sha": merged, "release_id": release["id"]}


def resolve_inputs():
    require(os.environ.get("GITHUB_REPOSITORY") == REPOSITORY, "unexpected repository")
    event = json.loads(Path(os.environ["GITHUB_EVENT_PATH"]).read_text())
    if os.environ["GITHUB_EVENT_NAME"] == "workflow_dispatch":
        version, number, mode = event["inputs"]["version"], "", "prepare"
    else:
        require(os.environ["GITHUB_EVENT_NAME"] == "pull_request_target" and event["action"] == "closed", "unexpected event")
        number = event["pull_request"]["number"]
        require(type(number) is int and number > 0, "invalid PR number")
        pr = api("repos/" + REPOSITORY + "/pulls/" + str(number))
        version = pr["head"]["ref"].removeprefix("release/")
        validate_pr(pr, version)
        require(pr.get("merged") is True and pr.get("merged_at"), "PR is not merged")
        mode = "draft"
    require(VERSION_RE.fullmatch(version) is not None, "version must be x.y.z")
    with Path(os.environ["GITHUB_OUTPUT"]).open("a") as output:
        output.write("version=" + version + "\nmode=" + mode + "\npr_number=" + str(number) + "\n")


def main():
    if sys.argv[1] == "resolve":
        resolve_inputs()
        return
    flow = Flow(Path.cwd(), Path.cwd().parent / "package", os.environ["VERSION"], os.environ["COMMIT"])
    result = flow.prepare() if sys.argv[1] == "prepare" else flow.draft(int(os.environ["PR_NUMBER"]))
    with Path(os.environ["GITHUB_STEP_SUMMARY"]).open("a") as summary:
        summary.write("## Swift " + flow.version + "\n\n" + result["state"] + ": " + result.get("url", "") +
                      "\n\nCommit: `" + result["sha"] + "`\n\nThe release team must verify the version and merged commit before publishing.\n")
        if "release_id" in result:
            summary.write("\nDraft release ID: `" + str(result["release_id"]) + "`\n")


if __name__ == "__main__":
    try:
        main()
    except (ReleaseError, KeyError, ValueError, OSError) as error:
        print("::error::" + str(error), file=sys.stderr)
        sys.exit(1)
