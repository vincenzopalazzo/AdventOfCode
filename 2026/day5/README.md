# Day 5 — Rhythmic Factory

Advent of Code 2026, Day 5, parts 1 and 2.
Statement: <https://adventofcode.com/2026/day/5>

## The puzzle

Inside a fancy microwave, the screen starts at `0` and an unusual set of
buttons is available. The buttons (your puzzle input) are any of:

- `[A]` — append digit `A` (`0` is replaced by `A`)
- `[*A]` — multiply by `A`
- `[/A]` — divide by `A`, rounded down
- `[A->B]` — replace every digit `A` with digit `B`
- `[oct]` — replace the display with the octal representation of the value (as digits)
- `[bksp]` — remove the rightmost digit (one digit becomes `0`)

**Part 1** — starting from `0`, sum every distinct number reachable in at
most three button presses.

**Part 2** — any number of button presses is allowed, but the screen can
hold at most four digits; a button that would exceed four digits does
nothing. Sum every distinct number reachable at all.

## Examples

Part 1 — buttons `[9] [*9] [/2] [1->9] [oct] [bksp]`, at most three
presses: the 22 distinct values sum to `4268`.

Part 2 — same buttons, unlimited presses with a 4-digit safety cap: the
example sum is `35332647`.

## Files

- `2026/input/aoc2026_day5_es1.in` / `..._es2.in` — this puzzle's input
  (identical for both parts)
- `2026/input/aoc2026_day5eg_es1.in` / `..._es2.in` — worked example
- `2026/output/aoc2026_day5eg_es1.out` — part 1 example answer (`4268`)
- `2026/output/aoc2026_day5eg_es2.out` — part 2 example answer (`35332647`)
- `2026/solutions/day5.a68` — `apply_button`, `digit_val` and `solve_5_1`
- `2026/solutions/day5_part2.a68` — `apply_button_p2` and `solve_5_2`

Run from `2026/`:

```sh
../a68 ga68 -O2 -I ../lib -I . -o aoc main.a68
../a68 ./aoc --day 5 --problem 1 --example   # expects 4268
../a68 ./aoc --day 5 --problem 2 --example   # expects 35332647
../a68 ./aoc --day 5 --problem 1             # part 1 answer
../a68 ./aoc --day 5 --problem 2             # part 2 answer
```

## Approach

Part 1: enumerate `0`'s depth-1, depth-2 and depth-3 images over all
buttons, adding each value to a distinct-value list; sum it. The example
buttons produce 22 distinct values.

Part 2: BFS from `0` over the 0..9999 state space (the values are bounded
by the four-digit safety cap), applying every button; queue the unseen
values. Sum the `seen` set. The example reaches 8040 distinct values;
this puzzle's input reaches 8793.

Both parts were cross-checked against an independent Python
implementation.

## Answers

- Part 1: `17925` — accepted (one gold star)
- Part 2: `41404222` — accepted (Day 5 complete)

Worked examples pass through the `check.sh` harness (part 1: `4268`;
part 2: `35332647`).
