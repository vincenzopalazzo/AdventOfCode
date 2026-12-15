#!/bin/sh
# Compile and run every program. Uses ga68 on PATH, otherwise ./a68.
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cd "$root"

if command -v ga68 >/dev/null 2>&1; then
  compile() { command ga68 -O2 "$@"; }
  run() { "$@"; }
else
  compile() { "$root/a68" ga68 -O2 "$@"; }
  run() { "$root/a68" "$@"; }
fi

mkdir -p build
fail=0

say() { printf '%s\n' "$*"; }

match() {
  name=$1
  want=$2
  got=$3
  if [ "$got" = "$want" ]; then
    say "ok $name"
  else
    say "FAIL $name"
    printf ' got: %s\n' "$got"
    printf ' want: %s\n' "$want"
    fail=1
  fi
}

say "== hello =="
compile -o build/hello hello.a68
match hello "Hello, world!" "$(run ./build/hello)"

say "== args =="
compile -o build/args examples/args.a68
match args "$(printf './build/args\none\ntwo')" "$(run ./build/args one two)"

say "== sum =="
compile -o build/sum examples/sum.a68
match sum "lines 3 sum 6" "$(printf '1\n2\n3\n' | run ./build/sum)"

say "== tour =="
compile -I lib -o build/tour guide/tour.a68
match tour "one one 50 10 zero 11 out 42 0 20" "$(run ./build/tour)"

say "== harness =="
compile -I lib -I . -o build/aoc ./main.a68
set +e
run ./build/aoc --day 0 --problem 1 --example \
  --input input --output output \
  >build/aoc.out 2>build/aoc.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL harness exit $code"
  cat build/aoc.err
  fail=1
else
  match harness-stdout "6" "$(cat build/aoc.out)"
  match harness-stderr "ok" "$(cat build/aoc.err)"
fi

say "== day 1 example =="
set +e
run ./build/aoc --day 1 --problem 1 --example \
  --input input --output output \
  >build/aoc-day1.out 2>build/aoc-day1.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 1 exit $code"
  cat build/aoc-day1.err
  fail=1
else
  match day1-example "186276" "$(cat build/aoc-day1.out)"
  match day1-stderr "ok" "$(cat build/aoc-day1.err)"
fi

say "== day 2 example =="
set +e
run ./build/aoc --day 2 --problem 1 --example \
  --input input --output output \
  >build/aoc-day2.out 2>build/aoc-day2.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 2 exit $code"
  cat build/aoc-day2.err
  fail=1
else
  match day2-example "16" "$(cat build/aoc-day2.out)"
  match day2-stderr "ok" "$(cat build/aoc-day2.err)"
fi

say "== day 2 part 2 example =="
set +e
run ./build/aoc --day 2 --problem 2 --example \
  --input input --output output \
  >build/aoc-day2p2.out 2>build/aoc-day2p2.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 2 part 2 exit $code"
  cat build/aoc-day2p2.err
  fail=1
else
  match day2p2-example "32" "$(cat build/aoc-day2p2.out)"
  match day2p2-stderr "ok" "$(cat build/aoc-day2p2.err)"
fi

say "== day 3 example =="
set +e
run ./build/aoc --day 3 --problem 1 --example \
  --input input --output output \
  >build/aoc-day3.out 2>build/aoc-day3.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 3 exit $code"
  cat build/aoc-day3.err
  fail=1
else
  match day3-example "30" "$(cat build/aoc-day3.out)"
  match day3-stderr "ok" "$(cat build/aoc-day3.err)"
fi

say "== day 3 part 2 example =="
set +e
run ./build/aoc --day 3 --problem 2 --example \
  --input input --output output \
  >build/aoc-day3p2.out 2>build/aoc-day3p2.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 3 part 2 exit $code"
  cat build/aoc-day3p2.err
  fail=1
else
  match day3p2-example "6" "$(cat build/aoc-day3p2.out)"
  match day3p2-stderr "ok" "$(cat build/aoc-day3p2.err)"
fi

say "== day 4 example =="
set +e
run ./build/aoc --day 4 --problem 1 --example \
  --input input --output output \
  >build/aoc-day4.out 2>build/aoc-day4.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 4 exit $code"
  cat build/aoc-day4.err
  fail=1
else
  match day4-example "16" "$(cat build/aoc-day4.out)"
  match day4-stderr "ok" "$(cat build/aoc-day4.err)"
fi

say "== day 4 part 2 example =="
set +e
run ./build/aoc --day 4 --problem 2 --example \
  --input input --output output \
  >build/aoc-day4p2.out 2>build/aoc-day4p2.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 4 part 2 exit $code"
  cat build/aoc-day4p2.err
  fail=1
else
  match day4p2-example "16" "$(cat build/aoc-day4p2.out)"
  match day4p2-stderr "ok" "$(cat build/aoc-day4p2.err)"
fi

say "== day 5 example =="
set +e
run ./build/aoc --day 5 --problem 1 --example \
  --input input --output output \
  >build/aoc-day5.out 2>build/aoc-day5.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 5 exit $code"
  cat build/aoc-day5.err
  fail=1
else
  match day5-example "4268" "$(cat build/aoc-day5.out)"
  match day5-stderr "ok" "$(cat build/aoc-day5.err)"
fi

say "== day 5 part 2 example =="
set +e
run ./build/aoc --day 5 --problem 2 --example \
  --input input --output output \
  >build/aoc-day5p2.out 2>build/aoc-day5p2.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 5 part 2 exit $code"
  cat build/aoc-day5p2.err
  fail=1
