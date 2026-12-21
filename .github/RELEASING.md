# Swift releases

Swift consumers install Git tags. The workflow prepares a PR and then a draft.
The merge team dispatches both preparation runs and reviews and merges the PR;
the release team approves the `release` environment for each run and publishes
the draft, which creates the tag. The workflow never creates a tag, merges a PR
or publishes a release automatically.

## Repository requirements

Before preparing a release, confirm:

- Changes to `main` require a PR approved by the merge team, with additional
  review for `.github/**`. The workflow has no bypass.
- Only authorized release maintainers can create tags. Tag updates and deletion
  are blocked by a separate ruleset with no bypass.
- Workflow runs are manual dispatches. Anyone with write access can dispatch,
  so the `release` environment approval is the gate that lets a run proceed.
  Both preparation runs must use `main`.
- **Allow GitHub Actions to create and approve pull requests** is enabled in
  this repository's Actions settings and permitted by organisation policy.
  Default token permissions remain read-only; the preparation job explicitly
  requests `contents: write` and `pull-requests: write`.

The `release` environment requires approval from the release team, prevents
self-review, and permits only `main`. When the merge team dispatches, one
release team member approves each run. Preparation uses the repository-scoped
`GITHUB_TOKEN`.

## Prepare and merge

1. Publish the source SDK release and attested Swift package in `tetherto/qvac`.
2. The merge team dispatches **Release** from `main` with version `x.y.z`; the
   release team approves its environment.
   The workflow verifies checksums and provenance, pushes `release/x.y.z`, and
   opens a PR. Repeating the run reuses matching state without changing an
   existing release branch or PR; conflicting state stops the run.
   An empty expected-ref lease makes the branch push create-only, including
   when another actor creates the branch during the run.
3. The merge team reviews the package and provenance, then approves and merges the PR.
   Merge, squash and rebase merges are supported when the merged package matches
   the verified archive. Do not edit package contents outside the source release.
4. The merge team dispatches **Release** again from `main` with the **same
   version**; the release team approves the `release` environment. The workflow
   finds the merged, same-repository release PR, re-verifies the package,
   compares both the reviewed head and merged commit, and creates a draft
   targeting the full merged SHA. Repeating this dispatch reuses a matching
   draft or recovers a failed preparation run.

Both stages are manually dispatched from `main`. Merging the release PR does
not start the second run; dispatch the same version again after the merge.

## Verify and publish

Use the draft URL and numeric release ID in the successful workflow summary.
Before publishing, check the version and confirm the draft's full
`target_commitish` equals the merged PR's `merge_commit_sha`. Separately confirm
the workflow verified the source commit for the intended `sdk-v<version>` tag.
Confirm there are no unexpected assets. Drafts remain editable until publication;
the draft is a prepared proposal, not a locked approval record.

The version tag should not exist yet. If it does, stop unless its peeled commit
is exactly the reviewed merge SHA: GitHub ignores `target_commitish` for an
existing tag. Never move or delete a version tag to repair a release.

An authorized release maintainer publishes the checked draft. GitHub creates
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
