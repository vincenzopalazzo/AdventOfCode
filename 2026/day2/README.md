# Day 2 — Fulminating Farmland

Advent of Code 2026, Day 2, parts 1 and 2.
Statement: <https://adventofcode.com/2026/day/2>

## The puzzle

The farm collects thunder. The Elves are tinkering with a robot that
waters, fertilizes and weeds by following a long series of colorful
waypoints. The waypoints repeat in a fixed cycle of six colors:

```
r o y g b v   (red, orange, yellow, green, blue, violet)
```

The robot starts at a red waypoint (position 0). The puzzle input is the
robot's program: a string of color letters. For each instruction, the
robot travels to the **very next** waypoint of the indicated color after
its current position — the next waypoint strictly in front of it, in the
infinite `roygbv` sequence.

**Part 1** — total distance traveled when following the program as
written.

**Part 2** — the Elves may only *rearrange* the instructions in the
program (some keyboard keys are broken). Whenever the robot is about to
move, it should get the instruction that makes it move the furthest.
What is the total distance traveled by the optimally rearranged
program?

## Examples

Part 1:

- `obbvb` → `16`
- `roygbv` → `11`
- `vbgyor` → `30`
- `vvvvvv` → `35`

Part 2:

- `rybryb` → `rrbbyy`, total `32`
- `vrvbvg` → `rvvvbg`, total `33`
- `groovyyoyo` → total `55`
- `roygbvroygbvroygbv` → total `103`

## Files

- `2026/input/aoc2026_day2_es1.in` / `..._es2.in` — this puzzle's input
  (identical for both parts)
- `2026/input/aoc2026_day2eg_es1.in` / `..._es2.in` — worked example
- `2026/output/aoc2026_day2eg_es1.out` — part 1 example answer (`16`)
- `2026/output/aoc2026_day2eg_es2.out` — part 2 example answer (`32`)
- `2026/solutions/day2.a68` — `solve_2_1`
- `2026/solutions/day2_part2.a68` — `solve_2_2`

Run from `2026/`:

```sh
../a68 ga68 -O2 -I ../lib -I . -o aoc main.a68
../a68 ./aoc --day 2 --problem 1 --example   # expects 16
../a68 ./aoc --day 2 --problem 2 --example   # expects 32
../a68 ./aoc --day 2 --problem 1             # part 1 answer
../a68 ./aoc --day 2 --problem 2             # part 2 answer
```

## Approach

The waypoints sit at positions `0, 1, 2, ...` colored by `position mod
6` (`r o y g b v`). For an instruction with cycle index `ci` at position
`p`, the next waypoint of that color is at

```
d = ((ci - (p mod 6)) + 6) mod 6,   with d = 6 when the result is 0
p += d
```

**Part 1** sums `d` over the program.

**Part 2** counts the instructions by color, then greedily picks at
every step the remaining color with the largest `d`. This is exact: the
six distances from any fixed position to the six colors are always a
permutation of `1..6` (color equal to `p mod 6` gives 6, the others give
1–5), so the best remaining choice is unique and the greedy never gets
stuck on ties. Total work is `O(len(program) * 6)`.

## Answers

- Part 1: `3315` — accepted (one gold star)
- Part 2: `5407` — accepted (Day 2 complete)

Both cross-checked against an independent Python implementation, and all
worked examples in the statement pass through the `check.sh` harness
(part 1: `16`; part 2: `32`, plus `33`, `55`, `103` verified offline).
