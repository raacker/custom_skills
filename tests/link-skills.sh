#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

export HOME="$TMPDIR/home"
mkdir -p "$HOME"

AGENT_SRC="$REPO/skills/engineering/mr-review/agents/mr-reviewer.md"

"$REPO/scripts/link-skills.sh" >"$TMPDIR/link-skills-test.out"

grep -q "linked tdd -> $REPO/skills/engineering/tdd" "$TMPDIR/link-skills-test.out"
test -L "$HOME/.agents/skills/tdd"
test "$(readlink "$HOME/.agents/skills/tdd")" = "$REPO/skills/engineering/tdd"
grep -q "linked agent mr-reviewer -> $AGENT_SRC" "$TMPDIR/link-skills-test.out"
test -L "$HOME/.claude/agents/mr-reviewer.md"
test "$(readlink "$HOME/.claude/agents/mr-reviewer.md")" = "$AGENT_SRC"

"$REPO/scripts/link-skills.sh" >"$TMPDIR/link-skills-test-rerun.out"

test -L "$HOME/.agents/skills/tdd"
test "$(readlink "$HOME/.agents/skills/tdd")" = "$REPO/skills/engineering/tdd"
test -L "$HOME/.claude/agents/mr-reviewer.md"
test "$(readlink "$HOME/.claude/agents/mr-reviewer.md")" = "$AGENT_SRC"

echo "link-skills test passed"
