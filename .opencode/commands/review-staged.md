---
description: Read-only review of staged changes against git_flow safety invariants
agent: reviewer
subtask: true
---

Review the staged changes below. Read-only: do not edit anything.

Staged diff:

!`git diff --staged`

Check, in order:

1. Safety invariants: no force-push anywhere; protected branches still
   blocked; mutating commands only via `run()`/`try()`/`run_logged()`;
   exit codes (`EX_*`) unchanged or deliberately updated + playbook §8.
2. Menu resilience: menu-reachable failures stay inside
   `run_in_menu()`/`report_menu_failure()`; CLI exit codes preserved.
3. Bash pitfalls: quoted `"??"` in `case`, `printf` placeholder/arg
   counts, no `sed s/…/` on values that can contain `/`, quoted
   expansions under `set -Eeuo pipefail`, LF line endings in `.sh`.
4. Flag plumbing completeness if a flag changed: state var,
   `load_config()`, `parse_args()`, `usage()`, `determine_mode()`,
   `reset_interactive_run_state()`, dispatch, playbook.
5. Docs drift: playbook/README claims vs. code; `.ps1` stays legacy.

Output findings by severity with `file:line` and a concrete fix, or
state explicitly that nothing is wrong and list what you checked.
