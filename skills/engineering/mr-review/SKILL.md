---
name: mr-review
description: Independent pre-MR review of the current branch by a reviewer agent that starts with fresh context and never sees the implementing conversation. Use before creating a merge request, when the user asks for MR 리뷰, 셀프 리뷰, 독립 리뷰, or an unbiased check of the branch. Run it again after fixing findings.
context: fork
agent: mr-reviewer
argument-hint: "[base-branch] [requirement notes]"
---

Review the current branch for merge request readiness, following your agent instructions in full.

Caller arguments, possibly empty: `$ARGUMENTS`

Interpret the arguments this way. If the first token looks like a git ref such as `origin/develop` or `master`, use it as the base branch. Treat any remaining text as requirement notes supplied by the requester, with the same standing as a Jira ticket description. When the arguments are empty, detect the base branch and fetch the requirement yourself as your instructions describe.

You have no access to the conversation in which the code was written. That is intentional. Do not ask for it. Recover everything you need from git, the repository, and the ticket.
