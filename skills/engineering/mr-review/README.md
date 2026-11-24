# mr-review

`SKILL.md` runs inside the `mr-reviewer` agent declared in its `agent` field. Claude Code discovers agents only under `~/.claude/agents/` or a project's `.claude/agents/`, and `scripts/link-skills.sh` and `scripts/install-skills.sh` link `agents/mr-reviewer.md` there. When installing by hand, copy the agent file to one of those locations. The skill fails to start when the agent is missing.

The note lives here rather than in `SKILL.md` because `context: fork` sends the whole `SKILL.md` body to the reviewer as its prompt.
