/* day2.s — Fulminating Farmland.
   Input letters map to six waypoints "roygbv" on a cycle.  Part 1 walks
   them in order; part 2 rearranges them greedily, always taking the
   still-available colour with the longest forward jump (1..6).

   Teaching focus: integer modulo via `udiv` + `msub` (AArch64 has no
   divide-with-remainder instruction), stack-allocated counter arrays,
   and `csel`/conditional branches instead of a lookup table. */

.text

/* Map a lowercase byte w0 to colour index 0..5, or -1 if not in cycle. */
.Ld2_colour:
    cmp  w0, #'r'
    b.eq .Ld2_c0
    cmp  w0, #'o'
    b.eq .Ld2_c1
    cmp  w0, #'y'
    b.eq .Ld2_c2
    cmp  w0, #'g'
    b.eq .Ld2_c3
    cmp  w0, #'b'
    b.eq .Ld2_c4
    cmp  w0, #'v'
    b.eq .Ld2_c5
    mov  x0, #-1
    ret
.Ld2_c0: mov x0, #0
    ret
.Ld2_c1: mov x0, #1
    ret
.Ld2_c2: mov x0, #2
    ret
.Ld2_c3: mov x0, #3
    ret
.Ld2_c4: mov x0, #4
    ret
.Ld2_c5: mov x0, #5
    ret

/* solve_2_1: sum the positions of letters whose colour jumps forward by
   exactly one waypoint in the "roygbv" cycle.  x0=raw, x1=len; returns x0
   pointing at the finished rt_resbuf string. */
.global solve_2_1
.type solve_2_1, %function
solve_2_1:
    stp  x29, x30, [sp, #-48]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    mov  x19, x0               /* raw */
    mov  x20, x1               /* len */
    mov  x21, #0               /* total */
    mov  x22, #0               /* position p */
    mov  x9, #0                /* cursor */
.Ld2_p1_loop:
    cmp  x9, x20
    b.hs .Ld2_p1_done
    ldrb w0, [x19, x9]
    bl   .Ld2_colour
    cmp  x0, #0
    b.lt .Ld2_p1_next
    mov  x10, x0               /* ci */
    mov  x11, x22
    mov  x12, #6
    udiv x11, x11, x12         /* p / 6 */
    msub x11, x11, x12, x22    /* rem = p - (p/6)*6 = p mod 6 */
    sub  x13, x10, x11
    add  x13, x13, #6
    udiv x14, x13, x12
    msub x13, x14, x12, x13    /* d in 0..5 */
    cbnz x13, .Ld2_p1_d       /* modulo yields 0 for a six-step jump */
    mov  x13, #6
.Ld2_p1_d:
    add  x21, x21, x13
    add  x22, x22, x13
.Ld2_p1_next:
    add  x9, x9, #1
    b    .Ld2_p1_loop
.Ld2_p1_done:
    bl   rt_reset
    mov  x0, x21
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #48
    ret

/* solve_2_2: greedily rearrange the six waypoints, each step taking the
   still-unvisited colour with the longest forward jump, and sum the jump
   lengths.  x0=raw, x1=len; returns x0 -> rt_resbuf. */
.global solve_2_2
.type solve_2_2, %function
solve_2_2:
    stp  x29, x30, [sp, #-80]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    mov  x19, x0
    mov  x20, x1
    /* Six 64-bit counters in a temporary stack array.  The frame is
       already 16-byte aligned; 64 bytes keeps it that way. */
    sub  sp, sp, #64
    mov  x9, #0
.Ld2_z:
    cmp  x9, #6
    b.hs .Ld2_zdone
    str  xzr, [sp, x9, lsl #3]
    add  x9, x9, #1
    b    .Ld2_z
.Ld2_zdone:
    mov  x9, #0
.Ld2_p2_scan:
    cmp  x9, x20
    b.hs .Ld2_p2_scan_done
    ldrb w0, [x19, x9]
    bl   .Ld2_colour
    cmp  x0, #0
    b.lt .Ld2_p2_scan_next
    ldr  x10, [sp, x0, lsl #3]
    add  x10, x10, #1
    str  x10, [sp, x0, lsl #3]
.Ld2_p2_scan_next:
    add  x9, x9, #1
    b    .Ld2_p2_scan
.Ld2_p2_scan_done:
    mov  x21, #0               /* remaining */
    mov  x9, #0
.Ld2_sumrem:
    cmp  x9, #6
    b.hs .Ld2_sumrem_done
    ldr  x10, [sp, x9, lsl #3]
    add  x21, x21, x10
    add  x9, x9, #1
    b    .Ld2_sumrem
.Ld2_sumrem_done:
    mov  x22, #0               /* p (position on the cycle) */
    mov  x23, #0               /* total distance */
.Ld2_greedy:
    cbz  x21, .Ld2_greedy_done
    mov  x10, x22
    mov  x11, #6
    udiv x12, x10, x11
    msub x10, x12, x11, x10    /* rem6 */
    mov  x24, #0               /* best_i (0-based) */
    mov  x25, #-1              /* best_d */
    mov  x9, #0                /* scan colour indices 0..5 for best jump */
.Ld2_try:
    cmp  x9, #6
    b.hs .Ld2_try_done
    ldr  x13, [sp, x9, lsl #3]
    cbz  x13, .Ld2_try_next
    sub  x14, x9, x10
    add  x14, x14, #6
    udiv x15, x14, x11
    msub x14, x15, x11, x14
    cbnz x14, .Ld2_chk
    mov  x14, #6
.Ld2_chk:
    cmp  x14, x25
    b.le .Ld2_try_next
    mov  x25, x14
    mov  x24, x9
.Ld2_try_next:
    add  x9, x9, #1
    b    .Ld2_try
.Ld2_try_done:
    ldr  x13, [sp, x24, lsl #3] /* consume the winning colour */
    sub  x13, x13, #1
    str  x13, [sp, x24, lsl #3]
    add  x23, x23, x25
    add  x22, x22, x25
    sub  x21, x21, #1
    b    .Ld2_greedy
.Ld2_greedy_done:
    add  sp, sp, #64
    bl   rt_reset
    mov  x0, x23
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #80
    ret

.section .note.GNU-stack,"",%progbits
