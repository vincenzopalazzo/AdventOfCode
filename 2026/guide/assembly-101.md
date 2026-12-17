# AArch64 assembly 101, as this repo uses it

This is a short guide to the subset of AArch64 (arm64) assembly and Linux
userspace needed to read the 2026 assembly solutions in
[`../asm/`](../asm/). The target is **AArch64 Linux, GNU `as` syntax,
static linking with GNU `ld`, raw syscalls, no libc**. The supporting
material is the heavily commented code itself, starting at
[`../asm/day0.s`](../asm/day0.s) and [`../asm/runtime.s`](../asm/runtime.s).

## Registers and data sizes

AArch64 has 31 general-purpose registers plus a stack pointer:

- `x0`–`x30` are 64-bit views; `w0`–`w30` are the low 32 bits.
- `sp` is the stack pointer, always 16-byte aligned at public
  interfaces.
- `xzr` (64-bit) and `wzr` (32-bit) are the zero register: reads yield
  zero, writes are discarded.
- By convention `x0`–`x7` pass arguments/results, `x8` holds a syscall
  number, `x9`–`x15` are caller-saved temporaries, `x16`–`x17` are
  intra-procedure scratch, `x19`–`x28` are callee-saved, `x29` is the
  frame pointer, and `x30` is the link register (`lr`).
- Loads and stores carry the width in the mnemonic: `ldrb w0, [x1]`
  loads one byte, `ldr w0, [x1]` four bytes, `ldr x0, [x1]` eight bytes.
  Address computation does not sign- or zero-extend implicitly; use
  `uxtw`/`sxtw` when widening a 32-bit index.

There is no flags register accessed by name. Instructions like `cmp`,
`tst`, `subs`, and `adds` set condition flags; `b.eq`, `b.ne`, `b.hs`,
`b.lo`, `b.gt`, `b.ge`, `csel`, and friends consume them. `b.hs`/`b.lo`
are unsigned comparisons; `b.gt`/`b.ge`/`b.lt`/`b.le` are signed.

## Functions and the frame

A function that calls other functions or uses callee-saved registers
builds a conventional frame:

```asm
solve_0_1:
    stp  x29, x30, [sp, #-48]!   /* allocate 48 bytes, store fp/lr      */
    stp  x19, x20, [sp, #16]     /* save callee-saved registers we use  */
    stp  x21, x22, [sp, #32]
    ...
    ldp  x21, x22, [sp, #32]     /* restore in reverse order            */
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #48     /* restore fp/lr, deallocate frame     */
    ret
```

The `!` writeback writes the adjusted `sp` back; the trailing `#48`
post-increments `sp` during the restore. Keep the stack 16-byte aligned
at every call boundary (`bl`). Leaf helpers that touch only caller-saved
registers may skip a frame entirely, as `.Ld4_min` does.

Calls use `bl target`; returns use `ret` (jumps to `x30`). Arguments and
return values follow the AAPCS64 convention: `x0`–`x7` for integer
pointers and values, `d0`–`d7` for floating point, result in `x0`/`d0`.
The assembly solvers keep that convention at every boundary, including
calls into the runtime helpers.

## Addressing data

Position-independent addressing uses `adrp` to load the 4 KiB-aligned
page of a symbol and `add ... :lo12:` for the low 12 bits:

```asm
adrp x10, d3_grid
add  x10, x10, :lo12:d3_grid
```

Global symbols need `.global name`; function symbols usually also carry
`.type name, %function`. Static tables go in `.section .rodata`, writable
buffers in `.section .bss` (zero-initialised, no file bytes). A 64-bit
constant that cannot be encoded as a move immediate is loaded with
`ldr x0, =value` or `movz`/`movk`.

Local labels use numeric labels (`1:`, `1b`, `1f`) or named labels
prefixed with `.L` so they do not enter the symbol table. Branch
ranges are effectively unlimited for our binary sizes, but assembler
short forms are not implied: `b .Lloop` and `b.eq .Ldone` are explicit.

