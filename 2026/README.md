# Advent of Code 2026

Solutions are written in GNU Algol 68 — [`ga68`](https://gcc.gnu.org/onlinedocs/ga68/),
the Algol 68 front end in GCC 16, packaged as `ga68` / `ga68-16` in Debian
unstable. The parser was adapted from Marcel van der Veer's Algol 68 Genie
and lowered to GCC's GENERIC by Jose E. Marchesi.

This Mac cannot build `ga68` — Homebrew's gcc formula only enables
`c,c++,objc,obj-c++,fortran` — and the runtime is a Linux ELF (`libga68` +
Boehm GC), so building and running happen in the arm64 container in this
directory. Docker on this machine is already `linux/arm64`, so there is no
emulation. On a Linux box with `ga68` from Debian sid on `PATH`, nothing
else is needed.

This is not Algol 68 Genie (`a68g`, `brew install algol68g`). Genie is an
interpreter. `ga68` is a compiler.

## Provenance

Imported on 2026-12-15, verbatim except for one flattened directory level
(the upstream sources sat under `2026/`) and the path rewrites that flatten
required, from the experiment repository
[`git.hedwig.sh/vincenzopalazzo/aoc-algol68`](https://git.hedwig.sh/vincenzopalazzo/aoc-algol68)
(source revision `f893e03`). That repository is archived after this import
merged; it was an experimental playground, not a second home for this
material. Nothing was omitted from the import except the build artifacts
(`build/`, `a68`'s container mount output, compiled ELFs) and the local
harness binary (`aoc`), all of which are git-ignored.

See also [guide/101.md](guide/101.md) for the language as this compiler
speaks it, and [guide/tour.a68](guide/tour.a68) — the same directory of
worked examples, compiled.

## First run

```sh
./check.sh            # hello, examples, harness, and every day 1–12 + part 2 where published
./a68 ga68 --version  # one command inside the image (built on first use)
```

`./check.sh` compiles and runs every program. `./a68` builds the image on
first use, then runs whatever you pass inside the container with this
directory mounted at `/work`. Compiled binaries are Linux ELF files. Run
them with `./a68 ./hello`, not directly.

Layout:

- [solutions/](solutions) — one file per day (`dayN.a68`), parts 2 and
  shared front matter as `dayN_part2.a68` / `dayN_common.a68`. `day0.a68` is
  the harness fixture.
- [main.a68](main.a68) — the runner harness: dispatches `--day N --problem P
  [--example]`, reads `input/aoc2026_dayN[eg]_esP.in`, writes
  `output/aoc2026_dayN[eg]_esP.result`, and verifies the expected output
  against `.out` files when one exists.
- [input/](input), [output/](output) — committed puzzle inputs and results.
- [lib/aoc.a68](lib/aoc.a68) — the common prelude (`parse_int`, `show_int`,
  `puts_int_line`, …).
- [day1](day1) … [day12](day12) — per-day write-ups, one page per day.
- [patches/](patches) and [p2issue_lib.a68.007t.gimple](p2issue_lib.a68.007t.gimple) —
  a suspected ga68 location-generator stack-allocation bug, reduced in
  [scratch.a68](scratch.a68); the GCC patch is a proposal, not a fix that
  was compiled here.
- [asm/](asm) — an independent AArch64 assembly implementation of every
  day (GNU `as`, static `ld`, raw Linux syscalls, no libc). See
  [asm/README.md](asm/README.md) and the concept guide
  [guide/assembly-101.md](guide/assembly-101.md). `asm/check.sh` builds
  and verifies all 47 example/real cases in the arm64 container.

## Status

Days 1–12 complete (24★/24★, every day calendar page showed `**` on
2026-12-15; verified again against
[adventofcode.com/events](https://adventofcode.com/events), total
548★/548★ including this year, on 2026-12-14). `./check.sh` passes —
hello, the worked examples, the day-0 harness, and every published day and
part, each matching the `.out` file in its directory. Per-day solutions are
in `solutions/`, with write-ups in `dayN/`. Advent of Code 2026 is complete.

The AArch64 assembly port in `asm/` was added on 2026-12-17. Its
`./asm/check.sh` was run green that day (47/47 cases: day 0, every
published example, and every real part, including day 12
`1081927349289874`), producing a static aarch64 ELF. GitHub Actions is
currently billing-locked, so CI could not be exercised for this change;
the container run is the live verification.
