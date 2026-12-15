"""Offline release tests: real Git in disposable fixtures; GitHub calls are mocked."""
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "release.py"
REPOSITORY = "tetherto/qvac-sdk-swift"
VERSION = "1.2.3"
SOURCE = "a" * 40
BRANCH = "release/" + VERSION
GIT = shutil.which("git")
sys.dont_write_bytecode = True


class ReleaseTests(unittest.TestCase):
    def setUp(self):
        self.assertTrue(SCRIPT.is_file(), "release helper must exist")
        spec = importlib.util.spec_from_file_location("release_flow", SCRIPT)
        self.module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(self.module)
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.remote = self.root / "remote.git"
        self.repo = self.root / "repo"
        self.package = self.root / "package"
        self.package.mkdir()
        (self.package / "Package.swift").write_text("// verified package\n")
        self.env = {"PATH": os.environ["PATH"], "HOME": str(self.root),
                    "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_NOSYSTEM": "1",
                    "GH_TOKEN": "fixture-token", "GITHUB_REPOSITORY": REPOSITORY,
                    "GITHUB_REF": "refs/heads/main",
                    "GITHUB_STEP_SUMMARY": str(self.root / "summary")}
        self.git("init", "--bare", str(self.remote))
        self.git("init", "-b", "main", str(self.repo))
        self.git("config", "user.name", "fixture")
        self.git("config", "user.email", "fixture@localhost")
        (self.repo / ".github").mkdir()
        (self.repo / ".github" / "sentinel").write_text("protected workflow\n")
        (self.repo / "README.md").write_text("old package\n")
        self.git("add", ".")
        self.git("commit", "-m", "Initial")
        self.git("remote", "add", "origin", str(self.remote))
        self.git("push", "origin", "main")
        self.git("fetch", "origin", "main")
        self.main = self.git("rev-parse", "HEAD")
        self.git("remote", "set-url", "origin", "https://github.com/" + REPOSITORY + ".git")
        self.prs = []
        self.releases = []
        self.calls = []
        self.fail_api = False
        self.fail_create = False
        self.race_branch = False
        self.original_command = self.module.command
        self.patch_env = patch.dict(os.environ, self.env, clear=True)
        self.patch_env.start()
        self.addCleanup(self.patch_env.stop)
        self.mock = patch.object(self.module, "command", side_effect=self.command)
        self.mock.start()
        self.addCleanup(self.mock.stop)

    def git(self, *args):
        result = subprocess.run([GIT, *args], cwd=self.repo if self.repo.exists() else self.root,
                                env=self.env, capture_output=True, text=True, check=True)
        return result.stdout.strip()

    def command(self, args, **kwargs):
        self.calls.append(list(args))
        if args[0] == "git":
            # Every native Git command is redirected to this fixture's bare repo.
            self.assertEqual(Path(kwargs["cwd"]).resolve(), self.repo.resolve())
            if args[1] == "push":
                self.assertEqual(args[2:], ["--force-with-lease=refs/heads/" + BRANCH + ":", "origin", "HEAD:refs/heads/" + BRANCH])
                if self.race_branch:
                    self.git("--git-dir", str(self.remote), "update-ref", "refs/heads/" + BRANCH, self.main)
            if args[1] in ("fetch", "ls-remote"):
                self.assertIn("origin", args)
            allowed = {"rev-parse", "remote", "config", "add", "diff", "log", "show", "cat-file",
                       "merge-base", "switch", "commit", "push", "fetch", "ls-remote",
                       "ls-tree", "read-tree", "hash-object", "update-index", "write-tree"}
            self.assertIn(args[1], allowed, "undeclared native operation")
            routed = [GIT, "-c", "url.file://" + str(self.remote) + ".insteadOf=https://github.com/" + REPOSITORY + ".git", *args[1:]]
            return self.original_command(routed, **kwargs)
        self.assertEqual(args[0], "gh", "unexpected executable")
        if args[1:3] == ["pr", "create"]:
            self.assertEqual(args[args.index("--base") + 1], "main")
            self.assertEqual(args[args.index("--head") + 1], BRANCH)
            if self.fail_create:
                raise self.module.ReleaseError("fixture PR creation failure")
            return "https://github.com/" + REPOSITORY + "/pull/7"
        self.assertEqual(args[1], "api")
        method = args[args.index("--method") + 1] if "--method" in args else "GET"
        endpoint = args[2]
        if self.fail_api:
            raise self.module.ReleaseError("fixture API failure")
        if endpoint == "users/github-actions[bot]":
            self.assertEqual(method, "GET")
            return json.dumps({"id": 41898282})
        if endpoint.endswith("/pulls"):
            self.assertEqual(method, "GET")
            self.assertIn("head=tetherto:" + BRANCH, args)
            return json.dumps(self.prs)
        if endpoint.endswith("/pulls/7"):
            self.assertEqual(method, "GET")
            return json.dumps(self.prs[0])
        if endpoint.endswith("/releases") and method == "GET":
            return json.dumps([self.releases])
        if endpoint.endswith("/releases") and method == "POST":
            body = json.loads(kwargs["input_text"])
            self.assertIs(body["draft"], True)
            self.assertEqual(body["target_commitish"], self.merged)
            self.assertEqual(body["tag_name"], VERSION)
            draft = dict(body, id=9, assets=[], html_url="https://github.com/" + REPOSITORY + "/releases/tag/untagged-fixture")
            self.releases.append(draft)
            return json.dumps(draft)
        self.fail("unexpected GitHub operation: " + repr(args))

    def flow(self):
        return self.module.Flow(self.repo, self.package, VERSION, SOURCE)

    def branch_sha(self):
        return self.git("--git-dir", str(self.remote), "rev-parse", "refs/heads/" + BRANCH)

    def set_pr(self, merged=False, closed=False):
        self.git("--git-dir", str(self.remote), "update-ref", "refs/pull/7/head", self.branch_sha())
        self.prs = [{"number": 7, "html_url": "https://github.com/" + REPOSITORY + "/pull/7",
                     "state": "closed" if merged or closed else "open", "merged": merged,
                     "merged_at": "2026-12-14T00:00:00Z" if merged else None,
                     "merge_commit_sha": getattr(self, "merged", None),
                     "head": {"sha": self.branch_sha(), "ref": BRANCH, "repo": {"full_name": REPOSITORY}},
                     "base": {"ref": "main", "repo": {"full_name": REPOSITORY}}}]

    def merge(self):
        # Model the server merge using real Git objects, without checkout
        # filters changing the verified fixture's raw archive bytes.
        head = self.branch_sha()
        tree = self.git("rev-parse", head + "^{tree}")
        self.merged = self.git("commit-tree", tree, "-p", self.main, "-p", head, "-m", "Merge reviewed release")
        self.git("push", str(self.remote), self.merged + ":refs/heads/main")
        self.git("fetch", str(self.remote), "main:refs/remotes/origin/main")
        self.set_pr(merged=True)

    def assert_protected_refs(self):
        self.assertEqual(self.git("--git-dir", str(self.remote), "rev-parse", "main"), getattr(self, "merged", self.main))
        self.assertEqual(self.git("--git-dir", str(self.remote), "tag", "--list"), "")

    def test_opens_pr_without_main_or_tag_push(self):
        result = self.flow().prepare()
        self.assertEqual(result["state"], "pr")
        self.assertEqual(self.git("show", self.branch_sha() + ":.github/sentinel"), "protected workflow")
        self.assertEqual(self.git("log", "-1", "--format=%(trailers:key=Source,valueonly)", self.branch_sha()), "tetherto/qvac@" + SOURCE)
        self.assert_protected_refs()

    def test_rerun_reuses_reviewed_head(self):
        self.flow().prepare()
        head = self.branch_sha()
        self.set_pr()
        self.calls.clear()
        self.flow().prepare()
        self.assertFalse(any(c[:2] in (["git", "push"], ["gh", "pr"]) for c in self.calls))
        self.assertEqual(self.branch_sha(), head)
        self.assert_protected_refs()

    def test_recovers_branch_after_pr_api_failure(self):
        self.fail_create = True
        with self.assertRaises(self.module.ReleaseError):
            self.flow().prepare()
        head = self.branch_sha()
        self.fail_create = False
        self.flow().prepare()
        self.assertEqual(self.branch_sha(), head)
        self.assert_protected_refs()

    def test_conflicting_package_never_overwrites_branch(self):
        self.flow().prepare()
        head = self.branch_sha()
        (self.package / "Package.swift").write_text("changed package")
        with self.assertRaises(self.module.ReleaseError):
            self.flow().prepare()
        self.assertEqual(self.branch_sha(), head)
        self.assert_protected_refs()

    def test_closed_pr_holds(self):
        self.flow().prepare()
        self.set_pr(closed=True)
        with self.assertRaises(self.module.ReleaseError):
            self.flow().prepare()
        self.assert_protected_refs()

    def test_api_failure_never_pushes(self):
        self.fail_api = True
        with self.assertRaises(self.module.ReleaseError):
            self.flow().prepare()
        self.assertFalse(any(c[:2] == ["git", "push"] for c in self.calls))
        self.assert_protected_refs()

    def test_rejects_reserved_package_directory(self):
        (self.package / ".github").mkdir()
        with self.assertRaises(self.module.ReleaseError):
            self.flow().prepare()
        self.assert_protected_refs()

    def test_rejects_invalid_version(self):
        with self.assertRaises(self.module.ReleaseError):
            self.module.Flow(self.repo, self.package, "1.2.3; touch /tmp/unsafe", SOURCE)
        self.assertEqual(self.calls, [])

    def test_merged_pr_prepares_draft_at_merge_sha(self):
        self.flow().prepare()
        self.merge()
        result = self.flow().draft(7)
        self.assertEqual(result["state"], "draft")
        self.assertEqual(self.releases[0]["target_commitish"], self.merged)
        self.assert_protected_refs()

    def test_matching_draft_is_reused(self):
        self.flow().prepare()
        self.merge()
        self.flow().draft(7)
        self.flow().draft(7)
        self.assertEqual(len(self.releases), 1)
        self.assert_protected_refs()

    def test_modified_draft_holds_without_repair(self):
        self.flow().prepare()
        self.merge()
        self.flow().draft(7)
        self.releases[0]["target_commitish"] = "b" * 40
        with self.assertRaises(self.module.ReleaseError):
            self.flow().draft(7)
        self.assertEqual(self.releases[0]["target_commitish"], "b" * 40)
        self.assert_protected_refs()

    def test_unmerged_pr_cannot_prepare_draft(self):
        self.flow().prepare()
        self.set_pr()
        with self.assertRaises(self.module.ReleaseError):
            self.flow().draft(7)
        self.assertEqual(self.releases, [])

    def test_merge_package_must_match_attestation(self):
        self.flow().prepare()
        self.merge()
        (self.package / "Package.swift").write_text("unexpected build")
        with self.assertRaises(self.module.ReleaseError):
            self.flow().draft(7)
        self.assertEqual(self.releases, [])

    def test_foreign_release_pr_is_rejected(self):
        self.flow().prepare()
        self.set_pr()
        self.prs[0]["head"]["repo"]["full_name"] = "attacker/qvac-sdk-swift"
        with self.assertRaises(self.module.ReleaseError):
            self.flow().prepare()
        self.assert_protected_refs()

    def test_stale_pr_head_is_rejected(self):
        self.flow().prepare()
        self.set_pr()
        self.prs[0]["head"]["sha"] = "b" * 40
        with self.assertRaises(self.module.ReleaseError):
            self.flow().prepare()
        self.assert_protected_refs()

    def test_existing_tag_cannot_redirect_draft(self):
        self.flow().prepare()
        self.merge()
        self.git("--git-dir", str(self.remote), "update-ref", "refs/tags/" + VERSION, self.main)
        with self.assertRaises(self.module.ReleaseError):
            self.flow().draft(7)
        self.assertEqual(self.releases, [])
        self.assertEqual(self.git("--git-dir", str(self.remote), "rev-parse", "refs/tags/" + VERSION), self.main)

    def test_duplicate_drafts_are_rejected(self):
        self.flow().prepare()
        self.merge()
        self.flow().draft(7)
        self.releases.append(dict(self.releases[0], id=10))
        with self.assertRaises(self.module.ReleaseError):
            self.flow().draft(7)
        self.assertEqual(len(self.releases), 2)
        self.assert_protected_refs()

    def test_unexpected_draft_assets_are_rejected(self):
        self.flow().prepare()
        self.merge()
        self.flow().draft(7)
        self.releases[0]["assets"] = [{"name": "unknown.zip"}]
        with self.assertRaises(self.module.ReleaseError):
            self.flow().draft(7)
        self.assert_protected_refs()

    def test_package_executable_mode_is_preserved(self):
        executable = self.package / "build.sh"
        executable.write_text("#!/bin/sh\nexit 99\n")
        executable.chmod(0o755)
        self.flow().prepare()
        self.assertTrue(self.git("ls-tree", self.branch_sha(), "build.sh").startswith("100755"))
        self.assert_protected_refs()

    def test_non_main_dispatch_is_rejected(self):
        event = self.root / "event.json"
        event.write_text(json.dumps({"inputs": {"version": VERSION}}))
        os.environ.update(GITHUB_EVENT_NAME="workflow_dispatch", GITHUB_REF="refs/heads/" + BRANCH, GITHUB_EVENT_PATH=str(event),
                          GITHUB_OUTPUT=str(self.root / "outputs"))
        with self.assertRaises(self.module.ReleaseError):
            self.module.resolve_inputs()
        self.assertFalse((self.root / "outputs").exists())
        self.assertEqual(self.calls, [])
        self.assert_protected_refs()

    def test_ignored_archive_file_is_in_release_tree(self):
        (self.package / ".gitignore").write_text("Package.swift\n")
        self.flow().prepare()
        self.assertEqual(self.git("show", self.branch_sha() + ":Package.swift"), "// verified package")
        self.merge()
        self.flow().draft(7)
        self.assert_protected_refs()

    def test_attributes_cannot_normalize_archive_bytes(self):
        data = b"// verified\r\n// raw bytes\r\n"
        (self.package / "Package.swift").write_bytes(data)
        (self.package / ".gitattributes").write_text("*.swift text eol=lf\n")
        self.flow().prepare()
        stored = subprocess.check_output([GIT, "--git-dir", str(self.remote), "show", self.branch_sha() + ":Package.swift"], env=self.env)
        self.assertEqual(stored, data)
        self.merge()
        self.flow().draft(7)
        self.assert_protected_refs()

    def test_concurrent_branch_creation_cannot_be_overwritten(self):
        self.race_branch = True
        with self.assertRaises(self.module.ReleaseError):
            self.flow().prepare()
        self.assertEqual(self.branch_sha(), self.main)
        self.assert_protected_refs()

    def test_matching_manual_tag_still_gets_a_draft(self):
        self.flow().prepare()
        self.merge()
        self.git("--git-dir", str(self.remote), "update-ref", "refs/tags/" + VERSION, self.merged)
        result = self.flow().draft(7)
        self.assertEqual(result["state"], "draft")
        self.assertEqual(len(self.releases), 1)
        self.assertEqual(self.git("--git-dir", str(self.remote), "rev-parse", "refs/tags/" + VERSION), self.merged)

    def test_dispatch_from_main_resolves_version(self):
        event = self.root / "event.json"
        output = self.root / "outputs"
        event.write_text(json.dumps({"inputs": {"version": VERSION}}))
        os.environ.update(GITHUB_EVENT_NAME="workflow_dispatch", GITHUB_EVENT_PATH=str(event), GITHUB_OUTPUT=str(output))
        self.module.resolve_inputs()
        self.assertEqual(output.read_text(), "version=1.2.3\n")
        self.assertEqual(self.calls, [])
        self.assertEqual(self.releases, [])
        self.assert_protected_refs()

    def test_second_prepare_after_merge_creates_draft_without_ref_push(self):
        self.flow().prepare()
        self.merge()
        self.calls.clear()
        result = self.flow().prepare()
        self.assertEqual(result["state"], "draft")
        self.assertEqual(result["sha"], self.merged)
        self.assertEqual(len(self.releases), 1)
        self.assertFalse(any(c[:2] in (["git", "push"], ["gh", "pr"]) for c in self.calls))
        self.assert_protected_refs()

    def test_dispatch_rejects_version_injection(self):
        event = self.root / "event.json"
        output = self.root / "outputs"
        event.write_text(json.dumps({"inputs": {"version": "1.2.3\nmode=draft"}}))
        os.environ.update(GITHUB_EVENT_NAME="workflow_dispatch", GITHUB_EVENT_PATH=str(event), GITHUB_OUTPUT=str(output))
        with self.assertRaises(self.module.ReleaseError):
            self.module.resolve_inputs()
        self.assertFalse(output.exists())
        self.assertEqual(self.calls, [])

    def test_pull_request_events_are_rejected(self):
        event = self.root / "event.json"
        output = self.root / "outputs"
        event.write_text(json.dumps({"action": "closed", "pull_request": {"number": 7, "merged": True}}))
        os.environ.update(GITHUB_EVENT_PATH=str(event), GITHUB_OUTPUT=str(output))
        for name in ("pull_request", "pull_request_target"):
            with self.subTest(event=name):
                os.environ["GITHUB_EVENT_NAME"] = name
                with self.assertRaises(self.module.ReleaseError):
                    self.module.resolve_inputs()
        self.assertFalse(output.exists())
        self.assertEqual(self.calls, [])
        self.assertEqual(self.releases, [])
        self.assert_protected_refs()


if __name__ == "__main__":
    unittest.main()