## Arithmetic idioms used here

- Integer division is one instruction, and the remainder is a second:
  `udiv x11, x0, x10` then `msub x12, x11, x10, x0` computes
  `x0 - (x0/10)*10` without a `%` operator.
- Conditional selection avoids branches: `cmp a, b; csel dst, a, b, hi`
  chooses `a` when unsigned `a > b`, else `b`.
- Bit operations replace lookup or division: `rbit` reverses bits, `clz`
  counts leading zeroes, so `rbit` + `clz` yields a bit index (used by
  day 9's 6-bit candidate masks).
- Shifted register addressing such as `ldr w9, [x19, x24, lsl #2]`
  scales an index by 4 for 32-bit arrays; `lsl #3` scales for 64-bit
  arrays and `lsl #10` multiplies by 1024 for fixed 1024-byte grid rows.
- `ldr w0, [x1, x2, lsl #2]` requires a register base plus a scaled
  index; base-plus-immediate offsets use `[base, #imm]`.

## Linux syscalls without libc

At process entry `_start` is called by the kernel with `argc` at `[sp]`
and `argv[0]` at `[sp, #8]`. There is no crt0 to parse arguments,
initialise libc, or run constructors. `main.s` walks that initial stack,
and the runtime issues syscalls directly:

- syscall number in `x8`;
- arguments in `x0`–`x5`;
- return value in `x0` (negative errno values are possible);
- `svc #0` traps to the kernel.

Numbers used in this tree (Linux arm64): `openat=56`, `close=57`,
`read=63`, `write=64`, `exit=93`, `mmap=222`. Anonymous memory comes
from `mmap` with the `MAP_PRIVATE|MAP_ANONYMOUS` flags in the usual
`x0`–`x5` argument slots, which is what `rt_alloc` wraps. Allocating
through `mmap` means huge sparse tables (the day 10/11/12 pools) only
consume physical pages when they are touched.

## Building, inspecting, and testing

The same container that runs the Algol 68 compiler provides an aarch64
`as` and `ld`:

```sh
cd 2026
./asm/check.sh                 # build + run all 47 cases in one invocation
```

Or by hand, inside an arm64 Linux environment:

```sh
as -o build/asm/runtime.o asm/runtime.s
as -o build/asm/main.o asm/main.s
# ...day0.s .. day12.s...
ld -static -e _start -o build/asm/aoc build/asm/*.o
./build/asm/aoc --day 12 --problem 1 --example
```

Useful inspection commands:

```sh
file build/asm/aoc             # should report "ELF 64-bit LSB executable, ARM aarch64"
readelf -h build/asm/aoc       # no PT_INTERP: statically linked
aarch64-linux-gnu-objdump -d build/asm/aoc | less
```

Note that `/tmp` does not survive between separate `./a68` container
invocations; keep assembly, linking, and execution of one build in a
single invocation, which is exactly what `asm/check.sh --inner` does.

## Debugging habits that paid off here

- Keep a register map in the comment above each loop; when a routine
  reuses a callee-saved register for a second purpose, spill the old
  value to a documented stack slot first.
- Prefer `cbz`/`cbnz` for zero tests; they avoid setting up a `cmp`.
- Verify every load width against how the buffer was written. A
  four-byte queue read with `ldr x` reads a neighbouring entry too.
- Do not trust an assembler diagnostic to mean the surrounding code is
  wrong; `as` reports the first shape error it sees, and one missing
  `.global` or a `mov xN, wN` confusion can cascade.
- Test both the worked examples and the real input against the committed
  `.out`/`.result` files; example-only verification misses cap and size
  bugs (the day 5 four-digit cap was one).

If you want the language-level counterpart, see
[`101.md`](101.md) for GNU Algol 68 as `ga68` speaks it, and the
per-day README files in [`../day1/`](../day1/) … [`../day12/`](../day12/)
for the puzzle semantics.
