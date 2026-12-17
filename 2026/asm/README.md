# Advent of Code 2026 — pure AArch64 assembly

A second, independent implementation of all twelve 2026 days in **AArch64
assembly** using GNU `as` syntax and raw Linux syscalls only. There is no
libc, no dynamic loader, and no runtime library: the harness and every
solver are linked into one static ELF with `ld -static`.

The Algol 68 solutions in `../solutions/` remain the reference
implementation. This tree exists so the puzzles can be read at the level
of registers, stack frames, and syscalls. The concept guide is
[`../guide/assembly-101.md`](../guide/assembly-101.md).

## Layout

| File | Role |
| --- | --- |
| `runtime.s` | Freestanding runtime: `rt_reset`, `rt_emit_i64`, `rt_emit_mem`, `rt_parse_i64`, `rt_alloc` (`mmap`), file I/O, `rt_err_cstr` |
| `main.s` | `_start`, `--day/--problem/--example/--input/--output` argument parsing, dispatch table, `.out` comparison |
| `day0.s` … `day12.s` | One solver pair per day (`solve_N_1`, `solve_N_2`; day 12 publishes only part 1) |
| `check.sh` | Assembles, links, and verifies all 47 published example and real cases |

`day0` is the harness smoke fixture (sum one integer per line), matching
`../solutions/day0.a68`.

## Build and run

On an aarch64 Linux host with GNU `as` and `ld`:

```sh
as -o build/asm/runtime.o asm/runtime.s
# ...same for main.s and day0.s .. day12.s...
ld -static -e _start -o build/asm/aoc build/asm/*.o
./build/asm/aoc --day 1 --problem 1
```

From this repository on macOS, `check.sh` re-executes itself inside the
same arm64 Debian container used by `../a68` (override the image with
`A68_IMAGE`):

```sh
cd 2026
./asm/check.sh
```

`check.sh` assembles every `.s`, links `build/asm/aoc`, then runs every
example and real input and compares stdout and stderr against the expected
answers. A successful run ends with `asm check passed` and covers 47
cases.

## Solver contract

Every exported entry point follows one convention:

- `x0` — pointer to the raw input buffer (already read by `main.s`)
- `x1` — raw input length in bytes
- returns `x0` — pointer to the NUL-terminated answer in the shared
  `rt_resbuf` buffer

Solvers call `rt_reset`, append pieces with `rt_emit_i64` / `rt_emit_mem`
/ `rt_emit_char`, and return the buffer start. Callee-saved registers
`x19`–`x28`, the frame record (`x29`, `x30`), and `sp` are preserved.
On malformed input a solver writes a message to stderr with
`rt_err_cstr` and exits through the `exit` syscall (93).

## Runtime and ABI notes

- Linux syscall convention: number in `x8`, arguments in `x0`–`x5`,
  result in `x0`. The runtime uses `openat` (56), `close` (57), `read`
  (63), `write` (64), `exit` (93), and `mmap` (222).
- `_start` reads `argc`/`argv` directly from the initial stack (`[sp]`,
  `[sp, #8]`); no crt0 runs.
- Large read-only tables live in `.rodata`; mutable tables and fixed-size
  scratch buffers live in `.bss`. Heavy arrays (day 10/11/12 pools) are
  anonymous `mmap` allocations via `rt_alloc`, so untouched pages cost no
  resident memory.
- Position-independent address formation uses `adrp` + `add :lo12:` for
  local symbols and `ldr xN, =constant` for 64-bit immediates.
- Every file ends with `.section .note.GNU-stack,"",%progbits` so the
  linker does not mark the stack executable.
- Language-visible integer arithmetic is 64-bit; day 7 additionally uses
  scalar double-precision FP (`d0`–`d9`) for its linear solve.

## Per-day map

| Day | Algorithm | Assembly focus |
| --- | --- | --- |
| 0 | Sum integers per line | Byte-buffer scan, `rt_parse_i64` |
| 1 | Frequency table over zero-based IDs; top 3 / bottom 3 product | `rt_alloc`, `csel` running extrema |
| 2 | Cycle walk; greedy longest-jump permutation | `udiv`/`msub` remainder, stack counters |
| 3 | Axis-aligned and rotated tree-corner squares | `lsl #10` fixed-stride grid, integer 90° rotation |
| 4 | Shortest wildcard repeat period, per line and concatenated | Early-exit residue checks, heap concatenation |
| 5 | Button state machine; depth-3 search and 0–9999 BFS | Shared transition helper, visited bytes, queue |
| 6 | Grid embedding from wiring graph; dihedral anchor placement | Streaming parser, fixed-point grid, FP-assisted checks |
| 7 | Forward coordinate closure; sparse linear system with pivoting | Tokeniser, NUL name tables, FP registers, row-major matrix |
| 8 | Materialised extension; closed-form backward block lookup | Tokeniser, signed 64-bit parsing, index reduction |
| 9 | 6-bit candidate bitmasks with local and chain deduction | `rbit`/`clz` bit-indexing, bounds-checked neighbours |
| 10 | Region subset DP; joint-position A* with heap PQ | Lazy `mmap` pools, chained hash table, packed `y*512+x` |
| 11 | Forward machine; backward interval-preimage propagation | Interval pools, quicksort on parallel arrays, merge |
| 12 | Min-plus DP over recursive rooms; BFS and `(cell, port)` Dijkstra | Flat 2048-byte room buffers, memoisation, portal costs |

Day 12 part 2 is a non-computational outro in the puzzle, so only
`solve_12_1` exists; the example and real answers are both verified.

## Verification

`./asm/check.sh` was last run green on 2026-12-17 (`asm check passed`,
47/47 cases: day 0 harness, 12 examples + day 7 part 2 example, and both
real parts for days 1–11 plus day 12 part 1). The resulting
`build/asm/aoc` is a static aarch64 ELF with no interpreter segment.
GitHub Actions is currently billing-locked, so validation is local /
container-only; the workflow file is unchanged.
