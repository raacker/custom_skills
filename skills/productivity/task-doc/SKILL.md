---
name: task-doc
description: Rules for task documents under doc/task (one markdown file per ticket, handled only through the bundled `task` script). Use before creating, reading, searching, or updating any doc/task file, when a step of ticket work finishes or a decision is made, and when the user asks for 작업 목록, 작업 상태, 진행 중인 작업, 다음 할 일, 결정 기록, 작업 로그, or task 문서 정리.
---

Run `~/.claude/skills/task-doc/task <command>` in the current working directory. It reads only `./doc/task` and has no option to read another place. Never look for task documents in another directory: no `find` and no `cd`. When a command prints `error: no doc/task in <path>`, or a read command prints nothing, that is the answer. Say so and stop.

Never Read, Edit, or Write a task document. A write command prints nothing when it succeeds, so do not read the file back. A failure prints one `error:` line and exits non-zero.

# Read

| Command | Output |
| --- | --- |
| `task ls [status]` | `<ID> <status> <title>` per task |
| `task ready` | `<ID> <title>` per `todo` task whose dependencies are all `done` |
| `task show <ID>` | `<ID> <status> <title> deps=<IDs> updated=<date>`, then the current state |
| `task dec <ID>` | `D<n> <decision>` per decision, with `(대체됨 D<m>)` when replaced |
| `task dec <ID>-D<n>` | that decision block |
| `task tail <ID> [n]` | the last n log lines, 5 by default |

For a keyword, run `rg -n '<keyword>' doc/task`, then Read only the matching range.

Answer a question about tasks with the command output as it is and one sentence at most. No table, no restating, no suggestions. Say more only when the user asks.

# Write

| When | Command |
| --- | --- |
| A ticket has no document | `task new <ID> <title> [dependency ID...]` |
| Work starts, stops, or ends | `task status <ID> <todo\|doing\|blocked\|done>` |
| A step is finished | `task log <ID> <what was done and the result>` |
| Where the work stands or the next step changes | `task state <ID> <<'EOF'` with the whole new text, 20 lines at most |
| A decision is made | `task decide <ID> <decision> <reason>`, which prints the new decision ID |
| A decision is reversed | `task decide <ID> <decision> <reason> --replaces D<n>` |
| `task log` prints `archive needed: <n>` | `task archive <ID>` |

Change `status` and the state together. Refer to a decision by the ID that `task decide` printed.
