#!/usr/bin/env bash
# Verify the 2018 V solutions against the worked examples from the puzzle pages.
# Usage: ./check.sh
set -uo pipefail
cd "$(dirname "$0")"

v main.v -o adventure2018 || { echo 'BUILD FAILED'; exit 1; }

fail=0
run() { # <day> <problem> <expected> <input-file>
  local got
  got=$(./adventure2018 -d "$1" -b "$2" -i "$4")
  if [ "$got" = "$3" ]; then
    printf 'ok   day %s.%s -> %s\n' "$1" "$2" "$got"
  else
    printf 'FAIL day %s.%s: got %s, want %s\n' "$1" "$2" "$got" "$3"
    fail=1
  fi
}
run_limit() { # <day> <problem> <expected> <limit> <input-file>
  local got
  got=$(./adventure2018 -d "$1" -b "$2" -l "$4" -i "$5")
  if [ "$got" = "$3" ]; then
    printf 'ok   day %s.%s -> %s\n' "$1" "$2" "$got"
  else
    printf 'FAIL day %s.%s: got %s, want %s\n' "$1" "$2" "$got" "$3"
    fail=1
  fi
}

# Example checks, filled in as each day is verified against its puzzle page.
run 1 1 3 inputs/1_ex.txt
run 1 2 2 inputs/1_ex.txt
run 1 2 0 inputs/1_ex2a.txt
run 1 2 10 inputs/1_ex2b.txt
run 1 2 5 inputs/1_ex2c.txt
run 1 2 14 inputs/1_ex2d.txt
run 2 1 12 inputs/2_ex.txt
run 2 2 fgij inputs/2_ex2.txt
run 3 1 4 inputs/3_ex.txt
run 3 2 3 inputs/3_ex.txt
run 4 1 240 inputs/4_ex.txt
run 4 2 4455 inputs/4_ex.txt
run 5 1 10 inputs/5_ex.txt
run 5 2 4 inputs/5_ex.txt
run 6 1 17 inputs/6_ex.txt
run_limit 6 2 16 32 inputs/6_ex.txt

echo
if [ "$fail" -ne 0 ]; then
  echo 'check.sh: FAILURES'
  exit 1
fi
echo 'check.sh: all example checks passed'
