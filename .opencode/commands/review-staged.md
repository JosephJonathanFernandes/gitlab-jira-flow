---
description: Read-only review of staged changes against git_flow safety invariants
agent: reviewer
subtask: true
---

Review the staged changes below. Read-only: do not edit anything.

Staged diff:

!`git diff --staged`

Focus on safety invariants, menu resilience, and bash pitfalls per
`AGENTS.md` + `.agents/rules/bash-safety.md`, plus flag-plumbing
completeness if a flag changed. Output per your reviewer format.
