# Day 9 — Peaceful Parlor

Advent of Code 2026, Day 9, parts 1 and 2.
Statement: <https://adventofcode.com/2026/day/9>

## The puzzle

An ice cream shop's mainboard holds a circuit of *traces* — colored
rails — and the printer hints come from logic rules, not from a hint
list. Every tile that is not `#` is a trace, and each connects in exactly
two of its four directions. A damaged `.` trace can be pinned down one
shape at a time: whenever every other candidate shape can't satisfy the
rules, the trace must be that shape.

- `|` takes 2 µs, `-` takes 3, `F` takes 5, `7` takes 7, `L` takes 11,
  `J` takes 13.
- A trace at row `r`, column `c` (0-based) multiplies its print time by
  `1 + r + 1000*c`.
- The hints (Part 1):
  - every trace's direction must land on a non-obstruction that faces
    back (has a candidate shape pointing at this tile), and
  - if every surviving candidate of the neighbour must face this tile,
    this tile must face the neighbour.

Removing impossible candidates until nothing more can be removed
(arc-consistency) reproduces exactly the traces the Elves could deduce.

**Part 2** — one more rule, from the single connected circuit hint: a
cell that touches one end of a chain of decided traces must not connect
to the far end of that chain, since that would close a loop early and
leave part of the board off the main loop.

## Answers

- Part 1: `8151236441`
- Part 2: `8828099725`

Both accepted on <https://adventofcode.com/2026/day/9> (2026-12-10).

## Files

- `2026/input/aoc2026_day9_es1.in` / `..._es2.in` — this puzzle's input
  (same board for both parts)
- `2026/input/aoc2026_day9eg_es1.in` / `..._es2.in` — worked example
  (6×6, shared by both parts)
- `2026/output/aoc2026_day9eg_es1.out` — part 1 example answer (`290521`)
- `2026/output/aoc2026_day9eg_es2.out` — part 2 example answer (`662985`)
- `2026/solutions/day9.a68` — `solve_9_1` / `solve_9_2`
  (`day9_solve` runs the two parts through the same inference fixpoint;
  Part 2 additionally applies the "no premature subloop" rule)

Run from the repo root:

```sh
./a68 ga68 -O2 -I lib -I 2026 -o build/aoc 2026/main.a68
./a68 ./build/aoc --day 9 --problem 1 --example   # expects 290521
./a68 ./build/aoc --day 9 --problem 2 --example   # expects 662985
./a68 ./build/aoc --day 9 --problem 1             # prints 8151236441
./a68 ./build/aoc --day 9 --problem 2             # prints 8828099725
```

## Approach

**Part 1** — flat array `[1:512, 1:512, 1:6]bool cand` of per-tile shape
candidates (`g[j, k] = "#"` ⇒ all false). The inference runs to a fixed
point by elimination, applying two arc-consistency rules from the
statement's hint list: every direction must land on a tile whose
candidates face back, and a tile forced to face its neighbour by the
neighbour's all-facing-back candidates must itself face it. Every trace
pinned to one shape is multiplied by `1 + r + 1000*c` and accumulated as
`long int`. (`ga68` has no `long int` ↔ `int` coercion, so the sum runs
through `parse_long`/`show_long` decimal strings.)

**Part 2** — identical fixed point, plus the new arc-consistency rule
inspired by the single-circuit hint: for each direction, if the neighbour
in that direction is decided and faces this tile, follow the decided chain
until an undecided tile (board edge or obstruction ⇒ stop). A direction
pointing from this tile at that far end is forbidden: closing directly to
that end would seal the chain into a premature subloop. Both worked
examples (6×6 → 662985, 10×10 → 2663193) reproduce exactly, verified with
a Python reference before the port.
