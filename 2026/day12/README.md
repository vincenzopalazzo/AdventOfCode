# Day 12 — Unfathomable Workshop

Advent of Code 2026, Day 12, part 1.
Statement: <https://adventofcode.com/2026/day/12>

## The puzzle

The schematic describes rooms; each room type has a single-character name and
can be deployed any number of times in either recursive mode (rooms expand
into copies of other rooms) or mundane mode (walls and floors).

**Part 1** — start with a recursive deployment of room `T`, perform a total of
eight recursive expansions, then deploy every room in your resulting map in
mundane mode. Find the fewest steps required to get from any empty space in
the leftmost column to any empty space in the rightmost column.

There is no part 2 in the usual sense: the back half of the puzzle is a
single **[Deliver The Supplies]** button that ends Advent of Code 2026
(starts the mission wrap-up once you have the stars). Pressing it without an
answer field completes the event.

## Answers

- Part 1: `1081927349289874`
- Part 2: none — pressing **Deliver The Supplies** finishes the year
  (24\* / 2026).

Both halves of the mission were confirmed on <https://adventofcode.com/2026/day/12>
(part 1 2026-12-12).

## Files

- `2026/input/aoc2026_day12_es1.in` / `..._es2.in` — this puzzle's input
  (36 room types, 19x19 grids; identical for both parts)
- `2026/input/aoc2026_day12eg_es1.in` / `..._es2.in` — worked example
  (4 room types: `T`, `t`, `9`, `2`)
- `2026/output/aoc2026_day12eg_es1.out` — part 1 example answer (`19472200`)
- `2026/solutions/day12.a68` — `solve_12_1`

Run from the repo root:

```sh
./a68 ga68 -O2 -I lib -I 2026 -o build/aoc 2026/main.a68
./a68 ./build/aoc --day 12 --problem 1 --example   # expects 19472200
./a68 ./build/aoc --day 12 --problem 1             # prints 1081927349289874
```

## Approach

Materializing the eight recursive expansions literally would produce a grid
of about \(19^{9}\) tiles per side for the real input (~3.2×10^{11}) — far
too large to build or print. Instead the solution uses a macro-cost DP that
lifts door-to-door costs through the recursion tree, like evaluating a
context-free grammar with min-plus algebra.

**Part 1** — three layers:

1. `day12_base`: for each room type, one BFS over its mundane grid from each
   of the four outer-door ports (left, right, top, bottom — the puzzle's
   openings), filling a 4×4 table of door-to-door distances.
2. `day12_dp_room`: for each depth up to 8, for each room and each source
   side, a Dijkstra over `(cell, port)` states of the recursive blueprint
   grid. Moving between adjacent cells costs 1 tile; crossing a cell costs
   the child's macro-cost at depth − 1 (or the mundane BFS table at
   depth 0). The best distances to each opposite side become the
   depth-`d` macro-cost table for that room.
3. `day12_run`: after 8 expansions, read off the depth-9 macro-cost from
   the left door to the right door of room `T` and print it.

All arithmetic is `long int` (64-bit) — the answer
`1081927349289874` exceeds 32 bits by a wide margin. Port pairs that cannot
be reached are treated as infinity (unreachable cells keep `long −1`), never
as errors.

A Python reference harness agrees on the example output (`19472200`) and on
the personal input.
