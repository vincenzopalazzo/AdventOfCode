# Day 8 — Word Pass

Advent of Code 2026, Day 8, parts 1 and 2.
Statement: <https://adventofcode.com/2026/day/8>

## The puzzle

The pass password word is generated from a seed string of letters by a
string extension algorithm, plus two parameters: where the password starts
in the extended string and how long it is.

- The seed starts the string.
- On each step `N` (starting with `N = 1`), take the `N` letters starting
  from the `N`th letter of the string and copy them, in reverse order, to
  the end of the string.
- Once the string is 1 letter past the last needed letter, read the
  password from the requested start position.

**Part 1** — extend the seed until the password fits, then read it.

**Part 2** — the `Password start` value gains `100000000000000`.

## Answers

- Part 1: `dctjhkfcdrjhdctj`
- Part 2: `kfcthjrdkfcchkfc`

## Files

- `2026/input/aoc2026_day8_es1.in` — this puzzle's input; part 2 uses the
  same file semantics (the `+100000000000000` is applied in code)
- `2026/input/aoc2026_day8_es2.in` — same seed and parameters (part 2)
- `2026/input/aoc2026_day8eg_es1.in` / `..._eg_es2.in` — worked example
  (`Seed: abcde Password start: 60 Password length: 8`)
- `2026/output/aoc2026_day8eg_es1.out` — part 1 example answer (`dceacbed`)
- `2026/output/aoc2026_day8eg_es2.out` — part 2 example answer (`edebcaac`,
  verified independently against an O(log n) recursive reference before
  submission; the puzzle page prints no worked answer for part 2)
- `2026/solutions/day8.a68` — `day8_parse`, `day8_extend`,
  `show_long`/`parse_long` (64-bit integers through decimal strings; no
  `ga68` 64-bit mode conversions exist), `day8_letter` and
  `solve_8_1`/`solve_8_2`

Run from the repo root:

```sh
./a68 ga68 -O2 -I lib -I 2026 -o build/aoc 2026/main.a68
./a68 ./build/aoc --day 8 --problem 1 --example   # expects dceacbed
./a68 ./build/aoc --day 8 --problem 1             # prints dctjhkfcdrjhdctj
./a68 ./build/aoc --day 8 --problem 2 --example   # expects edebcaac
./a68 ./build/aoc --day 8 --problem 2             # prints kfcthjrdkfcchkfc
```

## Approach

**Part 1** — tokenise `Seed: <letters> Password start: <n> Password
length: <n>` once, then extend `s <- s + reverse(s[n..2n-1])` until
`UPB s >= start + length`, and slice off the password. The example
reproduces `dceacbed`.

**Part 2** — the requested positions are around `10¹⁴`, so materialising
the extension is out of the question (a 1-based string would need on the
order of 100 TB). Instead, `day8_letter` computes the letter at any
absolute 1-based position directly: given position `q`, binary-search the
least step `j` with `seed_len + j(j+1)/2 >= q`, then mirror the
position through the reversed segment appended at step `j`
(`q <- 2j - 1 - (q - seed_len - j(j-1)/2 - 1)`) until `q` is inside the
seed itself. 64-bit `long int` arithmetic is done entirely through
hand-written decimal conversion (`show_long`), because `ga68` has no
`long int` ↔ `int` narrowing coercion, and `%` is integer division
while `%*` is modulo.

The recursive lookup was cross-checked against a Python reference on both
examples (`dceacbed`, `edebcaac`) and on the real input
(`kfcthjrdkfcchkfc`).
