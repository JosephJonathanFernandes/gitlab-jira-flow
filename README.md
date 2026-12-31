# gitlab-jira-flow

[![CI](https://github.com/JosephJonathanFernandes/gitlab-jira-flow/actions/workflows/ci.yml/badge.svg)](https://github.com/JosephJonathanFernandes/gitlab-jira-flow/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/JosephJonathanFernandes/gitlab-jira-flow)](https://github.com/JosephJonathanFernandes/gitlab-jira-flow/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Bash](https://img.shields.io/badge/bash-4.0%2B-4EAA25?logo=gnubash&logoColor=white)](git_flow.sh)

Interactive Git, Jira, and GitLab MR workflow assistant for multi-repo
AUTOSAR workspaces. Automates `.repo` fetching, `develop` syncing, Jira
branch/commit formatting, pre-push conflict checks, and one-step GitLab
Merge Requests — so a 45-repository workspace stays manageable from the
Main Repo root.

> **Current version: 3.1.1** (`git_flow.sh --version`) · See [CHANGELOG.md](CHANGELOG.md)

## Features

- **Workspace dashboard & health** — every nested repo's branch, changes,
  and unpushed commits at a glance (`--status`, `--health`); pinpoints the
  repo you're standing in (`[CURRENT]`)
- **Safe branching** — fetch `--all`, sync `develop`, enforce
  `<JIRA-ID>-<title>` / `feature/<JIRA-ID>-<title>` names; uncommitted
  changes are **carried** onto the new branch by default (never silently
  stashed or lost)
- **Guardrailed commits** — `WI: <JIRA-ID>: <description>` format
  (optional conventional prefix), `--no-verify`, secret scanning,
  Rhapsody model-only staging (`*.rpwx`/`*.sbsx`/`*.rpy`)
- **Conflict-checked push** — in-memory `merge-tree` prediction against
  `origin/develop` (with old-Git fallback), safe rebase/merge, never
  force-pushes; VS Code opens conflicting files on request
- **MR creation** — GitLab push options or `glab`/`gh`, with
  Assignee/Reviewer CDS IDs (per-component auto-suggestion), draft
  support, and append-only updates when an MR already exists
- **Menu resilience** — interactive failures print the reason and return
  to the menu; the session only ends when you quit
- **Extras** — `.git_flowrc` config, `--jira-status`/`--repo-status`,
  `--squash`, worktrees (`--worktree`), Jira ticket transitions, GitLab
  pipeline gate, Teams/Slack webhooks, templates with variable
  substitution, shell completion, pre-commit/pre-push hook installers

## Quick start

Copy `git_flow.sh` into your **Main Project Root** (next to `.repo/` if
present) and run it there:

```bash
# Git Bash / WSL / Linux / macOS (canonical)
./git_flow.sh

# Windows legacy launcher (PowerShell engine — deprecated, see below)
.\git_flow.bat
```

No arguments → interactive workspace dashboard + action menu.
With flags → scriptable one-liners:

```bash
./git_flow.sh --status                                   # all repos at a glance
./git_flow.sh --health                                   # compact summary
./git_flow.sh -c dcm --branch -j PROJ-123 -d "fix can parser"
./git_flow.sh -c dcm --commit "handle empty frame" --all --push --mr
./git_flow.sh --jira-status OSKDC33837-14809             # one ticket, everywhere
./git_flow.sh --repo-status ecuappm-callouts             # one repo, in detail
./git_flow.sh -n                                          # dry-run preview (nothing mutates)
```

## Files

| File | Role |
|------|------|
| [`git_flow.sh`](git_flow.sh) | Bash engine (v3.1.1) — **canonical, fully-featured** |
| [`git_flow.bat`](git_flow.bat) | Windows launcher → `git_flow.ps1` — *legacy* |
| [`git_flow.ps1`](git_flow.ps1) | PowerShell engine (v2.2.0) — *legacy/deprecated since v3.1.0; basic workflow only, no new features* |
| [`GIT_FLOW_PLAYBOOK.md`](GIT_FLOW_PLAYBOOK.md) | Complete manual: phases, every flag, exit codes, recovery |
| [`CHANGELOG.md`](CHANGELOG.md) | Release history |
| [`AGENTS.md`](AGENTS.md) | Agent instructions + invariants |
| [`.agents/`](.agents/) / [`.opencode/`](.opencode/) | Shared skills, scoped rules, reviewer agents, slash commands |

> **Legacy note:** `git_flow.ps1`/`.bat` are frozen. All new features land
> in `git_flow.sh` only — on Windows use **Git Bash or WSL** to run it.

## Configuration

Optional `.git_flowrc` in the Main Repo root (or `$HOME/.git_flowrc`) for
team-shared defaults, overridable by environment variables
(`GIT_FLOW_BASE`, `GIT_FLOW_REMOTE`, `GIT_FLOW_ASSIGNEE`,
`GIT_FLOW_JIRA_URL`, `GIT_FLOW_JIRA_API_TOKEN`, …). Validate anytime:

```bash
./git_flow.sh --validate-config
```

Full reference: [GIT_FLOW_PLAYBOOK.md §6–7](GIT_FLOW_PLAYBOOK.md#6-complete-cli-flags-reference).

## Documentation

- **[GIT_FLOW_PLAYBOOK.md](GIT_FLOW_PLAYBOOK.md)** — every screen, prompt,
  flag, exit code, and recovery procedure
- **[CHANGELOG.md](CHANGELOG.md)** — what's new per release
- **[CONTRIBUTING.md](CONTRIBUTING.md)** — how to change `git_flow.sh` safely
- **[AGENTS.md](AGENTS.md)** — invariants + gotchas for AI-assisted work

## License

[MIT](LICENSE) © Joseph Fernandes
