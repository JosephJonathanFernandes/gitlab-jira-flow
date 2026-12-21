---
trigger: glob
globs:
  - "**/*.sh"
description: Bash safety rules for git_flow.sh — quoting, printf, sed, traps, dry-run, and menu isolation
---

# Bash safety rules (`git_flow.sh` and shell scripts here)

Applies to `git_flow.sh` and `.agents/skills/*/scripts/*.sh`. These are
real bugs that shipped in v3.1.0/v3.1.1 and were caught by testing:

- **Line endings:** `.sh` files are LF (`.gitattributes`). CRLF breaks
  bash (`$'\r': command not found`). Normalize before testing with
  `bash -n`, never trust a Windows-written file unchecked.
- **Quoting in `case`:** unquoted `??` is a glob matching *any* two
  characters — always write `"??")` for untracked-status checks.
- **`printf` arg-count:** `printf` recycles its format string when given
  extra args, silently printing duplicate lines. Count placeholders
  (`%s`/`%d`) against args before adding a `printf`.
- **`sed` delimiter collisions:** `sed "s/{BRANCH}/feature\/…/g"` breaks
  when replacements contain `/` (all `feature/…` branch names).
  Prefer native bash substitution — see `substitute_template_vars()`.
- **Strict mode + traps:** the script runs `set -Eeuo pipefail` with
  EXIT/ERR traps. New code must behave under `set -e`/`set -u`
  (quote every expansion, default unset vars with `:-`).
- **Dry-run discipline:** every mutating command goes through
  `run()` / `try()` / `run_logged()`. A direct `git …` call bypasses
  `--dry-run` and is a bug.
- **Menu isolation:** interactive actions run via `run_in_menu()` so
  failures return to the menu (`report_menu_failure()`), never `exit`
  the script from menu-reachable code. CLI mode keeps exit codes.
- **Testing on Windows:** `bash` is WSL — `/tmp` may not persist across
  separate invocations and inline `bash -c '… | …'` quoting mangles
  pipes/colons. Write script files and run those; verify with
  `bash .agents/skills/smoke-test-git-flow/scripts/smoke-test.sh`.
