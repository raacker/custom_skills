#!/bin/bash
set -u

task="$(cd "$(dirname "$0")" && pwd)/task"
passed=0
failed=0

fresh() {
  root=$(mktemp -d)
  cd "$root"
  unset TASK_DIR
  export TASK_TODAY=2026-12-22
}

same() {
  if [ "$2" = "$3" ]; then
    passed=$((passed + 1))
  else
    failed=$((failed + 1))
    printf 'FAIL %s\n--- want\n%s\n--- got\n%s\n' "$1" "$2" "$3"
  fi
}

rejects() {
  local name=$1 output code
  shift
  output=$("$@" 2>&1)
  code=$?
  same "$name exits non-zero" yes "$([ "$code" -ne 0 ] && echo yes || echo no)"
  same "$name prints one line" 1 "$(printf '%s\n' "$output" | wc -l | tr -d ' ')"
}

add_log_lines() {
  local file=$1 count=$2 date=$3 number
  for number in $(seq 1 "$count"); do
    printf -- '- %s entry %s\n' "$date" "$number" >> "$file"
  done
}

test_new() {
  fresh
  same "new prints nothing" "" "$("$task" new A-1 "첫 작업" A-0 B-2)"
  same "new writes the layout" "---
id: A-1
title: 첫 작업
status: todo
depends_on: [A-0, B-2]
updated: 2026-12-22
---

## 현재 상태

## 결정 기록

## 진행 로그" "$(cat "doc/task/A-1.md")"
  "$task" new A-2 "의존 없음"
  same "new writes empty dependencies" "depends_on: []" "$(sed -n 5p "doc/task/A-2.md")"
  rejects "new on an existing id" "$task" new A-1 "다시"
}

test_status() {
  fresh
  "$task" new A-1 "작업"
  same "status prints nothing" "" "$(TASK_TODAY=2026-12-23 "$task" status A-1 doing)"
  same "status changes status and updated" "status: doing
updated: 2026-12-23" "$(sed -n '4p;6p' "doc/task/A-1.md")"
  rejects "status with an unknown value" "$task" status A-1 started
  rejects "status on a missing task" "$task" status A-9 doing
}

test_log() {
  fresh
  "$task" new A-1 "작업"
  same "log prints nothing" "" "$(TASK_TODAY=2026-12-23 "$task" log A-1 "조사를 끝냈다")"
  same "log appends a dated line at the end" "- 2026-12-23 조사를 끝냈다" "$(tail -n 1 "doc/task/A-1.md")"
  same "log changes updated" "updated: 2026-12-23" "$(sed -n 6p "doc/task/A-1.md")"
}

test_log_asks_for_archive() {
  fresh
  "$task" new A-1 "작업"
  add_log_lines "doc/task/A-1.md" 299 2026-11-01
  same "log is silent at the limit" "" "$("$task" log A-1 "300번째")"
  same "log asks for archive past the limit" "archive needed: 301" "$("$task" log A-1 "301번째")"
}

test_state() {
  fresh
  "$task" new A-1 "작업"
  "$task" decide A-1 "결정" "근거" > /dev/null
  "$task" log A-1 "로그"
  printf '옛 상태\n' | "$task" state A-1
  same "state prints nothing" "" "$(printf '새 상태\n다음 단계\n' | TASK_TODAY=2026-12-24 "$task" state A-1)"
  same "state replaces only the state section" "---
id: A-1
title: 작업
status: todo
depends_on: []
updated: 2026-12-24
---

## 현재 상태

새 상태
다음 단계

## 결정 기록

### A-1-D1 결정
- 근거: 근거

## 진행 로그
- 2026-12-22 로그" "$(cat "doc/task/A-1.md")"
  rejects "state over 20 lines" sh -c "seq 1 21 | '$task' state A-1"
}

