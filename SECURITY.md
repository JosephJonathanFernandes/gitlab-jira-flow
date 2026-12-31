# Security Policy

## Supported versions

| Version | Supported |
|---------|-----------|
| 3.1.x (latest) | ✅ Yes |
| < 3.1.0 | ❌ No — upgrade to the latest release |

`git_flow.ps1` / `git_flow.bat` are legacy (deprecated since v3.1.0) and
receive no security backports; use `git_flow.sh` (Git Bash / WSL / Linux).

## Reporting a vulnerability

Please **do not** open a public issue for security problems.

Use [GitHub Private Vulnerability Reporting](https://github.com/JosephJonathanFernandes/gitlab-jira-flow/security/advisories/new)
("Report a vulnerability" under the Security tab), or email the
maintainer: **jferna22@outlook.com**.

Include: affected version, reproduction steps, and impact (e.g. data
loss, credential exposure, command execution). You can expect an
acknowledgement within a few days.

## Operational security notes for users

- **Never commit tokens:** `GIT_FLOW_JIRA_API_TOKEN`,
  `GIT_FLOW_GITLAB_TOKEN`, and `GIT_FLOW_WEBHOOK_URL` must come from
  environment variables or a *personal* `~/.git_flowrc` — never a
  repo-committed `.git_flowrc`, `.env`, or commit message. The script's
  secret scanner and pre-commit hook help, but are not a substitute
  for keeping tokens out of version control.
- **Dry-run first:** run `./git_flow.sh --dry-run` (or `-n`) before any
  unfamiliar mutating flow; dry-run prints every mutating git command.
- **Hooks are opt-in:** `--install-hook` / `--install-push-hook` write
  scripts under `.git/hooks/` in the target repo — review them after
  installing, and remove them if you no longer want them.
- **Webhooks** send branch names, Jira IDs, and MR URLs to the
  configured endpoint — only configure endpoints you trust.
