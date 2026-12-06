# Day 20 — Infinite Elves and Infinite Houses

Advent of Code 2015, Day 20, parts 1 and 2.
Statement: <https://adventofcode.com/2015/day/20>

## The puzzle

Santa sends an infinite number of elves to deliver presents door-to-door.
Elf `n` visits houses `n`, `2n`, `3n`, … and, in part 1, delivers
`10 * n` presents at each house. The puzzle input is a threshold number of
presents.

**Part 1** — find the lowest house number that receives at least as many
presents as the input.

**Part 2** — each elf stops after delivering to 50 houses, so elf `e` only
contributes at houses `h` divisible by `e` with `h <= 50 * e`. Each visit
now delivers `11 * e` presents. Find the lowest house number reaching the
threshold.

## Examples

The first nine houses in part 1 receive:

```text
House 1: 10
House 2: 30
House 3: 40
House 4: 70
House 5: 60
House 6: 120
House 7: 80
House 8: 150
House 9: 130
```

## Approach

For each candidate house, enumerate divisor pairs `(d, n/d)` up to
`floor(sqrt(n))`. Squaring the root check uses integer arithmetic, and no
list of all presents is built.

- Part 1: every divisor `d` contributes `10 * d`.
- Part 2: contributes only when `n <= d * 50`, at `11 * d`.

The search walks upward from house 1; the puzzle input for this account is
`36000000`, and this input yields `831600` for part 1 and `884520` for
part 2.

## Files

- `main.roc` — both parts; reads the threshold from stdin and prints
  `part1 <answer>` and `part2 <answer>`.
- `inputs/aoc2015_day20.in` — this puzzle's personal input.

Run from `2015/`:

```sh
PATH="$HOME/.local/bin:$PATH" roc run --opt=speed day20/main.roc < inputs/aoc2015_day20.in
```

## Answers

- Part 1: `831600` — accepted
- Part 2: `884520` — accepted (Day 20 complete)
