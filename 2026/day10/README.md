# Day 10 — Icy Expanse

Advent of Code 2026, Day 10, parts 1 and 2.
Statement: <https://adventofcode.com/2026/day/10>

## The puzzle

The train stops at a frozen lake where groups of robots harvest time
crystals. Each region of the map is a small grid: `#` are borders and
`.` paths, `S` shelters, `@` robots. Regions are separated by blank
lines. Robots must be moved into *separate* shelters; a tile may not be
occupied by two robots at the same time, and robots never move onto the
crystals' neighbours.

**Part 1** — instructions may be sent to individual robots; each moves
one tile up, down, left or right. Find the fewest instructions per
region and multiply them across regions.

**Part 2** — broadcast mode: one instruction goes to *all* robots in a
group, and every robot moves if it is able to do so (otherwise it stays
put). Find the fewest instructions per region that put every robot in
its own shelter at the same time, and multiply the results across
regions. Robots may enter and wait in shelters, and still obey
instructions while sheltered.

## Answers

- Part 1: `37190016000`
- Part 2: `695520000`

Both accepted on <https://adventofcode.com/2026/day/10> (part 1
2026-12-10, part 2 2026-12-11).

## Files

- `2026/input/aoc2026_day10_es1.in` / `..._es2.in` — this puzzle's input
  (identical for both parts; 5 regions)
- `2026/input/aoc2026_day10eg_es1.in` / `..._es2.in` — worked example
  (3 regions)
- `2026/output/aoc2026_day10eg_es1.out` — part 1 example answer
  (`48384`)
- `2026/output/aoc2026_day10eg_es2.out` — part 2 example answer
  (`11424`)
- `2026/solutions/day10.a68` — `solve_10_1` / `solve_10_2`

Run from the repo root:

```sh
./a68 ga68 -O2 -I lib -I 2026 -o build/aoc 2026/main.a68
./a68 ./build/aoc --day 10 --problem 1 --example   # expects 48384
./a68 ./build/aoc --day 10 --problem 2 --example   # expects 11424
./a68 ./build/aoc --day 10 --problem 1             # prints 37190016000
./a68 ./build/aoc --day 10 --problem 2             # prints 695520000
```

## Approach

**Part 1** — per region: for each robot, BFS through passable tiles
into a per-shelter distance matrix (`.`/`S` passable, crystals not),
then a bitmask DP over robot→shelter assignments for the minimum
total instructions. The minima multiply across regions as `long int`
via `lib/aoc.a68`'s `show_long`/`parse_long`.

**Part 2** — regions are solved independently. A multi-source BFS from
the shelters once per region builds `dist to nearest shelter` for every
passable tile. The search is A\* over joint sorted robot positions
(`[1:17]int` wkey rows in a `heap` pool, not automatic rows — ga68
lowers local rows to `sub sp` dynamic C frames far past Docker's stack,
segfaulting in `ga68`). The heuristic is the maximum over robots of the
distance to the nearest shelter, which is admissible: a broadcast
delivers at most one step per robot. Expansions pop the heap best-first
(lazy deletion — a popped entry whose stored `g` matches the current
best is expanded; stale heap entries are filtered via `kgscore`), new or
relaxed children are hashed into the open pool (`p2_probe` sets
`p2_status` = 1/2/0 and only then re-pushes), and the minimum is the
first `g` whose positions equal the sorted set of shelters. The
product across regions is accumulated as `long int` via decimal strings.

Two collision rules were considered: a robot may not enter a tile
occupied at the start of the turn (implemented; robots may be pushed
or blocked but never share tiles), and recipients of a broadcast with
contested destinations all stay put (the alternative reading — owning
contested empty tiles instead of staying — produces the same example
answer, so the strict reading was kept).
