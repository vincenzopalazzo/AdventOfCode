#!/bin/sh
# Build the freestanding aarch64 assembly solutions and verify every
# published example and real input.  On an aarch64 Linux host with GNU
# as/ld on PATH it runs directly; everywhere else it re-executes inside
# the arm64 container described by ../a68.
set -eu

here=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
root=$(dirname "$here")
cd "$root"

if [ "${1:-}" != "--inner" ]; then
  if [ "$(uname -m 2>/dev/null || true)" = "aarch64" ] &&
     command -v as >/dev/null 2>&1 &&
     command -v ld >/dev/null 2>&1; then
    exec sh "$0" --inner
  fi
  exec "$root/a68" sh asm/check.sh --inner
fi

mkdir -p build/asm
fail=0

say() { printf '%s\n' "$*"; }

check() {
  name=$1
  want=$2
  stderr_mode=$3
  shift 3
  if got=$(./build/asm/aoc "$@" 2>build/asm/err); then
    rc=0
  else
    rc=$?
  fi
  err=$(cat build/asm/err)
  good=1
  [ "$rc" -eq 0 ] || good=0
  [ "$got" = "$want" ] || good=0
  if [ "$stderr_mode" = "ok" ] && [ "$err" != "ok" ]; then
    good=0
  fi
  if [ "$good" -eq 1 ]; then
    say "ok $name"
  else
    say "FAIL $name (exit $rc)"
    printf ' got: %s\n want: %s\n' "$got" "$want"
    if [ -n "$err" ]; then
      printf ' stderr: %s\n' "$err"
    fi
    fail=1
  fi
}

say "== assembling aarch64 ELF =="
for f in runtime main day0 day1 day2 day3 day4 day5 day6 day7 day8 day9 day10 day11 day12; do
  as -o "build/asm/$f.o" "asm/$f.s"
done
ld -static -e _start -o build/asm/aoc \
  build/asm/runtime.o build/asm/main.o \
  build/asm/day0.o build/asm/day1.o build/asm/day2.o build/asm/day3.o \
  build/asm/day4.o build/asm/day5.o build/asm/day6.o build/asm/day7.o \
  build/asm/day8.o build/asm/day9.o build/asm/day10.o build/asm/day11.o \
  build/asm/day12.o
say "ok linked static binary"

check d0eg1 6 ok --day 0 --problem 1 --example
check d1eg1 186276 ok --day 1 --problem 1 --example
check d1eg2 193050 ok --day 1 --problem 2 --example
check d1p1 71020800 real --day 1 --problem 1
check d1p2 31507434 real --day 1 --problem 2
check d2eg1 16 ok --day 2 --problem 1 --example
check d2eg2 32 ok --day 2 --problem 2 --example
check d2p1 3315 real --day 2 --problem 1
check d2p2 5407 real --day 2 --problem 2
check d3eg1 30 ok --day 3 --problem 1 --example
check d3eg2 6 ok --day 3 --problem 2 --example
check d3p1 400 real --day 3 --problem 1
check d3p2 2228 real --day 3 --problem 2
check d4eg1 16 ok --day 4 --problem 1 --example
check d4eg2 16 ok --day 4 --problem 2 --example
check d4p1 8135 real --day 4 --problem 1
check d4p2 1782 real --day 4 --problem 2
check d5eg1 4268 ok --day 5 --problem 1 --example
check d5eg2 35332647 ok --day 5 --problem 2 --example
check d5p1 17925 real --day 5 --problem 1
check d5p2 41404222 real --day 5 --problem 2
check d6eg1 6 ok --day 6 --problem 1 --example
check d6eg2 12,22 ok --day 6 --problem 2 --example
check d6p1 1492 real --day 6 --problem 1
check d6p2 46,48 real --day 6 --problem 2
check d7eg1 10185,13797 ok --day 7 --problem 1 --example
check d7eg2 0,0 real --day 7 --problem 2 --example
check d7p1 16477,15111 real --day 7 --problem 1
check d7p2 15797,15050 real --day 7 --problem 2
check d8eg1 dceacbed ok --day 8 --problem 1 --example
check d8eg2 edebcaac ok --day 8 --problem 2 --example
check d8p1 dctjhkfcdrjhdctj real --day 8 --problem 1
check d8p2 kfcthjrdkfcchkfc real --day 8 --problem 2
check d9eg1 290521 ok --day 9 --problem 1 --example
check d9eg2 662985 ok --day 9 --problem 2 --example
check d9p1 8151236441 real --day 9 --problem 1
check d9p2 8828099725 real --day 9 --problem 2
check d10eg1 48384 ok --day 10 --problem 1 --example
check d10eg2 11424 ok --day 10 --problem 2 --example
check d10p1 37190016000 real --day 10 --problem 1
check d10p2 695520000 real --day 10 --problem 2
check d11eg1 3545 ok --day 11 --problem 1 --example
check d11eg2 40 ok --day 11 --problem 2 --example
check d11p1 14666648 real --day 11 --problem 1
check d11p2 242697312013440 real --day 11 --problem 2
check d12eg1 19472200 ok --day 12 --problem 1 --example
check d12p1 1081927349289874 real --day 12 --problem 1

if [ "$fail" -ne 0 ]; then
  say "asm check failed"
  exit 1
fi
say "asm check passed"
