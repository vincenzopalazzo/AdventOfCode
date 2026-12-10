# Advent of Code 2025

Solutions are written in **Carbon Language** (experimental, Google), one
`dayN/dayN.carbon` per day.

The Carbon toolchain is **pinned** (not committed) in `Makefile`:

- exact nightly version: `0.0.0-0.nightly.2026.12.07`
- URL + SHA-256 verified on download
- build/run happens in Docker (`gcc:14-bookworm` pinned by digest, `linux/amd64`),
  because the official prebuilt toolchain is x86-64 only

Requirements: `docker`, `curl`, `shasum`. No local Carbon install needed.

```bash
make toolchain          # download + verify + extract the pinned toolchain
make DAY=1 build        # build day 1 -> build/day1.bin
make DAY=1 run          # build + run against inputs/aoc2025_day1.in
make clean              # remove build outputs and the downloaded toolchain
```

Puzzle write-ups: https://adventofcode.com/2025

Status: Day 1 done (part 1 & 2, AoC accepted); Day 2 done (part 1 & 2, AoC accepted); Day 3 done (part 1 & 2, AoC acceptance unverified).
