# Day 6 — Obscured Airfield

Advent of Code 2026, Day 6, parts 1 and 2.
Statement: <https://adventofcode.com/2026/day/6>

## The puzzle

The airfield's lighting system is a large, square grid of lights; wires
connect orthogonally adjacent lights. The instruction manual (your puzzle
input) lists wires between light IDs.

**Part 1** — analyze the wire connections described in the manual. What
is the ID of the light which is exactly in the middle of the grid?

**Part 2** — the lighting system must be positioned in exactly one
correct orientation, fixed by placing the lights with IDs `1`, `2` and
`3` at specific coordinates:

- `1` → `47,30` · `2` → `29,59` · `3` → `56,35`

"Once the lighting system is correctly positioned, what are the
coordinates of the light with ID `2026`?"

## Examples

Part 1 — the small manual (`7-8` / `6-9,8` / `1-4,6` / `5-7,6,2` /
`9-2,4` / `3-1` / `8-3`) describes a 3×3 grid and the middle light is
`6`.

Part 2 — same manual; placing ID `1` at `11,20`, ID `2` at `10,22` and
ID `3` at `12,20` leaves ID `7` at `12,22`. The puzzle asks for the
light that plays the same role in the real input: ID `2026`.

## Files

- `2026/input/aoc2026_day6_es1.in` / `..._es2.in` — this puzzle's input
  (identical for both parts)
- `2026/input/aoc2026_day6eg_es1.in` / `..._es2.in` — worked example
- `2026/output/aoc2026_day6eg_es1.out` — part 1 example answer (`6`)
- `2026/output/aoc2026_day6eg_es2.out` — part 2 example answer (`12,22`)
- `2026/solutions/day6_common.a68` — shared manual parser, BFS-distance
  walk and unit-grid embedding (`day6_embed`)
- `2026/solutions/day6.a68` — `solve_6_1`
- `2026/solutions/day6_part2.a68` — `solve_6_2`

Run from `2026/`:

```sh
../a68 ga68 -O2 -I ../lib -I . -o aoc main.a68
../a68 ./aoc --day 6 --problem 1 --example   # expects 6
../a68 ./aoc --day 6 --problem 2 --example   # expects 12,22
../a68 ./aoc --day 6 --problem 1             # part 1 answer
../a68 ./aoc --day 6 --problem 2             # part 2 answer
```

## Approach

The manual's connectivity graph is exactly the *N×N* grid graph itself:
interior nodes have degree 4, edge non-corner nodes degree 3, the four
corners degree 2. Degree and count confirm *N*² nodes, so *N* is `isqrt`
of the node count (*N* = 3 in the example, *N* = 41 in this input).

Embedding is deterministic: anchor one corner at `(0,0)` and its two
neighbours at `(1,0)` and `(0,1)` (filtered by graph distance parity),
then repeatedly assign every unplaced node whose candidate cells (cells
at distance `dist` from the corner, adjacent to all assigned neighbours)
narrow to a single cell. The eight dihedral symmetries fix the middle
cell, so part 1's answer is unique regardless of orientation.

Part 2 solves absolute placement from the three anchor
correspondences: for each of the eight dihedral candidates *R* find the
uniform scale *s* and translation *t* such that the unit-grid images of
lights 1, 2, 3 land exactly on the given absolute coordinates, then
apply the same map to light `2026`. The puzzle fixes anchor coordinates
per context (example vs. real input) and the query ID per context
(`7` vs. `2026`); both are hard-coded from the statement. Part 2
anchors: reflection across a vertical axis plus translation `(60,26)`
for this input (`s = 1`).

Both parts were cross-checked against an independent Python
implementation.

## Answers

- Part 1: `1492` — accepted (one gold star)
- Part 2: `46,48` — accepted (Day 6 complete)

Worked examples pass through the `check.sh` harness (part 1: `6`;
part 2: `12,22`).
