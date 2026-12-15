# Day 11 — Sprawling Warehouse

Advent of Code 2026, Day 11, parts 1 and 2.
Statement: <https://adventofcode.com/2026/day/11>

## The puzzle

The warehouse logistics software runs two instruction forms, one per line:

    acc = acc + X
    acc = X - acc

each optionally gated by a conditional expression on the *pre-instruction*
value of the accumulator:

    ... if acc < Y    run only when acc < Y
    ... if acc > Y    run only when acc > Y

**Part 1** — initialize the accumulator to the item number of `pi`,
2026, execute the instructions from top to bottom, and read the final
accumulator: the ID of the location where the item is stored.

**Part 2** — the software's semantics are inverted: location IDs can
even be negative, and the question is the other direction —
**which location IDs produce the item number 2026**, and how many of
them exist. The example program has exactly 40 (listed in the puzzle).

## Answers

- Part 1: `14666648`
- Part 2: `242697312013440`

Both accepted on <https://adventofcode.com/2026/day/11> (part 1
2026-12-11, part 2 2026-12-11).

## Files

- `2026/input/aoc2026_day11_es1.in` / `..._es2.in` — this puzzle's input
  (170 instructions; identical for both parts)
- `2026/input/aoc2026_day11eg_es1.in` / `..._es2.in` — worked example
  (12 instructions)
- `2026/output/aoc2026_day11eg_es1.out` — part 1 example answer (`3545`)
- `2026/output/aoc2026_day11eg_es2.out` — part 2 example answer (`40`)
- `2026/solutions/day11.a68` — `solve_11_1` / `solve_11_2`

Run from the repo root:

```sh
./a68 ga68 -O2 -I lib -I 2026 -o build/aoc 2026/main.a68
./a68 ./build/aoc --day 11 --problem 1 --example   # expects 3545
./a68 ./build/aoc --day 11 --problem 2 --example   # expects 40
./a68 ./build/aoc --day 11 --problem 1             # prints 14666648
./a68 ./build/aoc --day 11 --problem 2             # prints 242697312013440
```

## Approach

**Part 1** — direct interpretation: the accumulator is initialized to
2026, tokens are split on single spaces, and each line is executed with
its gate re-evaluated on the current value of `acc`. All arithmetic is
`long int` (64-bit), with signed parsing of the X/Y literals, because
the raw input contains values like `137628047708038`.

**Part 2** — backward preimage. The semantics are a *piecewise-map*:
every instruction is either

      a → a + X               (acc = acc + X)
      a → X − a               (acc = X − acc)

applied either under a gate P (run only when P holds on the
pre-instruction value) or skipped when P fails. For backward analysis
every step is a *piecewise isometry*: a translation or reflection that
is either applied (branch A) or not applied (branch B).

The algorithm starts from the *unit* set `{2026}` (the output value of
the program is known) and iterates the instructions in reverse. At each
step the preimage of a **finite union of integer intervals** under a
step is again a finite union of integer intervals — translations shift
intervals, reflections shrink and re-bound them, and each branch is
intersected against the gate or its negation
(`acc < Y` → `(-∞, Y−1]` / `[Y, ∞)`, `acc > Y` → `[Y+1, ∞)` / `(-∞, Y]`).
So the implementation maintains parallel arrays `lo[]`, `hi[]` of
`long int`:

1. Scan the program once and store opcodes (`okind`/`ocond`/`ocmp`),
   X and Y (`ox`, `oy`), so no re-parsing per iteration.
2. For each instruction, iterate the intervals backward into a work set
   (`wlo`/`whi`): one interval may spawn one (branch A) or two intervals
   (branch A + branch B when gated).
3. Sort the work set by `lo` (quicksort `day11_qsort` over parallel
   arrays) and sweep-merge overlapping or touching intervals
   (`lo_next <= hi_cur + 1`).
4. After all instructions, the answer is the sum of `hi − lo + 1`
   over all remaining intervals.

The input produces 185,032 final intervals and a total of
`242697312013440` location IDs. The same backward pass in a Python
reference agrees on the example output (`40`, 19 intervals) and on the
personal input.
