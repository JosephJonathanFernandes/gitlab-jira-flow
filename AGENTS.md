# git_flow — Agent Instructions

Interactive Git/Jira/GitLab-MR workflow assistant for multi-repo AUTOSAR
workspaces (Main Repo + nested component repos, often `.repo`-managed).
Single-file bash engine; copy the files into a Main Project Root and run there.

## Files

| File | Role |
|------|------|
| `git_flow.sh` (v3.1.1, ~4,050 lines) | **Canonical engine** — Git Bash / WSL / Linux / macOS |
| `git_flow.bat` (12 lines) | Legacy launcher → `git_flow.ps1` |
| `git_flow.ps1` (v2.2.0) | **Legacy/deprecated** — no new features; bash-only features document the split |
| `GIT_FLOW_PLAYBOOK.md` | Full manual: phases, every flag, exit codes, recovery |
| `README.md` | Intro/quick-start |

Full docs: `GIT_FLOW_PLAYBOOK.md`. Config: env vars + `.git_flowrc`
(repo root first, then `$HOME`; precedence: hardcoded < config < env).

## Commands (verified — no build/lint/test runner exists)

```bash
bash -n git_flow.sh                                        # only syntax check
bash git_flow.sh --version                                 # prints 3.1.1
bash git_flow.sh --help
bash git_flow.sh --validate-config                         # config/env/git identity check
bash git_flow.sh --health
bash git_flow.sh --status
bash git_flow.sh --repo-status <name> --base <branch> --no-fetch
bash git_flow.sh --jira-status <ID> --base <branch> --no-fetch
bash git_flow.sh -c <comp> --branch -j PROJ-123 -d "test check" --dry-run --no-fetch -y
```

## Architecture invariants (do not break)

- `git_flow.sh` is one file: config/state at top (`VERSION`, exit codes
  `EX_*` at lines 34–35), then helpers, feature functions, dispatch
  (`run_selected_action()`, line 3837), `main()` (line 3886).
- **Exit codes are an API:** 0 ok · 2 usage · 3 not-found · 4 state ·
  5 network/auth · 6 protected · 7 git · 8 MR-failed · 130 aborted.
  Change them only deliberately, and update the playbook §8.
- `set -Eeuo pipefail` + EXIT/ERR traps. Every mutating git command goes
  through `run()` / `try()` / `run_logged()` so `--dry-run` prints instead
  of executing. **Never** bypass this for a new mutating command.
- **Menu resilience:** interactive actions run isolated via `run_in_menu()`
  (line 162) and failures go through `report_menu_failure()` (line 172) —
  the menu must never exit on failure; only `[q]` exits. CLI/non-menu mode
  keeps the documented exit codes.
- **Never force-push** (no `--force` push; `--force-with-lease` is only
  ever suggested in a hint). Never commit/push on protected branches
  (`main`, `master`, `develop`, `release/*`).
- Commit format is `WI: <JIRA-ID>: <description>` (optional conventional
  prefix before it), always `git commit --no-verify`. MR already exists →
  append a note, never overwrite title/description.
- `merge-tree --write-tree` has an old-Git fallback
  (`detect_merge_conflicts()` returns 0/1/2) — keep it.
- Git stash reminders survive the menu subshell via `STASH_PROBE_FILE` —
  route new stash creation through `stash_changes()`.

## Gotchas

- `.sh`/`.md` must be **LF** (see `.gitattributes`); CRLF breaks bash.
  On Windows PowerShell, `bash` is WSL — `/tmp` does not persist across
  separate invocations, and `&&`/`|` quoting mangles inline `bash -c`.
  Prefer script files over inline `bash -c '...'`.
- Bash glob traps: unquoted `??` in `case` matches any 2 chars (quote it
  as `"??"`); `printf` reuses its format if given extra args; `sed s/…/…/`
  breaks when replacements contain `/` (branch names!) — use
  `substitute_template_vars()` (line 1492, native bash substitution).
- WSL git identity (`user.name`/`user.email`) is separate from Windows git;
  `--validate-config` will flag it. Set repo-locally for tests.
- `git_flow.ps1` intentionally lags: do not port features there unless
  explicitly asked, and do not copy bash-only behaviour into it blindly.

## Workflows

- Adding a flag/feature: see skill `add-cli-flag`
  (`.agents/skills/add-cli-flag/SKILL.md`) — every change touches state,
  `load_config()`, `parse_args()`, `usage()`, `determine_mode()`,
  `reset_interactive_run_state()`, dispatch, and the playbook.
- Testing: see skill `smoke-test-git-flow` (`bash .agents/skills/smoke-test-git-flow/scripts/smoke-test.sh`).
- Releasing: see skill `release-git-flow` (bump `VERSION` + playbook title →
  `WI:` commit → PR via `gh` → merge → tag `vX.Y.Z`).
