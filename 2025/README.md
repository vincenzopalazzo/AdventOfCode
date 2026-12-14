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

Status: Days 1–12 complete (24★/24★, site-verified on https://adventofcode.com/events 2026-12-14; Day 3 answers 16993 / 168617068915447, Day 4 answers 1376 / 8587, Day 5 answers 758 / 343143696885053, Day 6 answers 5782351442566 / 10194584711842, Day 7 answers 1681 / 422102272495018, Day 8 answers 122636 / 9271575747, Day 9 answers 4776100539 / 1476550548, Day 10 answers 473 / 18681 — part 1 2026-12-13, part 2 2026-12-14, Day 11 answers 494 / 296006754704850 — parts 1–2 2026-12-14, Day 12 answer 433 — part 1 accepted 2026-12-14; part 2 is the non-computational event outro, no numeric answer). Advent of Code 2025 complete.
