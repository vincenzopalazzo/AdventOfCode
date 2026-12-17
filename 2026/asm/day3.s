/* day3.s — tree-corner squares on a grid.
   Part 1 checks axis-aligned squares; part 2 indexes the '#' cells and
   checks rotated squares by generating the other two corners from an
   oriented edge, dividing by four because each square is seen four times.

   Teaching focus: fixed-stride 1024-byte grid rows with `lsl #10` index
   computation, compact tree-coordinate arrays, and rotating an edge by
   90 degrees with integer arithmetic only (no trigonometry). */

.section .bss
.align 3
d3_grid: .skip 1048576          /* 1024 x 1024 rows */
d3_tr:   .skip 8388608          /* tree row coordinates (1-based) */
d3_tc:   .skip 8388608          /* tree column coordinates */

.text

/* Parse the input into the fixed-stride grid.
   x0=raw, x1=len -> x0=rows, x1=cols (grid in d3_grid). */
.Ld3_load:
    stp  x29, x30, [sp, #-48]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    mov  x19, x0
    mov  x20, x1
    mov  x21, #0               /* rows */
    mov  x22, #0               /* cols */
    mov  x9, #0                /* cursor */
    adrp x10, d3_grid
    add  x10, x10, :lo12:d3_grid
.Ld3_ld_loop:
    cmp  x9, x20
    b.hs .Ld3_ld_done
    mov  x11, x9               /* line start */
.Ld3_ld_find:
    cmp  x9, x20
    b.hs .Ld3_ld_line
    ldrb w12, [x19, x9]
    cmp  w12, #0x0a
    b.eq .Ld3_ld_line
    add  x9, x9, #1
    b    .Ld3_ld_find
.Ld3_ld_line:
    sub  x12, x9, x11          /* line length */
    cbz  x12, .Ld3_ld_next
    cmp  x12, x22
    csel x22, x12, x22, hi
    add  x21, x21, #1
    /* copy line into grid[(rows-1)*1024] */
    sub  x13, x21, #1
    lsl  x13, x13, #10
    add  x13, x10, x13
    mov  x14, #0
.Ld3_ld_copy:
    cmp  x14, x12
    b.hs .Ld3_ld_next
    ldrb w15, [x19, x11]
    strb w15, [x13, x14]
    add  x11, x11, #1
    add  x14, x14, #1
    b    .Ld3_ld_copy
.Ld3_ld_next:
    add  x9, x9, #1
    b    .Ld3_ld_loop
.Ld3_ld_done:
    mov  x0, x21
    mov  x1, x22
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #48
    ret

/* solve_3_1: count axis-aligned squares whose four corners are all '#'.
   x0=raw, x1=len; returns x0 -> rt_resbuf (decimal count). */
.global solve_3_1
.type solve_3_1, %function
solve_3_1:
    stp  x29, x30, [sp, #-80]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    bl   .Ld3_load
    mov  x19, x0               /* rows */
    mov  x20, x1               /* cols */
    adrp x21, d3_grid
    add  x21, x21, :lo12:d3_grid
    mov  x22, #0               /* count */
    /* maxside = min(rows, cols) - 1; `csel` avoids a branch. */
    cmp  x19, x20
    csel x23, x19, x20, lt
    sub  x23, x23, #1
    mov  x9, #1                /* side */
.Ld3_p1_side:
    cmp  x9, x23
    b.gt .Ld3_p1_done
    mov  x10, #0               /* x row index */
    sub  x11, x19, x9          /* rows - side */
.Ld3_p1_x:
    cmp  x10, x11
    b.ge .Ld3_p1_side_next
    add  x12, x10, x9          /* x2 */
    lsl  x13, x10, #10
    add  x13, x13, x21         /* top row ptr */
    lsl  x14, x12, #10
    add  x14, x14, x21         /* bottom row ptr */
    mov  x15, #0               /* y */
    sub  x16, x20, x9          /* cols - side */
.Ld3_p1_y:
    cmp  x15, x16
    b.ge .Ld3_p1_x_next
    ldrb w17, [x13, x15]
    cmp  w17, #'#'
    b.ne .Ld3_p1_y_next
    add  x17, x15, x9          /* y+side */
    ldrb w18, [x13, x17]
    cmp  w18, #'#'
    b.ne .Ld3_p1_y_next
    ldrb w18, [x14, x15]
    cmp  w18, #'#'
    b.ne .Ld3_p1_y_next
    ldrb w18, [x14, x17]
    cmp  w18, #'#'
    b.ne .Ld3_p1_y_next
    add  x22, x22, #1
.Ld3_p1_y_next:
    add  x15, x15, #1
    b    .Ld3_p1_y
.Ld3_p1_x_next:
    add  x10, x10, #1
    b    .Ld3_p1_x
.Ld3_p1_side_next:
    add  x9, x9, #1
    b    .Ld3_p1_side
.Ld3_p1_done:
    bl   rt_reset
    mov  x0, x22
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #80
    ret

/* solve_3_2: count all tree-corner squares, allowing 45-degree rotated
   ones.  Oriented edges generate the other two corners; each square is
   discovered four times, so the raw count is divided by four.
   x0=raw, x1=len; returns x0 -> rt_resbuf. */
.global solve_3_2
.type solve_3_2, %function
solve_3_2:
    stp  x29, x30, [sp, #-96]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    bl   .Ld3_load
    mov  x19, x0               /* rows */
    mov  x20, x1               /* cols */
    adrp x21, d3_grid
    add  x21, x21, :lo12:d3_grid
    adrp x22, d3_tr
    add  x22, x22, :lo12:d3_tr
    adrp x23, d3_tc
    add  x23, x23, :lo12:d3_tc
    mov  x24, #0               /* trees */
    mov  x9, #0
.Ld3_idx_r:
    cmp  x9, x19
    b.ge .Ld3_idx_done
    mov  x10, #0
.Ld3_idx_c:
    cmp  x10, x20
    b.ge .Ld3_idx_r_next
    lsl  x11, x9, #10
    add  x11, x11, x10
    ldrb w12, [x21, x11]
    cmp  w12, #'#'
    b.ne .Ld3_idx_c_next
    add  x24, x24, #1
    add  x13, x9, #1
    add  x14, x10, #1
    sub  x15, x24, #1
    str  x13, [x22, x15, lsl #3]
    str  x14, [x23, x15, lsl #3]
.Ld3_idx_c_next:
    add  x10, x10, #1
    b    .Ld3_idx_c
.Ld3_idx_r_next:
    add  x9, x9, #1
    b    .Ld3_idx_r
.Ld3_idx_done:
    mov  x25, #0               /* count */
    mov  x9, #0                /* ta */
.Ld3_ta:
    cmp  x9, x24
    b.ge .Ld3_p2_done
    ldr  x10, [x22, x9, lsl #3]    /* ar */
    ldr  x11, [x23, x9, lsl #3]    /* ac */
    mov  x12, #0               /* tb: try every other tree as second corner */
.Ld3_tb:
    cmp  x12, x24
    b.ge .Ld3_ta_next
    cmp  x9, x12
    b.eq .Ld3_tb_next
    ldr  x13, [x22, x12, lsl #3]   /* br */
    ldr  x14, [x23, x12, lsl #3]   /* bc */
    sub  x15, x13, x10         /* edge vector (vr, vc) */
    sub  x16, x14, x11
    /* Rotate the edge by 90 degrees: w = (-vc, vr).  Adding w to each
       endpoint produces the other two square corners. */
    neg  x17, x16              /* wr = -vc */
    mov  x18, x15              /* wc = vr */
    add  x27, x10, x17         /* p1r */
    add  x28, x11, x18         /* p1c */
    add  x26, x13, x17         /* p2r */
    add  x14, x14, x18         /* p2c */
    cmp  x27, #1
    b.lt .Ld3_tb_next
    cmp  x27, x19
    b.gt .Ld3_tb_next
    cmp  x28, #1
    b.lt .Ld3_tb_next
    cmp  x28, x20
    b.gt .Ld3_tb_next
    cmp  x26, #1
    b.lt .Ld3_tb_next
    cmp  x26, x19
    b.gt .Ld3_tb_next
    cmp  x14, #1
    b.lt .Ld3_tb_next
    cmp  x14, x20
    b.gt .Ld3_tb_next
    sub  x15, x27, #1
    lsl  x15, x15, #10
    sub  x16, x28, #1
    add  x15, x15, x16
    ldrb w17, [x21, x15]
    cmp  w17, #'#'
    b.ne .Ld3_tb_next
    sub  x15, x26, #1
    lsl  x15, x15, #10
    sub  x16, x14, #1
    add  x15, x15, x16
    ldrb w17, [x21, x15]
    cmp  w17, #'#'
    b.ne .Ld3_tb_next
    add  x25, x25, #1
.Ld3_tb_next:
    add  x12, x12, #1
    b    .Ld3_tb
.Ld3_ta_next:
    add  x9, x9, #1
    b    .Ld3_ta
.Ld3_p2_done:
    /* Each unordered square is discovered from four oriented edges. */
    lsr  x25, x25, #2
    bl   rt_reset
    mov  x0, x25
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