else
  match day5p2-example "35332647" "$(cat build/aoc-day5p2.out)"
  match day5p2-stderr "ok" "$(cat build/aoc-day5p2.err)"
fi

say "== day 6 example =="
set +e
run ./build/aoc --day 6 --problem 1 --example \
  --input input --output output \
  >build/aoc-day6.out 2>build/aoc-day6.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 6 exit $code"
  cat build/aoc-day6.err
  fail=1
else
  match day6-example "6" "$(cat build/aoc-day6.out)"
  match day6-stderr "ok" "$(cat build/aoc-day6.err)"
fi

say "== day 6 part 2 example =="
set +e
run ./build/aoc --day 6 --problem 2 --example \
  --input input --output output \
  >build/aoc-day6p2.out 2>build/aoc-day6p2.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 6 part 2 exit $code"
  cat build/aoc-day6p2.err
  fail=1
else
  match day6p2-example "12,22" "$(cat build/aoc-day6p2.out)"
  match day6p2-stderr "ok" "$(cat build/aoc-day6p2.err)"
fi

say "== day 7 example =="
set +e
run ./build/aoc --day 7 --problem 1 --example \
  --input input --output output \
  >build/aoc-day7.out 2>build/aoc-day7.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 7 exit $code"
  cat build/aoc-day7.err
  fail=1
else
  match day7-example "10185,13797" "$(cat build/aoc-day7.out)"
  match day7-stderr "ok" "$(cat build/aoc-day7.err)"
fi

say "== day 8 example =="
set +e
run ./build/aoc --day 8 --problem 1 --example \
  --input input --output output \
  >build/aoc-day8.out 2>build/aoc-day8.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 8 exit $code"
  cat build/aoc-day8.err
  fail=1
else
  match day8-example "dceacbed" "$(cat build/aoc-day8.out)"
  match day8-stderr "ok" "$(cat build/aoc-day8.err)"
fi

say "== day 8 part 2 example =="
set +e
run ./build/aoc --day 8 --problem 2 --example \
  --input input --output output \
  >build/aoc-day8p2.out 2>build/aoc-day8p2.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 8 part 2 exit $code"
  cat build/aoc-day8p2.err
  fail=1
else
  match day8p2-example "edebcaac" "$(cat build/aoc-day8p2.out)"
  match day8p2-stderr "ok" "$(cat build/aoc-day8p2.err)"
fi

say "== day 9 example =="
set +e
run ./build/aoc --day 9 --problem 1 --example \
  --input input --output output \
  >build/aoc-day9.out 2>build/aoc-day9.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 9 exit $code"
  cat build/aoc-day9.err
  fail=1
else
  match day9-example "290521" "$(cat build/aoc-day9.out)"
  match day9-stderr "ok" "$(cat build/aoc-day9.err)"
fi

say "== day 9 part 2 example =="
set +e
run ./build/aoc --day 9 --problem 2 --example \
  --input input --output output \
  >build/aoc-day9p2.out 2>build/aoc-day9p2.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 9 part 2 exit $code"
  cat build/aoc-day9p2.err
  fail=1
else
  match day9p2-example "662985" "$(cat build/aoc-day9p2.out)"
  match day9p2-stderr "ok" "$(cat build/aoc-day9p2.err)"
fi

say "== day 10 example =="
set +e
run ./build/aoc --day 10 --problem 1 --example \
  --input input --output output \
  >build/aoc-day10.out 2>build/aoc-day10.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 10 exit $code"
  cat build/aoc-day10.err
  fail=1
else
  match day10-example "48384" "$(cat build/aoc-day10.out)"
  match day10-stderr "ok" "$(cat build/aoc-day10.err)"
fi

say "== day 10 part 2 example =="
set +e
run ./build/aoc --day 10 --problem 2 --example \
  --input input --output output \
  >build/aoc-day10p2.out 2>build/aoc-day10p2.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 10 part 2 exit $code"
  cat build/aoc-day10p2.err
  fail=1
else
  match day10p2-example "11424" "$(cat build/aoc-day10p2.out)"
  match day10p2-stderr "ok" "$(cat build/aoc-day10p2.err)"
fi

say "== day 11 example =="
set +e
run ./build/aoc --day 11 --problem 1 --example \
  --input input --output output \
  >build/aoc-day11.out 2>build/aoc-day11.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 11 exit $code"
  cat build/aoc-day11.err
  fail=1
else
  match day11-example "3545" "$(cat build/aoc-day11.out)"
  match day11-stderr "ok" "$(cat build/aoc-day11.err)"
fi

say "== day 11 part 2 example =="
set +e
run ./build/aoc --day 11 --problem 2 --example \
  --input input --output output \
  >build/aoc-day11p2.out 2>build/aoc-day11p2.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 11 part 2 exit $code"
  cat build/aoc-day11p2.err
  fail=1
else
  match day11p2-example "40" "$(cat build/aoc-day11p2.out)"
  match day11p2-stderr "ok" "$(cat build/aoc-day11p2.err)"
fi

say "== day 12 example =="
set +e
run ./build/aoc --day 12 --problem 1 --example \
  --input input --output output \
  >build/aoc-day12.out 2>build/aoc-day12.err
code=$?
set -e
if [ "$code" -ne 0 ]; then
  say "FAIL day 12 exit $code"
  cat build/aoc-day12.err
  fail=1
else
  match day12-example "19472200" "$(cat build/aoc-day12.out)"
  match day12-stderr "ok" "$(cat build/aoc-day12.err)"
fi

if [ "$fail" -ne 0 ]; then
  say "check failed"
  exit 1
fi
say "check passed"
