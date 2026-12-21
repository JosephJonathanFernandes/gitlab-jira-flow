---
name: add-cli-flag
description: Add a new CLI flag or feature end-to-end to git_flow.sh (state variable, config/env support, argument parsing, usage, mode detection, reset state, dispatch, playbook docs). Use whenever adding any option, action, or config-backed behaviour to git_flow.sh — missing any one hook point is a recurring bug class in this repo.
---

# Add a CLI Flag / Feature to git_flow.sh

`git_flow.sh` is a single ~4,050-line file. Every feature touches the same
hook points; skipping one causes silent breakage (empty defaults, flag
ignored after first menu loop, help drift). Work through **all** steps.

## 1. State variable
- Add near the other state globals (top of file, after existing `DO_*` /
  config vars): `DO_MY_FEATURE=false` for actions, `MY_SETTING=""` for values.
- For config-backed values also initialise from env:
  `MY_SETTING="${GIT_FLOW_MY_SETTING:-}"`.

## 2. Config file support (`load_config()`, ~line 54)
- Add a `case` arm: `GIT_FLOW_MY_SETTING) [[ -z "${GIT_FLOW_MY_SETTING:-}" ]] && MY_SETTING="$value" ;;`
  (env must win over `.git_flowrc`).
- Ensure the hardcoded-defaults block at the end of `load_config()` still
  runs with **no** config file present (regression: early return once left
  `BASE_BRANCH`/`MAX_DEPTH` empty).

## 3. Argument parsing (`parse_args()`, ~line 393)
- Add a `case` arm. Value flags: `need_value "$@"; MY_SETTING="$2"; shift ;;`
  Boolean/action: `DO_MY_FEATURE=true ;;`.
- `--flag=value` splitting happens before the loop — do not add new handling.

## 4. Usage + examples (`usage()`, ~line 300)
- Add the flag to INPUTS/ACTIONS with a one-line description.
- Add at least one EXAMPLES line that actually runs.

## 5. Mode detection (`determine_mode()`, ~line 469)
- If the flag is a standalone action, add `&& ! $DO_MY_FEATURE` to the
  "no action given" condition — otherwise menu mode swallows it.
- Keep the mutual-exclusion `die` checks consistent.

## 6. Interactive reset (`reset_interactive_run_state()`, bottom of file)
- Reset the new variable to its default. Forgetting this leaks state
  across menu iterations.

## 7. Dispatch
- Menu/CLI shared path: add an `elif` in `run_selected_action()`
  (~line 3837) — never duplicate dispatch in `main()`.
- Standalone early actions (like `--validate-config`,
  `--install-hook`): add an early `if $DO_X; then …; return 0; fi` block
  in `main()` beside the existing ones.
- **Menu resilience:** if the action runs from the menu it must go through
  `run_in_menu`/`report_menu_failure` — never call `exit`/`die` paths that
  bypass containment, and route any stash creation through
  `stash_changes()` so the reminder survives the subshell.

## 8. Mutating commands
- Route every mutating git command through `run()` / `try()` /
  `run_logged()` so `--dry-run` prints instead of executing.
- Honour exit-code API (0/2/3/4/5/6/7/8/130 — see `AGENTS.md`); use the
  existing `EX_*` constants, don't invent codes.

## 9. Docs
- `GIT_FLOW_PLAYBOOK.md`: CLI flags table (§6) + a short subsection under
  §8.5 Advanced Features or the relevant Phase; keep `README.md` in sync
  if the flag is user-facing.
- `.gitattributes` already covers `*.sh`/`*.md` = LF — never commit CRLF
  in `git_flow.sh`.

## 10. Verify (required before committing)
1. `bash -n git_flow.sh`
2. Flag appears in `bash git_flow.sh --help`
3. Smoke test: `bash .agents/skills/smoke-test-git-flow/scripts/smoke-test.sh`
4. Exercise the new flag once in `--dry-run` mode and confirm it prints
   the expected would-run commands and changes nothing.
5. If menu-reachable: PTY-check that a forced failure returns to the menu
   instead of exiting (see smoke-test skill).
