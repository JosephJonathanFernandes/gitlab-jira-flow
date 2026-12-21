---
description: Run syntax + smoke tests scoped to the changed files (bash -n, help/version, dry-run flows)
agent: build
---

Run the git_flow smoke checks for the current change. Focus extra
attention on: $ARGUMENTS

Changed files:

!`git status --short`

Diffstat:

!`git diff --stat HEAD`

Then:

1. `bash -n git_flow.sh` — must pass.
2. `bash .agents/skills/smoke-test-git-flow/scripts/smoke-test.sh` — must end `FAIL=0`.
3. If a specific flag was touched, exercise it once with `--dry-run` and confirm nothing mutates.
4. Report PASS/FAIL per check with the failing output verbatim. Do not fix anything unless asked.
