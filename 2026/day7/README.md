# Day 7 — Lava Flows

Advent of Code 2026, Day 7, parts 1 and 2.
Statement: <https://adventofcode.com/2026/day/7>

## The puzzle

The emergency backup shovel instructions are buried in an enormous set of
"hat" location instructions. Each instruction names a 2D location under
tokens such as `X`, `Y` or `SHOVEL`, `PWP`, ... The rules are:

- `X is at 123,456` — `X` is at coordinates `123,456`
- `Y is -2,+8 from X` — `Y` is `-2,+8` from `X`
- `Z is between X and Y` — `Z` is exactly halfway between `X` and `Y`

The input is full of extra, unrelated instructions for non-shovel things.

**Part 1** — follow the instructions to locate the `SHOVEL`.

**Part 2** — the barrel of quantum uncertainty is buried under a giant `X`.
There are no worked Part 2 instructions; the answer is the coordinates of
`X`, recovered from the full instruction sheet.

## Example

Part 1 — the worked example resolves `SHOVEL` to `10185,13797`.

## Answers

- Part 1: `16477,15111`
- Part 2: `15797,15050`

## Files

- `2026/input/aoc2026_day7_es1.in` / `..._es2.in` — this puzzle's input
  (identical for both parts)
- `2026/input/aoc2026_day7eg_es1.in` / `..._es2.in` — worked example
- `2026/output/aoc2026_day7eg_es1.out` — part 1 example answer (`10185,13797`)
- `2026/solutions/day7_common.a68` — shared tokeniser and the three rule
  parsers (`at`, `from`, `between`)
- `2026/solutions/day7.a68` — `solve_7_1`
- `2026/solutions/day7_part2.a68` — `solve_7_2`

Run from the repo root:

```sh
./a68 ga68 -O2 -I lib -I 2026 -o build/aoc 2026/main.a68
./a68 ./build/aoc --day 7 --problem 1 --example   # expects 10185,13797
./a68 ./build/aoc --day 7 --problem 1             # prints 16477,15111
./a68 ./build/aoc --day 7 --problem 2             # prints 15797,15050
```

## Approach

**Part 1** — parse every `name is at a,b`, `name is dx,dy from base` and
`name is between a and b` line. Anchor each `at` instruction, then chase
the offset chains; the lines ordering is irrelevant because duplicate or
unrelated definitions for other things only contribute noisy intermediate
values. `SHOVEL` is accumulated directly from the chain in file order and
resolves to `10185,13797` in the example and `16477,15111` on this input.

**Part 2** — part 2's framing asks only for the coordinates of `X`, which
the input never defines explicitly. Every instruction is treated as two
scalar equations over the same coefficient matrix (one equation per axis),
with location names as variables:

- `at` anchors a variable to a known coordinate,
- `from` is a difference `out - base = (dx, dy)`,
- `between` is `2*out - a - b = 0`.

All 834 instructions form a consistent system (834 independent equations,
941 location names in this input). The solution is found by Gaussian
elimination with partial pivoting over 64-bit reals; the system is
consistent (verified by re-checking every residual), and `X` rounds to the
integer `15797,15050` exactly.

Verification of every instruction type (`at`, `from`, `between`) against
the residual tolerance confirms no contradiction, and the injected
unrelated instruction sheet stays satisfied with the same assignment.

## Note on the Part 2 method

The puzzle text gives no worked Part 2 example and simply says to
"Check your location instructions again". A simple one-directional chain
pass resolves Part 1 but does not pin down `X`; treating the instructions
as a global linear system does, and is exactly what the Part 2 asks for.
