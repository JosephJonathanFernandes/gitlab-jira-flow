---
description: Summarize branch commits vs main as a PR description / release note
agent: reviewer
subtask: true
---

Summarize the branch changes below as a ready-to-paste PR description.
Focus on: $ARGUMENTS

Commits ahead of main:

!`git log --oneline main..HEAD`

Diffstat:

!`git diff --stat main...HEAD`

Existing PR (if any):

!`gh pr view --json number,title,url,state 2>/dev/null || echo "no PR open for this branch"`

Produce Markdown with: Summary, Commits (the list above), Testing
performed (state honestly what was / was not run — e.g. dry-run only,
no real Jira/GitLab tokens), and Review notes / follow-ups.
