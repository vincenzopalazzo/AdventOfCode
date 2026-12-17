/* day1.s — Dusty Shed.
   Two linear passes over the input: size a frequency table by the largest
   ID, count IDs, then keep the three largest (part 1) or the three
   smallest non-zero (part 2) frequencies.

   Teaching focus: raw byte-buffer line scanning with rt_parse_i64,
   variable-sized heap arrays from rt_alloc, and a branchless `csel`
   selection of a running maximum.  IDs are zero-based table indices; the
   product uses the IDs directly, not index+1. */

.text

/* .Ld1_scan_max(raw ptr x0, len x1) -> x0 = maximum parsed id */
.Ld1_scan_max:
    stp  x29, x30, [sp, #-64]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    mov  x19, x0               /* raw ptr */
    mov  x20, x1               /* len */
    mov  x22, #0               /* cursor */
    mov  x21, #0               /* max */
.Ld1_sm_loop:
    cmp  x22, x20
    b.hs .Ld1_sm_done
    mov  x23, x22              /* line start */
.Ld1_sm_find:
    cmp  x22, x20
    b.hs .Ld1_sm_line
    ldrb w9, [x19, x22]
    cmp  w9, #0x0a
    b.eq .Ld1_sm_line
    add  x22, x22, #1
    b    .Ld1_sm_find
.Ld1_sm_line:
    sub  x1, x22, x23
    cbz  x1, .Ld1_sm_next
    add  x0, x19, x23
    bl   rt_parse_i64
    cmp  x0, x21
    csel x21, x0, x21, gt     /* max = (id > max) ? id : max */
.Ld1_sm_next:
    add  x22, x22, #1
    b    .Ld1_sm_loop
.Ld1_sm_done:
    mov  x0, x21
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #64
    ret

/* .Ld1_count_lines(raw ptr x0, len x1, counts x2)
   Increment counts[id] once per parsed line; lines are scanned in place. */
.Ld1_count_lines:
    stp  x29, x30, [sp, #-64]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    mov  x19, x0
    mov  x20, x1
    mov  x21, x2
    mov  x22, #0
.Ld1_cl_loop:
    cmp  x22, x20
    b.hs .Ld1_cl_done
    mov  x23, x22
.Ld1_cl_find:
    cmp  x22, x20
    b.hs .Ld1_cl_line
    ldrb w9, [x19, x22]
    cmp  w9, #0x0a
    b.eq .Ld1_cl_line
    add  x22, x22, #1
    b    .Ld1_cl_find
.Ld1_cl_line:
    sub  x1, x22, x23
    cbz  x1, .Ld1_cl_next
    add  x0, x19, x23
    bl   rt_parse_i64
    ldr  x24, [x21, x0, lsl #3]
    add  x24, x24, #1
    str  x24, [x21, x0, lsl #3]
.Ld1_cl_next:
    add  x22, x22, #1
    b    .Ld1_cl_loop
.Ld1_cl_done:
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #64
    ret

/* solve_1_1: find the three most frequent IDs and return their product.
   Contract: x0 = raw input pointer, x1 = byte length; returns x0 pointing
   at the NUL-terminated decimal result in rt_resbuf. */
.global solve_1_1
.type solve_1_1, %function
solve_1_1:
    stp  x29, x30, [sp, #-96]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    mov  x19, x0
    mov  x20, x1
    bl   .Ld1_scan_max
    mov  x21, x0               /* hi */
    add  x0, x21, #1
    lsl  x0, x0, #3
    bl   rt_alloc
    mov  x22, x0               /* counts */
    mov  x0, x19
    mov  x1, x20
    mov  x2, x22
    bl   .Ld1_count_lines
    mov  x23, #0               /* top1..3 IDs */
    mov  x24, #0
    mov  x25, #0
    mov  x26, #0               /* cnt1..3 frequencies */
    mov  x27, #0
    mov  x28, #0
    mov  x9, #0
    mov  x10, x21
    add  x10, x10, #1
.Ld1_p1_loop:
    cmp  x9, x10
    b.ge .Ld1_p1_done
    ldr  x11, [x22, x9, lsl #3]
    mov  x12, x9               /* candidate ID is its zero-based index */
    cmp  x11, x26
    b.le .Ld1_p1_try2
    /* Shift previous winners down, then insert the new (id, count). */
    mov  x28, x27
    mov  x25, x24
    mov  x27, x26
    mov  x24, x23
    mov  x26, x11
    mov  x23, x12
    b    .Ld1_p1_next
.Ld1_p1_try2:
    cmp  x11, x27
    b.le .Ld1_p1_try3
    mov  x28, x27
    mov  x25, x24
    mov  x27, x11
    mov  x24, x12
    b    .Ld1_p1_next
.Ld1_p1_try3:
    cmp  x11, x28
    b.le .Ld1_p1_next
    mov  x28, x11
    mov  x25, x12
.Ld1_p1_next:
    add  x9, x9, #1
    b    .Ld1_p1_loop
.Ld1_p1_done:
    bl   rt_reset
    mov  x9, x23
    mul  x9, x9, x24
    mul  x9, x9, x25
    mov  x0, x9
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldp  x27, x28, [sp, #80]
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #96
    ret

/* solve_1_2: find the three least frequent non-zero IDs and return their
   product.  Same calling contract as solve_1_1. */
.global solve_1_2
.type solve_1_2, %function
solve_1_2:
    stp  x29, x30, [sp, #-96]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    mov  x19, x0
    mov  x20, x1
    bl   .Ld1_scan_max
    mov  x21, x0
    add  x0, x21, #1
    lsl  x0, x0, #3
    bl   rt_alloc
    mov  x22, x0
    mov  x0, x19
    mov  x1, x20
    mov  x2, x22
    bl   .Ld1_count_lines
    mov  x23, #0
    mov  x24, #0
    mov  x25, #0
    mov  x26, x20              /* sentinel > any count */
    add  x26, x26, #1
    mov  x27, x26
    mov  x28, x26
    mov  x9, #0
    mov  x10, x21
    add  x10, x10, #1
.Ld1_p2_loop:
    cmp  x9, x10
    b.ge .Ld1_p2_done
    ldr  x11, [x22, x9, lsl #3]
    cbz  x11, .Ld1_p2_next     /* part 2 ignores IDs that never occur */
    mov  x12, x9
    cmp  x11, x26
    b.ge .Ld1_p2_try2
    mov  x28, x27
    mov  x25, x24
    mov  x27, x26
    mov  x24, x23
    mov  x26, x11
    mov  x23, x12
    b    .Ld1_p2_next
.Ld1_p2_try2:
    cmp  x11, x27
    b.ge .Ld1_p2_try3
    mov  x28, x27
    mov  x25, x24
    mov  x27, x11
    mov  x24, x12
    b    .Ld1_p2_next
.Ld1_p2_try3:
    cmp  x11, x28
    b.ge .Ld1_p2_next
    mov  x28, x11
    mov  x25, x12
.Ld1_p2_next:
    add  x9, x9, #1
    b    .Ld1_p2_loop
.Ld1_p2_done:
    bl   rt_reset
    mov  x9, x23
    mul  x9, x9, x24
    mul  x9, x9, x25
    mov  x0, x9
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldp  x27, x28, [sp, #80]
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #96
    ret

.section .note.GNU-stack,"",%progbits
