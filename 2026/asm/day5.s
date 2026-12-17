/* day5.s — Microwave buttons.
   Buttons are parsed once into three small tables.  apply_button is a
   faithful integer-only state transition (including decimal/octal
   reshuffling); part 1 enumerates all sequences of at most 3 presses,
   part 2 performs a BFS over the 0..9999 display space.

   Teaching focus: table-driven parsing of "[...]" tokens, a single
   transition helper shared by both parts, and a visited-byte array
   coupled with a growable integer queue for BFS. */

.section .bss
.align 3
d5_opc: .skip 128
d5_a1:  .skip 128
d5_a2:  .skip 128

.text

/* byte in w0 -> digit value in x0, or -1 */
.Ld5_digitval:
    sub  w1, w0, #'0'
    cmp  w1, #9
    b.hi .Ld5_dv_bad
    mov  x0, x1
    ret
.Ld5_dv_bad:
    mov  x0, #-1
    ret

/* Parse "[...]" button tokens.
   x0=raw, x1=len -> x0=number of buttons (tables at d5_opc/a1/a2). */
.Ld5_parse:
    stp  x29, x30, [sp, #-96]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    str  x27, [sp, #80]
    mov  x19, x0
    mov  x20, x1
    mov  x21, #0               /* nb */
    mov  x22, #0               /* cursor */
.Ld5_parse_loop:
    cmp  x22, x20
    b.hs .Ld5_parse_done
    ldrb w9, [x19, x22]
    cmp  w9, #'['
    b.ne .Ld5_parse_skip
    add  x23, x22, #1          /* inner start */
    mov  x24, x23              /* j */
.Ld5_parse_find:
    cmp  x24, x20
    b.hs .Ld5_parse_have
    ldrb w9, [x19, x24]
    cmp  w9, #']'
    b.eq .Ld5_parse_have
    add  x24, x24, #1
    b    .Ld5_parse_find
.Ld5_parse_have:
    sub  x25, x24, x23         /* inner length */
    /* classify */
    ldrb w0, [x19, x23]
    cmp  w0, #'*'
    b.eq .Ld5_btn_mul
    cmp  w0, #'/'
    b.eq .Ld5_btn_div
    /* A '-' anywhere inside "[a1-a2]" selects the repeat button. */
    mov  x9, #0                /* scan offset */
    mov  x10, #0               /* saw a dash? */
.Ld5_hasdash:
    cmp  x9, x25
    b.hs .Ld5_nodash
    add  x12, x23, x9
    ldrb w11, [x19, x12]
    cmp  w11, #'-'
    b.ne .Ld5_hd_next
    mov  x10, #1
.Ld5_hd_next:
    add  x9, x9, #1
    b    .Ld5_hasdash
.Ld5_nodash:
    cbnz x10, .Ld5_btn_rep
    /* Otherwise recognise the literal buttons "oct" (opcode 5) and
       "bksp" (opcode 6), and fall back to a plain decimal digit. */
    cmp  x25, #3
    b.ne .Ld5_chk_bksp
    add  x9, x19, x23
    ldrb w11, [x9]
    cmp  w11, #'o'
    b.ne .Ld5_chk_bksp
    ldrb w11, [x9, #1]
    cmp  w11, #'c'
    b.ne .Ld5_chk_bksp
    ldrb w11, [x9, #2]
    cmp  w11, #'t'
    b.ne .Ld5_chk_bksp
    mov  x1, #5
    mov  x2, #0
    mov  x3, #0
    b    .Ld5_btn_store
.Ld5_chk_bksp:
    cmp  x25, #4
    b.ne .Ld5_btn_digit
    add  x9, x19, x23
    ldrb w11, [x9]
    cmp  w11, #'b'
    b.ne .Ld5_btn_digit
    ldrb w11, [x9, #1]
    cmp  w11, #'k'
    b.ne .Ld5_btn_digit
    ldrb w11, [x9, #2]
    cmp  w11, #'s'
    b.ne .Ld5_btn_digit
    ldrb w11, [x9, #3]
    cmp  w11, #'p'
    b.ne .Ld5_btn_digit
    mov  x1, #6
    mov  x2, #0
    mov  x3, #0
    b    .Ld5_btn_store
.Ld5_btn_digit:
    add  x0, x19, x23
    mov  x1, x25
    mov  x27, #1               /* opcode 1 = append digit; keep across call */
    bl   rt_parse_i64
    mov  x2, x0                /* digit value */
    mov  x1, x27               /* restore opcode */
    mov  x3, #0
    b    .Ld5_btn_store
.Ld5_btn_mul:
    add  x0, x23, #1
    add  x0, x19, x0
    sub  x1, x25, #1
    bl   rt_parse_i64
    mov  x2, x0
    mov  x1, #2
    mov  x3, #0
    b    .Ld5_btn_store
.Ld5_btn_div:
    add  x0, x23, #1
    add  x0, x19, x0
    sub  x1, x25, #1
    bl   rt_parse_i64
    mov  x2, x0
    mov  x1, #3
    mov  x3, #0
    b    .Ld5_btn_store
.Ld5_btn_rep:
    /* a1 = digit(inner[0]), a2 = digit(inner[last]) */
    ldrb w0, [x19, x23]
    bl   .Ld5_digitval
    mov  x27, x0               /* a1 */
    add  x9, x23, x25
    sub  x9, x9, #1
    add  x9, x19, x9
    ldrb w0, [x9]
    bl   .Ld5_digitval
    mov  x3, x0
    mov  x2, x27
    mov  x1, #4
.Ld5_btn_store:
    adrp x9, d5_opc
    add  x9, x9, :lo12:d5_opc
    str  x1, [x9, x21, lsl #3]
    adrp x9, d5_a1
    add  x9, x9, :lo12:d5_a1
    str  x2, [x9, x21, lsl #3]
    adrp x9, d5_a2
    add  x9, x9, :lo12:d5_a2
    str  x3, [x9, x21, lsl #3]
    add  x21, x21, #1
    add  x22, x24, #1
    b    .Ld5_parse_loop
.Ld5_parse_skip:
    add  x22, x22, #1
    b    .Ld5_parse_loop
.Ld5_parse_done:
    mov  x0, x21
    ldr  x27, [sp, #80]
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #96
    ret

/* apply_button(x0=v, x1=opc, x2=a1, x3=a2, x4=cap) -> x0=result.
   cap != 0 enforces the four-digit screen overflow rule of part 2. */
.Ld5_apply:
    stp  x29, x30, [sp, #-176]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    mov  x19, x0               /* v */
    mov  x20, x1               /* opc */
    mov  x21, x2               /* a1 */
    mov  x22, x3               /* a2 */
    mov  x23, x4               /* cap */
    cmp  x20, #1
    b.eq .Ld5_op1
    cmp  x20, #2
    b.eq .Ld5_op2
    cmp  x20, #3
    b.eq .Ld5_op3
    cmp  x20, #4
    b.eq .Ld5_op4
    cmp  x20, #5
    b.eq .Ld5_op5
    cmp  x20, #6
    b.eq .Ld5_op6
    mov  x0, #0
    b    .Ld5_apply_ret
.Ld5_op1:
    cbnz x19, .Ld5_op1_nz
    mov  x0, x21
    b    .Ld5_cap_result
.Ld5_op1_nz:
    mov  x9, #10
    mul  x0, x19, x9
    add  x0, x0, x21
    b    .Ld5_cap_result
.Ld5_op2:
    mul  x0, x19, x21
    b    .Ld5_cap_result
.Ld5_op3:
    sdiv x0, x19, x21
    b    .Ld5_cap_result
.Ld5_op4:
    /* decimal string of v in [sp+64, ...] */
    add  x10, sp, #64          /* reversed digits */
    add  x11, sp, #96          /* forward string */
    cbnz x19, .Ld5_op4_nz
    mov  w9, #'0'
    strb w9, [x11]
    mov  x12, #1
    b    .Ld5_op4_digits
.Ld5_op4_nz:
    mov  x5, x19
    mov  x6, #0
    mov  x7, #10
.Ld5_op4_loop:
    udiv x8, x5, x7
    msub x9, x8, x7, x5
    add  x9, x9, #'0'
    strb w9, [x10, x6]
    add  x6, x6, #1
    mov  x5, x8
    cbnz x5, .Ld5_op4_loop
    mov  x12, #0
    sub  x6, x6, #1
.Ld5_op4_rev:
    cmp  x6, #0
    b.lt .Ld5_op4_digits
    ldrb w9, [x10, x6]
    strb w9, [x11, x12]
    add  x12, x12, #1
    sub  x6, x6, #1
    b    .Ld5_op4_rev
.Ld5_op4_digits:
    mov  x5, #0
.Ld5_op4_repl:
    cmp  x5, x12
    b.hs .Ld5_op4_parse
    ldrb w6, [x11, x5]
    sub  w7, w6, #'0'
    cmp  x7, x21
    b.ne .Ld5_op4_next
    add  w6, w22, #'0'
    strb w6, [x11, x5]
.Ld5_op4_next:
    add  x5, x5, #1
    b    .Ld5_op4_repl
.Ld5_op4_parse:
    mov  x0, x11
    mov  x1, x12
    bl   rt_parse_i64
    b    .Ld5_cap_result
.Ld5_op5:
    add  x10, sp, #64
    add  x11, sp, #96
    cbnz x19, .Ld5_op5_nz
    mov  w9, #'0'
    strb w9, [x11]
    mov  x12, #1
    b    .Ld5_op5_parse
.Ld5_op5_nz:
    mov  x5, x19
    mov  x6, #0
    mov  x7, #8
.Ld5_op5_loop:
    udiv x8, x5, x7
    msub x9, x8, x7, x5
    add  x9, x9, #'0'
    strb w9, [x10, x6]
    add  x6, x6, #1
    mov  x5, x8
    cbnz x5, .Ld5_op5_loop
    mov  x12, #0
    sub  x6, x6, #1
.Ld5_op5_rev:
    cmp  x6, #0
    b.lt .Ld5_op5_parse
    ldrb w9, [x10, x6]
    strb w9, [x11, x12]
    add  x12, x12, #1
    sub  x6, x6, #1
    b    .Ld5_op5_rev
.Ld5_op5_parse:
    mov  x0, x11
    mov  x1, x12
    bl   rt_parse_i64
    b    .Ld5_cap_result
.Ld5_op6:
    mov  x9, #10
    sdiv x0, x19, x9
    b    .Ld5_cap_result
.Ld5_cap_result:
    cbz  x23, .Ld5_apply_ret
    mov  x9, #10000
    cmp  x0, x9
    b.lt .Ld5_apply_ret
    mov  x0, x19
.Ld5_apply_ret:
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #176
    ret

/* add_value(x0=vals, x1=numc, x2=value) -> x0=new numc */
.Ld5_addval:
    mov  x3, #0
.Ld5_av_scan:
    cmp  x3, x1
    b.hs .Ld5_av_add
    ldr  x4, [x0, x3, lsl #3]
    cmp  x4, x2
    b.eq .Ld5_av_same
    add  x3, x3, #1
    b    .Ld5_av_scan
.Ld5_av_add:
    str  x2, [x0, x1, lsl #3]
    add  x1, x1, #1
.Ld5_av_same:
    mov  x0, x1
    ret

/* solve_5_1: parse the buttons and target, then enumerate every press
   sequence of length 1..3 until one displays the target.  x0=raw, x1=len;
   returns x0 -> rt_resbuf. */
.global solve_5_1
.type solve_5_1, %function
solve_5_1:
    stp  x29, x30, [sp, #-80]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    bl   .Ld5_parse
    mov  x19, x0               /* nb */
    movz x0, #0x10, lsl #16    /* 131072 int64 slots */
    bl   rt_alloc
    mov  x20, x0               /* vals */
    mov  x21, #0               /* numc */
    mov  x0, x20
    mov  x1, x21
    mov  x2, #0
    bl   .Ld5_addval
    mov  x21, x0
    mov  x22, #0               /* i1 */
.Ld5_p1_l1:
    cmp  x22, x19
    b.ge .Ld5_p1_l1_done
    mov  x0, #0
    adrp x9, d5_opc
    add  x9, x9, :lo12:d5_opc
    ldr  x1, [x9, x22, lsl #3]
    adrp x9, d5_a1
    add  x9, x9, :lo12:d5_a1
    ldr  x2, [x9, x22, lsl #3]
    adrp x9, d5_a2
    add  x9, x9, :lo12:d5_a2
    ldr  x3, [x9, x22, lsl #3]
    mov  x4, #0
    bl   .Ld5_apply
    mov  x23, x0               /* v1 */
    mov  x0, x20
    mov  x1, x21
    mov  x2, x23
    bl   .Ld5_addval
    mov  x21, x0
    add  x22, x22, #1
    b    .Ld5_p1_l1
.Ld5_p1_l1_done:
    mov  x22, #0
.Ld5_p1_l2o:
    cmp  x22, x19
    b.ge .Ld5_p1_l2o_done
    /* v1 is recomputed for each outer press, then v2 tries every button. */
    mov  x0, #0
    adrp x9, d5_opc
    add  x9, x9, :lo12:d5_opc
    ldr  x1, [x9, x22, lsl #3]
    adrp x9, d5_a1
    add  x9, x9, :lo12:d5_a1
    ldr  x2, [x9, x22, lsl #3]
    adrp x9, d5_a2
    add  x9, x9, :lo12:d5_a2
    ldr  x3, [x9, x22, lsl #3]
    mov  x4, #0
    bl   .Ld5_apply
    mov  x23, x0
    mov  x24, #0               /* i2 */
.Ld5_p1_l2:
    cmp  x24, x19
    b.ge .Ld5_p1_l2o_next
    mov  x0, x23
    adrp x9, d5_opc
    add  x9, x9, :lo12:d5_opc
    ldr  x1, [x9, x24, lsl #3]
    adrp x9, d5_a1
    add  x9, x9, :lo12:d5_a1
    ldr  x2, [x9, x24, lsl #3]
    adrp x9, d5_a2
    add  x9, x9, :lo12:d5_a2
    ldr  x3, [x9, x24, lsl #3]
    mov  x4, #0
    bl   .Ld5_apply
    mov  x25, x0               /* v2 */
    mov  x0, x20
    mov  x1, x21
    mov  x2, x25
    bl   .Ld5_addval
    mov  x21, x0
    add  x24, x24, #1
    b    .Ld5_p1_l2
.Ld5_p1_l2o_next:
    add  x22, x22, #1
    b    .Ld5_p1_l2o
.Ld5_p1_l2o_done:
    mov  x22, #0
.Ld5_p1_l3o:
    cmp  x22, x19
    b.ge .Ld5_p1_done
    mov  x0, #0
    adrp x9, d5_opc
    add  x9, x9, :lo12:d5_opc
    ldr  x1, [x9, x22, lsl #3]
    adrp x9, d5_a1
    add  x9, x9, :lo12:d5_a1
    ldr  x2, [x9, x22, lsl #3]
    adrp x9, d5_a2
    add  x9, x9, :lo12:d5_a2
    ldr  x3, [x9, x22, lsl #3]
    mov  x4, #0
    bl   .Ld5_apply
    mov  x23, x0
    mov  x24, #0
.Ld5_p1_l3m:
    cmp  x24, x19
    b.ge .Ld5_p1_l3o_next
    mov  x0, x23
    adrp x9, d5_opc
    add  x9, x9, :lo12:d5_opc
    ldr  x1, [x9, x24, lsl #3]
    adrp x9, d5_a1
    add  x9, x9, :lo12:d5_a1
    ldr  x2, [x9, x24, lsl #3]
    adrp x9, d5_a2
    add  x9, x9, :lo12:d5_a2
    ldr  x3, [x9, x24, lsl #3]
    mov  x4, #0
    bl   .Ld5_apply
    mov  x25, x0
    mov  x26, #0
.Ld5_p1_l3i:
    cmp  x26, x19
    b.ge .Ld5_p1_l3m_next
    mov  x0, x25
    adrp x9, d5_opc
    add  x9, x9, :lo12:d5_opc
    ldr  x1, [x9, x26, lsl #3]
    adrp x9, d5_a1
    add  x9, x9, :lo12:d5_a1
    ldr  x2, [x9, x26, lsl #3]
    adrp x9, d5_a2
    add  x9, x9, :lo12:d5_a2
    ldr  x3, [x9, x26, lsl #3]
    mov  x4, #0
    bl   .Ld5_apply
    mov  x2, x0
    mov  x0, x20
    mov  x1, x21
    bl   .Ld5_addval
    mov  x21, x0
    add  x26, x26, #1
    b    .Ld5_p1_l3i
.Ld5_p1_l3m_next:
    add  x24, x24, #1
    b    .Ld5_p1_l3m
.Ld5_p1_l3o_next:
    add  x22, x22, #1
    b    .Ld5_p1_l3o
.Ld5_p1_done:
    mov  x9, #0
    mov  x10, #0
.Ld5_p1_sum:
    cmp  x9, x21
    b.hs .Ld5_p1_sum_done
    ldr  x11, [x20, x9, lsl #3]
    add  x10, x10, x11
    add  x9, x9, #1
    b    .Ld5_p1_sum
.Ld5_p1_sum_done:
    bl   rt_reset
    mov  x0, x10
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #80
    ret

/* solve_5_2: BFS across the 0..9999 display states using the same button
   transition table; the distance of the target is the answer.
   x0=raw, x1=len; returns x0 -> rt_resbuf. */
.global solve_5_2
.type solve_5_2, %function
solve_5_2:
    stp  x29, x30, [sp, #-80]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    bl   .Ld5_parse
    mov  x19, x0               /* nb */
    movz x0, #0x2710
    bl   rt_alloc
    mov  x20, x0               /* seen bytes */
    movz x0, #0x3880
    movk x0, #1, lsl #16       /* 80000 bytes */
    bl   rt_alloc
    mov  x21, x0               /* queue int64 */
    mov  x9, #1
    strb w9, [x20]             /* value 0 seen */
    str  xzr, [x21]            /* queue[0] = 0 */
    mov  x22, #0               /* head */
    mov  x23, #1               /* tail count */
.Ld5_p2_bfs:
    cmp  x22, x23
    b.ge .Ld5_p2_bfs_done
    ldr  x24, [x21, x22, lsl #3]
    add  x22, x22, #1
    mov  x25, #0               /* button */
.Ld5_p2_btn:
    cmp  x25, x19
    b.ge .Ld5_p2_bfs
    mov  x0, x24
    adrp x9, d5_opc
    add  x9, x9, :lo12:d5_opc
    ldr  x1, [x9, x25, lsl #3]
    adrp x9, d5_a1
    add  x9, x9, :lo12:d5_a1
    ldr  x2, [x9, x25, lsl #3]
    adrp x9, d5_a2
    add  x9, x9, :lo12:d5_a2
    ldr  x3, [x9, x25, lsl #3]
    mov  x4, #1
    bl   .Ld5_apply
    ldrb w9, [x20, x0]
    cbnz w9, .Ld5_p2_btn_next
    mov  w9, #1
    strb w9, [x20, x0]
    str  x0, [x21, x23, lsl #3]
    add  x23, x23, #1
.Ld5_p2_btn_next:
    add  x25, x25, #1
    b    .Ld5_p2_btn
.Ld5_p2_bfs_done:
    mov  x9, #0
    mov  x10, #0
    movz x12, #0x2710
.Ld5_p2_sum:
    cmp  x9, x12
    b.hs .Ld5_p2_sum_done
    ldrb w11, [x20, x9]
    cbz  w11, .Ld5_p2_sum_next
    add  x10, x10, x9
.Ld5_p2_sum_next:
    add  x9, x9, #1
    b    .Ld5_p2_sum
.Ld5_p2_sum_done:
    bl   rt_reset
    mov  x0, x10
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
