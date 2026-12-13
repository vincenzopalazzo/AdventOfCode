# Advent of Code 2024

Solutions are written in Go, under a single `main` binary, one file per day in `core/`.

Puzzle write-ups: https://adventofcode.com/2024

## Days

- Day 1: historically significant (part 1 & 2, AoC accepted)
- Day 2: Red-Nosed Reports (part 1 & 2, AoC accepted, 2026-12-07, answers 314 / 373)
- Day 3: Mull It Over (part 1 & 2, AoC accepted, 2026-12-07, answers 185797128 / 89798695)
- Day 4: Ceres Search (part 1 & 2, AoC accepted, 2026-12-07, answers 2507 / 1969)
- Day 5: Print Queue (part 1 & 2, AoC accepted, 2026-12-07, answers 5588 / 5331)
- Day 6: Guard Gallivant (part 1 & 2, AoC accepted, 2026-12-07, answers 4722 / 1602)
- Day 7: Bridge Repair (part 1 & 2, AoC accepted, 2026-12-07, answers 975671981569 / 223472064194845)
- Day 8: Resonant Collinearity (part 1 & 2, AoC accepted, 2026-12-07, answers 398 / 1333)
- Day 9: Disk Fragmenter (part 1 & 2, AoC accepted, 2026-12-07, answers 6288707484810 / 6311837662089)
- Day 10: Hoof It (part 1 & 2, AoC accepted, 2026-12-07, answers 459 / 1034)
- Day 11: Plutonian Pebbles (part 1 & 2, AoC accepted, 2026-12-07, answers 183248 / 218811774248729)
- Day 12: Garden Groups (part 1 & 2, AoC accepted, 2026-12-07, answers 1486324 / 898684)
- Day 13: Claw Contraption (part 1 & 2, AoC accepted, 2026-12-07, answers 36870 / 78101482023732)
- Day 14: Restroom Redoubt (part 1 & 2, AoC accepted, 2026-12-07, answers 218965032 / 7037)
- Day 15: Warehouse Woes (part 1 & 2, AoC accepted, 2026-12-07, answers 1490942 / 1519202)
- Day 16: Reindeer Maze (part 1 & 2, AoC accepted, 2026-12-07, answers 75416 / 476)
- Day 17: Chronospatial Computer (part 1 & 2, AoC accepted, 2026-12-07, answers 6,7,5,2,1,3,5,1,7 / 216549846240877)
- Day 18: RAM Run (part 1 & 2, AoC accepted, 2026-12-07, answers 360 / 58,62)
- Day 19: Linen Layout (part 1 & 2, AoC accepted, 2026-12-07, answers 317 / 883443544805484)
- Day 20: Race Condition (part 1 & 2, AoC accepted, 2026-12-09, answers 1402 / 1020244)
- Day 21: Keypad Conundrum (part 1 & 2, AoC accepted, 2026-12-09, answers 176650 / 217698355426872)
- Day 22: Monkey Market (part 1 & 2, AoC accepted 2026-12-13, answers 17577894908 / 1931)
- Day 23: LAN Party (part 1 & 2, AoC accepted 2026-12-13, answers 1062 / bz,cs,fx,ms,oz,po,sy,uh,uv,vw,xu,zj,zm)
- Day 24: Crossed Wires (part 1 & 2, AoC accepted 2026-12-13, answers 49430469426918 / fbq,pbv,qff,qnw,qqp,z16,z23,z36)
- Day 25: Code Chronicle (part 1 & 2, AoC accepted 2026-12-13, answer 3291)

Status: Days 1–25 complete (50★/50★, site-verified 2026-12-13).

## Running

```bash
go build -o aoc2024 .
./aoc2024 run 2 1           # Day 2 problem 1 (reads input/aoc2024_day2_es1.in)
./aoc2024 run 2 2 --example # Day 2 problem 2 against the example input
```

The `--example` flag loads `input/aoc2024_day<N>eg_es<P>.in` instead of the real input.
Answers are written to `./output/`.

## Layout

- `main.go` — dispatch table `Solutions`, keyed by `day*10 + problem`
- `core/dayN.go` — `SolveDayNProblemOne` / `SolveDayNProblemTwo`
- `cmd/cmd.go` — [kong](https://github.com/alecthomas/kong) CLI
- `utils/io.go` — file helpers
- `input/` — puzzle inputs and example inputs
- `output/` — answers produced by runs
