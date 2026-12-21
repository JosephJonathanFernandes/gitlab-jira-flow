---
trigger: glob
globs:
  - "**/*.ps1"
  - "**/*.bat"
description: Legacy PowerShell rules — git_flow.ps1/.bat are deprecated; git_flow.sh is canonical
---

# PowerShell legacy rules (`git_flow.ps1`, `git_flow.bat`)

- **Deprecated since v3.1.0.** All new features land in `git_flow.sh`
  only. Do not port features to `.ps1` unless explicitly asked; if asked,
  call out the scope (the `.ps1` is ~2,250 lines and intentionally lags).
- **Line endings:** `.ps1`/`.bat` are CRLF (`.gitattributes`:
  `*.ps1`/`*.bat` = `eol=crlf`). Do not let editors rewrite them to LF.
- **`.bat` is only a launcher:** it invokes
  `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0git_flow.ps1" %*`
  (corporate execution-policy bypass) and pauses on double-click.
  Keep argument forwarding (`%*`) and `%ERRORLEVEL%` propagation intact.
- **Version drift is expected:** `.ps1` reports v2.2.0 while
  `git_flow.sh` is v3.1.1. Only bump `.ps1` if actually changing it.
- Recommend Git Bash / WSL + `git_flow.sh` in docs instead of adding
  PowerShell behaviour (see playbook §2 deprecation note).