test_decide_numbers() {
  fresh
  "$task" new A-1 "작업"
  same "decide prints the first id" "A-1-D1" "$("$task" decide A-1 "첫 결정" "첫 근거")"
  for number in 2 3 4 5 6 7 8 9; do
    "$task" decide A-1 "결정 $number" "근거" > /dev/null
  done
  same "decide numbers D10 after D9" "A-1-D10" "$("$task" decide A-1 "열 번째" "근거")"
  same "decide writes the block" "### A-1-D1 첫 결정
- 근거: 첫 근거" "$(sed -n '/^### A-1-D1 /,/^$/p' "doc/task/A-1.md" | sed '$d')"
}

test_decide_replaces() {
  fresh
  "$task" new A-1 "작업"
  "$task" decide A-1 "옛 결정" "옛 근거" > /dev/null
  same "decide --replaces prints the new id" "A-1-D2" "$("$task" decide A-1 "새 결정" "새 근거" --replaces D1)"
  same "decide --replaces keeps and marks the old one" "## 결정 기록

### A-1-D1 옛 결정
- 근거: 옛 근거
- 대체됨: A-1-D2

### A-1-D2 새 결정
- 근거: 새 근거

## 진행 로그" "$(sed -n '/^## 결정 기록/,$p' "doc/task/A-1.md")"
  same "dec lists decisions" "D1 옛 결정 (대체됨 D2)
D2 새 결정" "$("$task" dec A-1)"
  rejects "decide --replaces a missing decision" "$task" decide A-1 "또" "근거" --replaces D7
  same "a rejected decide adds nothing" "D1 옛 결정 (대체됨 D2)
D2 새 결정" "$("$task" dec A-1)"
}

test_ls() {
  fresh
  "$task" new A-0 "끝난 작업"
  "$task" status A-0 done
  "$task" new A-1 "하는 작업"
  "$task" status A-1 doing
  printf 'status: done\n' | "$task" state A-1
  mkdir -p "doc/task/archive"
  cp "doc/task/A-0.md" "doc/task/archive/A-0-log.md"
  same "ls lists one line per task" "A-0 done 끝난 작업
A-1 doing 하는 작업" "$("$task" ls)"
  same "ls filters by status" "A-1 doing 하는 작업" "$("$task" ls doing)"
  same "ls with no match prints nothing" "" "$("$task" ls blocked)"
}

test_ready() {
  fresh
  "$task" new A-0 "끝남"
  "$task" status A-0 done
  "$task" new A-1 "의존 끝남" A-0
  "$task" new A-2 "의존 안 끝남" A-1
  "$task" new A-3 "의존 없음"
  "$task" new A-4 "의존 파일 없음" Z-9
  "$task" new A-5 "진행 중"
  "$task" status A-5 doing
  same "ready lists todo tasks whose dependencies are done" "A-1 의존 끝남
A-3 의존 없음" "$("$task" ready)"
}

test_show() {
  fresh
  "$task" new A-1 "작업" A-0
  "$task" decide A-1 "결정" "근거" > /dev/null
  "$task" log A-1 "로그"
  printf '지금 상태\n\n다음 단계\n' | "$task" state A-1
  same "show prints the head line and the state" "A-1 todo 작업 deps=A-0 updated=2026-12-22
지금 상태

다음 단계" "$("$task" show A-1)"
  "$task" new A-2 "의존 없음"
  same "show leaves out empty dependencies" "A-2 todo 의존 없음 updated=2026-12-22" "$("$task" show A-2)"
}

test_dec_one() {
  fresh
  "$task" new A-1 "작업"
  for number in 1 2 3 4 5 6 7 8 9 10; do
    "$task" decide A-1 "결정 $number" "근거 $number" > /dev/null
  done
  same "dec prints one decision without D10" "### A-1-D1 결정 1
- 근거: 근거 1" "$("$task" dec A-1-D1)"
  rejects "dec on a missing decision" "$task" dec A-1-D11
}

