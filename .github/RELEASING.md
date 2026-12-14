# Swift releases

Swift consumers install Git tags. The workflow prepares a PR and then a draft;
the release team reviews, merges and publishes. It never creates a tag, merges
a PR or publishes a release automatically.

## Required repository configuration

Apply the companion `github-ops` protections before using this workflow:

- No bypass on `main`; release-team review for every PR and DevOps review for
  `.github/**`.
- Only `qvac-internal-release` can create tags. Tag updates and deletion are
  blocked in a separate ruleset with no bypass.
- Remove the release App installation and its environment-secret declarations.
- Allow only `workflow_dispatch` events started by the release team. Both
  release preparation runs are dispatched from `main`.
- In this repository's Actions settings, enable **Allow GitHub Actions to create
  and approve pull requests**. Organisation/enterprise policy must permit it.
  Keep default token permissions read-only; this workflow explicitly grants
  `contents: write` and `pull-requests: write` to its preparation job.

The `release` environment still requires release-team approval, prevents
self-review, and permits only `main`. No long-lived release key is used.

## Prepare and merge

1. Publish the source SDK release and attested Swift package in `tetherto/qvac`.
2. Dispatch **Release** from `main` with version `x.y.z` and approve its environment.
   The workflow verifies checksums and provenance, pushes `release/x.y.z`, and
   opens a PR. Repeating the run reuses matching state without changing an
   existing release branch or PR; conflicting state stops the run.
   An empty expected-ref lease makes the branch push create-only, including
   when another actor creates the branch during the run.
3. Review the package and provenance; merge using the normal release-team process.
   Merge, squash and rebase merges are supported when the merged package matches
   the verified archive. Do not edit package contents outside the source release.
4. Dispatch **Release** again from `main` with the **same version**, then approve
   the `release` environment. The workflow finds the merged, same-repository
   release PR, re-verifies the package, compares both the reviewed head and merged
   commit, and creates a draft targeting the full merged SHA. Repeating this
   dispatch reuses a matching draft or recovers a failed preparation run.

There is no PR-triggered run. GitHub evaluates environment branch rules for PR
events against `refs/pull/<n>/merge`, which the main-only environment intentionally
rejects. The second dispatch preserves that restriction and its approval gate.

## Verify and publish

Use the draft URL and numeric release ID in the successful workflow summary.
Before publishing, compare the draft's version and full `target_commitish` with
the merged PR's `merge_commit_sha` and the workflow's verified source commit.
Confirm there are no unexpected assets. Drafts remain editable until publication;
the draft is a prepared proposal, not a locked approval record.

The version tag should not exist yet. If it does, stop unless its peeled commit
is exactly the reviewed merge SHA: GitHub ignores `target_commitish` for an
existing tag. Never move or delete a version tag to repair a release.

A member of `qvac-internal-release` publishes the checked draft. GitHub creates
the tag on publication; the workflow identity has no tag-creation bypass. Verify
the resulting tag points to the reviewed SHA before announcing the version.

For a CLI publication, use the numeric draft ID and explicitly submit the checked
version and merge SHA together with `draft=false` in the final release update.
This avoids publishing a changed draft target accidentally. Do not publish by
guessing a tag name or using the latest `main` commit.

Existing drafts are reused only if their version, full target SHA, name, notes,
draft/prerelease flags and empty asset list match exactly. Conflicting or duplicate
drafts require manual reconciliation; the workflow does not overwrite them.

GitHub does not provide a draft-only token scope. `contents: write` can also publish
releases for already-existing tags; the workflow makes only draft requests, while
the tag rules protect creation of a new Swift version. Validate the draft-to-human
publication handoff against the applied rulesets before the first production
release. If GitHub rejects draft preparation, stop and investigate rather than
granting the workflow a tag bypass. A delayed draft can also be rejected if its
workflow files differ from the current default branch.

## Local validation

```sh
python3 .github/tests/test_release.py
actionlint .github/workflows/release.yml
```

The tests use disposable local Git repositories and mocked GitHub responses;
they do not contact GitHub, publish releases, or change production refs.
