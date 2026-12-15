# Day 4 — Perilous Pier

Advent of Code 2026, Day 4, parts 1 and 2.
Statement: <https://adventofcode.com/2026/day/4>

## The puzzle

At the North Pole port, shipping containers have damaged barcodes. Each
barcode is a sequence of the six colors `r o y g b v`, with illegible
positions given as `?`. A barcode printer reprints a barcode from an
ordered list of color instructions: once started, it repeats the
instruction sequence forever, cutting the output off at the desired
length. The printer charges per instruction, not per barcode length, so
the goal is to minimize the number of instructions.

**Part 1** — each line of the list is a barcode. Find the fewest
instructions that produce every barcode, in total.

**Part 2** — the list was actually one barcode all along; the newlines
don't belong to it. Strip the newlines and find the fewest instructions
that produce the single giant barcode.

## Examples

Part 1 (six barcodes):

- `rgbrgbrgbr` → `3` (`rgb`)
- `?rv` → `2` (`vr` prints `vrv`)
- `o??v???y` → `5` (`ovyvo`)
- `??bg?v??` → `4` (`bvbg`)
- `??b?????` → `1` (`b`)
- `???` → `1`
- total → `16`

Part 2 — the example document, newlines stripped, needs a minimum of
`16` instructions (e.g. `rrovbrgogryybvro`).

## Files

- `2026/input/aoc2026_day4_es1.in` / `..._es2.in` — this puzzle's input
  (identical for both parts)
- `2026/input/aoc2026_day4eg_es1.in` / `..._es2.in` — worked example
- `2026/output/aoc2026_day4eg_es1.out` — part 1 example answer (`16`)
- `2026/output/aoc2026_day4eg_es2.out` — part 2 example answer (`16`)
- `2026/solutions/day4.a68` — `min_instructions` (shared helper) and `solve_4_1`
- `2026/solutions/day4_part2.a68` — `solve_4_2`

Run from `2026/`:

```sh
../a68 ga68 -O2 -I ../lib -I . -o aoc main.a68
../a68 ./aoc --day 4 --problem 1 --example   # expects 16
../a68 ./aoc --day 4 --problem 2 --example   # expects 16
../a68 ./aoc --day 4 --problem 1             # part 1 answer
../a68 ./aoc --day 4 --problem 2             # part 2 answer
```

## Approach

Both parts reduce to one primitive, `min_instructions(bc)`. A candidate
instruction sequence of length `k` prints position `i` from instruction
`i mod k`. For the sequence to produce the barcode, every legible
position in a residue class `i ≡ a (mod k)` must hold the same color.
Scan `k` from 1 upward, testing `O(n)` residues per candidate; the first
consistent `k` is minimal. `O(n²)` worst case; the real input is 20,000
characters and the answer (`1782`) was found quickly.

Part 1 sums the minima of the 3,967 barcodes in the list. Part 2 applies
the same primitive to the 20,000-character document with newlines
stripped.

## Answers

- Part 1: `8135` — accepted (one gold star)
- Part 2: `1782` — accepted (Day 4 complete)

Both cross-checked against an independent Python implementation, and the
worked examples pass through the `check.sh` harness (part 1: `16`;
part 2: `16`).
