# Day 3 — Foggy Forest

Advent of Code 2026, Day 3, parts 1 and 2.
Statement: <https://adventofcode.com/2026/day/3>

## The puzzle

The train stops in a misty forest. The Elves need high-quality petrichor,
and they hand you a map of the trees (`#` = tree, `.` = ground). The local
afforestation protocol plants trees in predictable, roughly evenly-spaced
arrangements — detectable from the map.

**Part 1** — count the number of grid-aligned squares whose four corners
are all trees.

**Part 2** — same question, but a square at any rotation counts, not only
horizontally/vertically aligned ones.

## Examples

Part 1:

- one-square maps → `1, 1, 1, 1`
- two-square maps → `2, 2, 2, 2`
- five-square map → `5`
- full 5×5 grid → `30`

Part 2:

- rotated one-square maps → `1, 1, 1, 1`
- six-square maps → `6, 6`
- five-square map → `5`
- full 7×7 grid → `196`

## Files

- `2026/input/aoc2026_day3_es1.in` / `..._es2.in` — this puzzle's input
  (identical for both parts)
- `2026/input/aoc2026_day3eg_es1.in` / `..._es2.in` — worked example
- `2026/output/aoc2026_day3eg_es1.out` — part 1 example answer (`30`)
- `2026/output/aoc2026_day3eg_es2.out` — part 2 example answer (`6`)
- `2026/solutions/day3.a68` — `solve_3_1`
- `2026/solutions/day3_part2.a68` — `solve_3_2`

Run from `2026/`:

```sh
../a68 ga68 -O2 -I ../lib -I . -o aoc main.a68
../a68 ./aoc --day 3 --problem 1 --example   # expects 30
../a68 ./aoc --day 3 --problem 2 --example   # expects 6
../a68 ./aoc --day 3 --problem 1             # part 1 answer
../a68 ./aoc --day 3 --problem 2             # part 2 answer
```

## Approach

**Part 1** is a direct enumeration: for every side length `s` from 1 to
`min(rows, cols) - 1`, and every grid cell `(r, c)`, check the four corners
`(r, c)`, `(r, c+s)`, `(r+s, c)`, `(r+s, c+s)`. `O(rows · cols · min(rows, cols))`,
which is trivial for the 141×141 input.

**Part 2** indexes the `T` tree coordinates and, for each ordered pair
`(A, B)`, treats `A→B` as one side of a candidate square. The other two
corners are `A + R90(B−A)` and `B + R90(B−A)`, where `R90(dr, dc) = (−dc, dr)`.
If both land on trees, exactly one square is counted. Each geometric square
is generated exactly four times (once per oriented side, always measured
with the interior on the left), so divide by 4. `O(T²)` — the input has
1,561 trees, about 2.4M ordered pairs.

## Answers

- Part 1: `400` — accepted (one gold star)
- Part 2: `2228` — accepted (Day 3 complete)

Both cross-checked against an independent Python implementation, and all
worked examples in the statement pass through the `check.sh` harness
(part 1: four 1s, four 2s, 5 and 30 re-verified offline; part 2:
`1, 1, 1, 1`, `6, 6`, `5`, `196`).
