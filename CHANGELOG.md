# Changelog

All notable changes to `git_flow` are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/);
versioning follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

`git_flow.sh` is the canonical engine; `git_flow.ps1`/`git_flow.bat` are
legacy since v3.1.0 and receive no new features.

## [Unreleased]

### Added
- Professional repo polish: README rewrite, `CHANGELOG.md`,
  `CONTRIBUTING.md`, `SECURITY.md`, MIT `LICENSE`, badges, GitHub topics,
  and a CI workflow (`bash -n`, version check, smoke suite, PTY test).
- AI agent configuration: `AGENTS.md`, `.agents/skills/`, `.agents/rules/`,
  reviewer agents (Antigravity + OpenCode), slash commands.
- Committed PTY menu-resilience harness at
  `.agents/skills/smoke-test-git-flow/scripts/test_menu_pty.py`.

### Fixed
- Smoke-test template check now creates a probe file so it also passes
  on a pristine clone / CI checkout.
- Agent-config audit: dropped stale-prone exact line-number citations
  from `AGENTS.md`; trimmed duplicated reviewer/concept checks.

## [3.1.1] — 2026-12-19

### Fixed
- Template substitution crashed on branch names containing `/`
  (`feature/…`): replaced `sed` pipelines with native bash substitution
  (`substitute_template_vars()`).
- `--mr-template` content was silently overwritten by the generated
  default MR body; template body is now used (substituted after the
  Jira ID resolves).

## [3.1.0] — 2026-12-17

### Added
- **Menu failure resilience:** interactive failures print the reason and
  return to the same repository's menu; the session exits only on
  `[q] Quit`. Invalid menu choices re-prompt.
- `.git_flowrc` config file (repo → `$HOME` precedence; env vars win),
  `--validate-config`, `--completion` (bash/zsh).
- `--install-hook` (pre-commit) and `--install-push-hook` (pre-push).
- `--cleanup-stale-branches`, `--prune-remote`.
- Conventional commit prefixes (`--conventional-type`), `--squash`,
  `--worktree`, per-component reviewer/assignee auto-suggestion.
- Jira ticket status transition (REST API), GitLab pipeline gate,
  Teams/Slack webhooks (success + failure).
- `--commit-template` / `--mr-template` with `{JIRA_ID}`, `{BRANCH}`,
  `{DESC}`, `{TYPE}`, `{BASE_BRANCH}`, `{REMOTE}` substitution.
- `--jira-status <ID>`, `--repo-status <name>`, sync-diff in repo status.

### Fixed
- `load_config()` skipped hardcoded defaults when no `.git_flowrc`
  existed (empty `BASE_BRANCH`/`MAX_DEPTH` broke `--health`/`--status`).
- Status counts treated every file as untracked (unquoted `??` glob).
- `--repo-status` duplicate `Remote:` line (`printf` format/arg mismatch).
- Dry-run commit validation checked real HEAD instead of the simulated
  commit; dry-run push/MR now report `(simulated)`, not success.
- `git merge-tree --write-tree` fallback for older Git
  (`detect_merge_conflicts` returns 0/1/2).

### Changed
- `--carry` is now the default (Git-natural); stash only on checkout
  conflict. `--stash` remains as an explicit override.
- Commit format is `WI: <JIRA-ID>: <description>`, always
  `git commit --no-verify`; `--jira-from-branch` priority is
  branch → last commit → prompt (file-content scanning removed).
- Untracked files now included in dirty checks; detached-HEAD UX,
  health breakdown (Modified/Untracked/Deleted + `[CURRENT]` marker),
  multi-repo pre-pass, branch-title truncation warning.
- MR already exists → append a note, never overwrite title/description.
- `git_flow.ps1`/`git_flow.bat` deprecated/legacy; `git_flow.sh` canonical.

## [3.0.0] — 2026-11-29 (pre-polish baseline)

Initial consolidated release: wizard workflow, workspace health,
Rhapsody model-only staging, manifest-managed detached-HEAD labels,
per-component selection, GitLab push-options MR creation, and
`.gitattributes` line-ending rules (`.sh`/`.md` = LF).

[3.1.1]: https://github.com/JosephJonathanFernandes/gitlab-jira-flow/releases/tag/v3.1.1
[3.1.0]: https://github.com/JosephJonathanFernandes/gitlab-jira-flow/releases/tag/v3.1.0
[3.0.0]: https://github.com/JosephJonathanFernandes/gitlab-jira-flow/commit/9732e8a