test_tail() {
  fresh
  "$task" new A-1 "작업"
  for number in 1 2 3 4 5 6 7; do
    "$task" log A-1 "로그 $number"
  done
  same "tail prints the last n lines" "- 2026-12-22 로그 6
- 2026-12-22 로그 7" "$("$task" tail A-1 2)"
  same "tail defaults to five lines" 5 "$("$task" tail A-1 | wc -l | tr -d ' ')"
}

test_archive() {
  fresh
  "$task" new A-1 "작업"
  "$task" decide A-1 "결정" "근거" > /dev/null
  "$task" log A-1 "첫 로그"
  same "archive skips a short log" "skip 1" "$("$task" archive A-1)"
  rejects "archive with a gist" "$task" archive A-1 "요지"

  fresh
  "$task" new A-1 "작업"
  "$task" decide A-1 "결정" "근거" > /dev/null
  add_log_lines "doc/task/A-1.md" 1 2026-10-01
  add_log_lines "doc/task/A-1.md" 309 2026-11-01
  sed -n '/^## 진행 로그/,$p' "doc/task/A-1.md" | sed '1d' > "$root/before.txt"
  local first_index="- 2026-10-01~2026-11-01 로그 260줄. 보관 doc/task/archive/A-1-log.md"
  same "archive reports the moved count" "moved 260" "$("$task" archive A-1)"
  same "archive moves the old lines unchanged" "$(head -n 260 "$root/before.txt")" "$(cat "doc/task/archive/A-1-log.md")"
  same "archive leaves an index line and the recent lines" "$first_index
$(tail -n 50 "$root/before.txt")" "$(sed -n '/^## 진행 로그/,$p' "doc/task/A-1.md" | sed '1d')"
  same "archive keeps decisions" "D1 결정" "$("$task" dec A-1)"

  add_log_lines "doc/task/A-1.md" 250 2026-12-01
  same "a second archive moves only log entries" "moved 250" "$("$task" archive A-1)"
  same "a second archive keeps the earlier index line in the document" "$first_index
- 2026-11-01~2026-12-01 로그 250줄. 보관 doc/task/archive/A-1-log.md" "$(sed -n '/^## 진행 로그/,$p' "doc/task/A-1.md" | sed -n '2,3p')"
  same "a second archive leaves the recent lines" 52 "$(sed -n '/^## 진행 로그/,$p' "doc/task/A-1.md" | sed '1d' | wc -l | tr -d ' ')"
  same "a second archive appends to the archive file" 510 "$(wc -l < "doc/task/archive/A-1-log.md" | tr -d ' ')"
  same "the archive file holds no index line" 0 "$(grep -c '보관' "doc/task/archive/A-1-log.md")"
}

test_errors() {
  fresh
  "$task" new A-1 "작업"
  rejects "an unknown command" "$task" remove A-1
  rejects "no command" "$task"
  rejects "log without text" "$task" log A-1
  rejects "show on a missing task" "$task" show A-9
}

test_no_task_directory() {
  fresh
  same "ls names the directory without doc/task" "error: no doc/task in $PWD" "$("$task" ls 2>&1)"
  rejects "ls without doc/task" "$task" ls
  rejects "ready without doc/task" "$task" ready
  rejects "show without doc/task" "$task" show A-1
}

test_ignores_task_dir() {
  local other
  fresh
  "$task" new B-1 "다른 폴더"
  other=$root
  fresh
  "$task" new A-1 "이 폴더"
  same "TASK_DIR does not move the lookup" "A-1 todo 이 폴더" "$(TASK_DIR="$other/doc/task" "$task" ls)"
}

test_new_creates_task_directory() {
  fresh
  "$task" new A-1 "작업"
  same "new creates doc/task in the current directory" yes "$([ -f "$root/doc/task/A-1.md" ] && echo yes || echo no)"
}

test_new
test_status
test_log
test_log_asks_for_archive
test_state
test_decide_numbers
test_decide_replaces
test_ls
test_ready
test_show
test_dec_one
test_tail
test_archive
test_errors
test_no_task_directory
test_ignores_task_dir
test_new_creates_task_directory

echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]
