---
name: smoke-test-git-flow
description: Run the full non-mutating smoke-test pass for git_flow.sh (syntax, help/version, validate-config, health/status, repo/jira-status, dry-run branch/commit/templates, hook installers, and PTY menu-resilience). Use after ANY change to git_flow.sh, before committing, and before releasing.
---

# Smoke Test git_flow.sh

There is no test runner in this repo — this script *is* the test suite.
Run it from the repo root. It is non-mutating except for the hook files it
installs/removes under `.git/hooks/` and a local git identity it sets if
missing (repo-local config only).

## Run

```bash
bash .agents/skills/smoke-test-git-flow/scripts/smoke-test.sh
```

Expected: `PASS=<n> FAIL=0`, exit 0. Any FAIL must be investigated before
committing.

## What it covers

1. `bash -n git_flow.sh` — syntax (only syntax check that exists).
2. `--version` matches `VERSION` in the script; `--help` contains every
   major flag (list is scripted — extend it when adding flags).
3. `--validate-config` — config files, env vars, git identity/remotes,
   optional tools (glab/gh/curl). Warnings (e.g. no `.git_flowrc`) are OK;
   errors are not when a git identity is configured.
4. `--health` / `--status` — exit 0, `[CURRENT]` marker, Change types.
5. `--repo-status` counts must not report everything as untracked
   (regression test for the unquoted `??` glob bug), and exactly one
   `Remote:` line (regression test for printf format/arg mismatch).
6. `--jira-status` — valid ID exits 0 and prints Branches/Commits/MR;
   invalid ID (e.g. no digits after `-`) exits 2.
7. Dry-run branch (`--dry-run --no-fetch -y`): must print
   `would run: git checkout -b` and must not change the current branch.
8. `--cleanup-stale-branches --dry-run` and `--prune-remote --dry-run`.
9. `--install-hook` / `--install-push-hook`: creates executable hooks with
   expected checks; script removes them afterwards.
10. Template substitution on a throwaway feature branch:
    `--commit-template` with `{JIRA_ID}`, `{BRANCH}`, `{TYPE}` and
    `--conventional-type fix` must produce
    `fix: WI: PROJ-123: handle PROJ-123 on feature/PROJ-123-test type fix`
    in dry-run output; branch is deleted afterwards.

## Menu resilience (PTY harness)

```bash
python3 .agents/skills/smoke-test-git-flow/scripts/test_menu_pty.py
```

Drives the real menu in a pseudo-terminal: selects a repo, picks `[6]`
Undo (expected to fail safely), then `q`. Asserts the failure is
reported (`Action failed`), the menu is shown again, and the process
exits 0 only on quit. Requires a TTY-capable environment
(Linux/WSL/Git Bash python3) — piping stdin does **not** test this,
as it forces non-interactive mode. Run at least once per release.

## Gotchas

- On Windows, `bash` is WSL: `/tmp` may not persist across separate
  invocations — create temp files inside the same script that uses them.
- WSL git identity is separate from Windows git; set repo-local
  `user.name`/`user.email` for the test, don't touch global config.
- Never run this against a real AUTOSAR workspace with mutating flags —
  the script only uses dry-runs and this repo.
