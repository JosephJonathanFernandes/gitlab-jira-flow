# Contributing to git_flow

`git_flow.sh` is the product (single-file bash engine, ~4,050 lines).
`git_flow.ps1` / `git_flow.bat` are **legacy** — do not add features
there; new work lands in `git_flow.sh` only.

## Setup

```bash
bash git_flow.sh --validate-config   # checks config, git identity, tools
bash git_flow.sh --health            # see your workspace state
```

## Making a change

1. Branch off `main`: `git checkout -b <name>`.
2. Read `AGENTS.md` first — it lists the invariants that must not break
   (exit codes are an API, dry-run discipline, menu resilience,
   never force-push, protected branches).
3. **Adding a flag/feature:** follow skill `add-cli-flag`
   (`.agents/skills/add-cli-flag/SKILL.md`) — every change touches:
   state variable → `load_config()` case → `parse_args()` → `usage()` →
   `determine_mode()` → `reset_interactive_run_state()` → dispatch →
   playbook. Skipping a hook point is the recurring bug class here.
4. **Mutating commands** must go through `run()` / `try()` /
   `run_logged()` so `--dry-run` prints instead of executing.
   Stash creation goes through `stash_changes()`.

## Testing

There is no test runner; the smoke script is the suite. Before committing:

```bash
bash -n git_flow.sh
bash .agents/skills/smoke-test-git-flow/scripts/smoke-test.sh   # must end FAIL=0
python3 .agents/skills/smoke-test-git-flow/scripts/test_menu_pty.py
```

Rules:
- `.sh`/`.md` files are **LF** (see `.gitattributes`) — CRLF breaks bash.
- Exercise new flags once in `--dry-run` mode; confirm nothing mutates.
- Menu-reachable features must survive a failure and return to the menu
  (PTY harness above proves it; piping stdin does not).

## Commit & PR

- Format: `WI: <JIRA-ID>: <description>` (this repo's own rule).
- Use `--no-verify` for commits from this repo
  (`git commit --no-verify -m "WI: …"`) — corporate pre-commit hooks
  (e.g. Klocwork/devNext) are slow and not part of this tool's tests.
- Open the PR against `main` with `gh pr create`; include test output
  and note anything not tested (real Jira/GitLab tokens, the 45-repo
  Oshkosh workspace).
- Releases follow skill `release-git-flow`: bump `VERSION` in
  `git_flow.sh` + playbook title + `CHANGELOG.md` entry → merge →
  tag `vX.Y.Z`.
