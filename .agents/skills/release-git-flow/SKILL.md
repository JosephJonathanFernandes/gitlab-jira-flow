---
name: release-git-flow
description: Cut a git_flow release end-to-end (bump VERSION and playbook title, verify, WI:-format commit on a feature branch, push, open PR with gh, merge, tag vX.Y.Z, clean up branch). Use when asked to release, bump the version, tag, or ship git_flow changes.
---

# Release git_flow

Follows the exact flow used for v3.1.0/v3.1.1 (PR #1). Do not tag an
unmerged branch, and do not force-push anything.

## 1. Preconditions
- Work on a feature branch off `main` (e.g. `jj-fernandes-feedback`), never
  commit release changes directly on `main` unless told to.
- Clean tree: `git status --short` shows only intended changes.

## 2. Bump version (all three places)
1. `git_flow.sh` line 34: `readonly VERSION="X.Y.Z"`
2. `GIT_FLOW_PLAYBOOK.md` line 1 title: `` (`git_flow` vX.Y.Z) ``
3. `README.md` file list version mentions, if touched by this release.

Semver: feature batch = minor, bugfix batch = patch.

## 3. Verify before committing
```bash
bash -n git_flow.sh
bash git_flow.sh --version          # must print the new version
bash .agents/skills/smoke-test-git-flow/scripts/smoke-test.sh
```
All must pass (see `smoke-test-git-flow` skill). Confirm `.gitattributes`
exists so `.sh` stays LF.

## 4. Commit + push
```bash
git add git_flow.sh GIT_FLOW_PLAYBOOK.md README.md .gitattributes
git commit --no-verify -m "WI: <JIRA-ID>: <summary>; bump vX.Y.Z"
git push origin <branch>
```
Commit format is the project's own rule: `WI: <JIRA-ID>: <description>`
(`--no-verify` skips slow corporate pre-commit hooks, as in repo history).

## 5. Open PR
```bash
gh pr create --base main --head <branch> \
  --title "WI: <JIRA-ID>: <summary> (vX.Y.Z)" --body-file <bodyfile>
```
Body: summary of changes, testing performed, and review notes
(e.g. "run playbook §10 checklist on the Linux workspace before merging").

## 6. Merge (only when told / approved)
```bash
gh pr view <n> --json state,mergeable   # must be MERGEABLE
gh pr merge <n> --merge --delete-branch
git fetch --prune origin                # clear stale remote-tracking ref
git checkout main && git pull
```

## 7. Tag
```bash
git tag vX.Y.Z
git push origin vX.Y.Z
git ls-remote --tags origin             # verify tag points at merge commit
```

## 8. Report back
PR link + merge commit, tag name, version output, test summary, and any
deferred follow-ups (e.g. Linux-workspace spot-check, `.ps1` parity —
`.ps1` is legacy, do not port features there by default).
