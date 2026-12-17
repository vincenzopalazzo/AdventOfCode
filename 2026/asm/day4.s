/* day4.s — damaged barcode.
   The shortest repeat period k such that every residue class modulo k
   has at most one legible ('?' is a wildcard) colour.

   Teaching focus: byte-wise scanning, early-exit residue checks, and
   using rt_alloc to build a newline-free copy for part 2. */

.text

/* int min_instructions(ptr x0, len x1).  Clobbers only caller-saved regs.
   Tries candidate periods k=1..len; every residue class modulo k may
   contain at most one distinct non-'?' character. */
.Ld4_min:
    mov  x2, #1                /* k */
.Ld4_k:
    cmp  x2, x1
    b.gt .Ld4_fallback
    mov  x3, #0                /* residue a */
.Ld4_a:
    cmp  x3, x2
    b.ge .Ld4_found
    mov  x4, #0                /* seen char */
    mov  x5, x3                /* p = a */
.Ld4_p:
    cmp  x5, x1
    b.ge .Ld4_a_next
    ldrb w6, [x0, x5]
    cmp  w6, #'?'
    b.eq .Ld4_p_next
    cbnz x4, .Ld4_seen
    mov  x4, x6
    b    .Ld4_p_next
.Ld4_seen:
    cmp  x4, x6
    b.ne .Ld4_bad
.Ld4_p_next:
    add  x5, x5, x2            /* next position in this residue class */
    b    .Ld4_p
.Ld4_a_next:
    add  x3, x3, #1
    b    .Ld4_a
.Ld4_bad:
    add  x2, x2, #1            /* conflict: try a longer period */
    b    .Ld4_k
.Ld4_found:
    mov  x0, x2
    ret
.Ld4_fallback:
    mov  x0, x1
    ret

/* solve_4_1: sum min_instructions over every line of the barcode file.
   x0=raw, x1=len; returns x0 -> rt_resbuf. */
.global solve_4_1
.type solve_4_1, %function
solve_4_1:
    stp  x29, x30, [sp, #-64]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    mov  x19, x0
    mov  x20, x1
    mov  x21, #0               /* total */
    mov  x22, #0               /* cursor */
.Ld4_p1_loop:
    cmp  x22, x20
    b.hs .Ld4_p1_done
    mov  x23, x22
.Ld4_p1_find:
    cmp  x22, x20
    b.hs .Ld4_p1_line
    ldrb w9, [x19, x22]
    cmp  w9, #0x0a
    b.eq .Ld4_p1_line
    add  x22, x22, #1
    b    .Ld4_p1_find
.Ld4_p1_line:
    sub  x24, x22, x23
    cbz  x24, .Ld4_p1_next
    add  x0, x19, x23
    mov  x1, x24
    bl   .Ld4_min
    add  x21, x21, x0
.Ld4_p1_next:
    add  x22, x22, #1
    b    .Ld4_p1_loop
.Ld4_p1_done:
    bl   rt_reset
    mov  x0, x21
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #64
    ret

/* solve_4_2: join the lines into a single barcode and compute its
   min_instructions length.  x0=raw, x1=len; returns x0 -> rt_resbuf. */
.global solve_4_2
.type solve_4_2, %function
solve_4_2:
    stp  x29, x30, [sp, #-64]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    mov  x19, x0
    mov  x20, x1
    /* Part 2 joins all lines into one barcode: allocate len+1 bytes. */
    add  x0, x20, #1
    bl   rt_alloc
    mov  x21, x0               /* concatenated barcode */
    mov  x22, #0               /* count */
    mov  x9, #0
.Ld4_p2_copy:
    cmp  x9, x20
    b.hs .Ld4_p2_copied
    ldrb w10, [x19, x9]
    cmp  w10, #0x0a
    b.eq .Ld4_p2_next          /* drop line separators */
    strb w10, [x21, x22]
    add  x22, x22, #1
.Ld4_p2_next:
    add  x9, x9, #1
    b    .Ld4_p2_copy
.Ld4_p2_copied:
    mov  x0, x21
    mov  x1, x22
    bl   .Ld4_min
    mov  x23, x0
    bl   rt_reset
    mov  x0, x23
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #64
    ret

.section .note.GNU-stack,"",%progbits
