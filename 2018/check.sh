#!/usr/bin/env bash
# Verify the 2018 V solutions against the worked examples from the puzzle pages.
# Usage: ./check.sh
set -uo pipefail
cd "$(dirname "$0")"

v main.v -o adventure2018 || { echo 'BUILD FAILED'; exit 1; }

fail=0
run() { # <day> <problem> <expected> <input-file> [extra args...]
  local got
  got=$(./adventure2018 -d "$1" -b "$2" -i "$4" "${@:5}")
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
run 6 2 16 inputs/6_ex.txt -l 32
run 7 1 CABDFE inputs/7_ex.txt
run 7 2 15 inputs/7_ex.txt -w 2 -e 0
run 8 1 138 inputs/8_ex.txt
run 8 2 66 inputs/8_ex.txt
run 9 1 8317 inputs/9_ex.txt
run 10 1 HI inputs/10_ex.txt
run 10 2 3 inputs/10_ex.txt
run 11 1 33,45 inputs/11_ex.txt
run 11 2 90,269,16 inputs/11_ex.txt
run 12 1 325 inputs/12_ex.txt
run 13 1 7,3 inputs/13_ex.txt
run 13 2 6,4 inputs/13_ex2.txt
run 14 1 5158916779 inputs/14_ex1.txt
run 14 1 0124515891 inputs/14_ex2.txt
run 14 1 9251071085 inputs/14_ex3.txt
run 14 1 5941429882 inputs/14_ex4.txt
run 14 2 9 inputs/14_ex5.txt
run 14 2 5 inputs/14_ex6.txt
run 14 2 18 inputs/14_ex7.txt
run 14 2 2018 inputs/14_ex8.txt
run 15 1 36334 inputs/15_ex1.txt
run 15 1 39514 inputs/15_ex2.txt
run 15 1 27755 inputs/15_ex3.txt
run 15 1 28944 inputs/15_ex4.txt
run 15 1 18740 inputs/15_ex5.txt
run 15 1 27730 inputs/15_ex6.txt
run 15 2 31284 inputs/15_ex2.txt
run 15 2 3478 inputs/15_ex3.txt
run 15 2 6474 inputs/15_ex4.txt
run 15 2 1140 inputs/15_ex5.txt
run 15 2 4988 inputs/15_ex6.txt
run 16 1 1 inputs/16_ex1.txt
run 17 1 57 inputs/17_ex1.txt
run 17 2 29 inputs/17_ex1.txt
run 18 1 1147 inputs/18_ex1.txt
run 19 1 6 inputs/19_ex1.txt
run 19 2 6 inputs/19_ex1.txt
run 20 1 3 inputs/20_ex1.txt
run 20 1 10 inputs/20_ex2.txt
run 20 1 18 inputs/20_ex3.txt
run 20 1 23 inputs/20_ex4.txt
run 20 1 31 inputs/20_ex5.txt
run 22 1 114 inputs/22_ex1.txt
run 22 2 45 inputs/22_ex1.txt
run 23 1 7 inputs/23_ex.txt
run 23 2 36 inputs/23_ex2.txt
run 24 1 5216 inputs/24_ex1.txt
run 24 2 51 inputs/24_ex1.txt
run 25 1 2 inputs/25_ex1.txt
run 25 1 4 inputs/25_ex2.txt
run 25 1 3 inputs/25_ex3.txt
run 25 1 8 inputs/25_ex4.txt

echo
if [ "$fail" -ne 0 ]; then
  echo 'check.sh: FAILURES'
  exit 1
fi
echo 'check.sh: all example checks passed'
