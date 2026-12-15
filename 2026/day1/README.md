# Day 1 — Dusty Shed

Advent of Code 2026, Day 1, parts 1 and 2.
Statement: <https://adventofcode.com/2026/day/1>

## The puzzle

The Elves lost the inventory records for a train full of crates. Every
container is labelled with the ID number of the type of thing it holds, and
the puzzle input is the list of ID numbers, one per line.

**Part 1** — find the three IDs that appear most often in the list, and
multiply them together.

**Part 2** — find the three IDs that appear least often (ignoring IDs that
never appear), and multiply them together.

The worked example in the statement:

```
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
```

The three most common IDs are 76, 57 and 43, and `76 * 57 * 43 = 186276`.
The three least common are 45, 78 and 55, and `45 * 78 * 55 = 193050`.

## Files

- `2026/input/aoc2026_day1_es1.in` / `..._es2.in` — this puzzle's input
  (identical for both parts, per AoC)
- `2026/input/aoc2026_day1eg_es1.in` / `..._es2.in` — the worked example
- `2026/output/aoc2026_day1eg_es1.out` — known answer for part 1 (`186276`)
- `2026/output/aoc2026_day1eg_es2.out` — known answer for part 2 (`193050`)
- `2026/solutions/day1.a68` — `solve_1_1` and `solve_1_2`

Run from `2026/`:

```sh
../a68 ga68 -O2 -I ../lib -I . -o aoc main.a68
../a68 ./aoc --day 1 --problem 1 --example   # expects 186276
../a68 ./aoc --day 1 --problem 2 --example   # expects 193050
../a68 ./aoc --day 1 --problem 1             # part 1 answer
../a68 ./aoc --day 1 --problem 2             # part 2 answer
```

Both parts share the same two-pass structure:

1. First pass finds the largest ID, so the occurrence row can be sized
   exactly.
2. Second pass counts how many times each ID appears. Counts are stored one
   past their index (`counts[v + 1]`) so that ID `0` works too.
3. A final sweep keeps the three IDs with the largest (part 1) or smallest
   non-zero (part 2) counts, then multiplies them.

The part 2 sweep skips IDs with a zero count — otherwise the "least common"
IDs would be IDs that never appear, which is not the puzzle.

## Answers

- Part 1: `71020800` — accepted (one gold star)
- Part 2: `31507434` — accepted (Day 1 complete)

Both cross-checked with an independent `collections.Counter` pass before
submission. The top-3 and bottom-3 selections in the real input are
unambiguous (counts 7/6/6 and 1/1/2 respectively).
