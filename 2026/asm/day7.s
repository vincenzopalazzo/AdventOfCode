/* day7.s — hat instructions.
   The input contains many "NAME is ..." lines in three shapes:
     NAME is at x,y
     NAME is dx,dy from BASE
     NAME is between A and B
   Part 1 resolves SHOVEL by repeatedly propagating known coordinates.
   Part 2 treats the same rules as a sparse linear system and solves it
   with Gaussian elimination and partial pivoting in double precision.
   Teaching focus: tokenising lines in a flat byte buffer, fixed-width
   NUL-terminated name tables, floating-point argument registers, and
   scaled indexed addressing into a row-major matrix. */

.section .rodata
.Ld7_s_is:      .asciz "is"
.Ld7_s_at:      .asciz "at"
.Ld7_s_between: .asciz "between"
.Ld7_s_and:     .asciz "and"
.Ld7_s_from:    .asciz "from"
.Ld7_s_shovel:  .asciz "SHOVEL"
.Ld7_s_X:       .asciz "X"
.align 3
.Ld7_c_half:    .double 0.5
.Ld7_c_one:     .double 1.0
.Ld7_c_two:     .double 2.0
.Ld7_c_eps12:   .double 1e-12
.Ld7_c_eps6:    .double 1e-6
.Ld7_c_eps4:    .double 5e-4
.Ld7_msg_over:  .asciz "day 7: too many instructions"
.Ld7_msg_bad8:  .asciz "day 7: bad line: at"
.Ld7_msg_bad9:  .asciz "day 7: bad line: between"
.Ld7_msg_bad10: .asciz "day 7: bad line: offset"
.Ld7_msg_none1: .asciz "day 7: no instructions parsed"
.Ld7_msg_kover: .asciz "day 7: name table overflow"
.Ld7_msg_nosh:  .asciz "day 7: SHOVEL could not be resolved"
.Ld7_msg_frac1: .asciz "day 7: fractional SHOVEL coordinates"
.Ld7_msg_none2: .asciz "day 7: no instructions parsed"
.Ld7_msg_vover: .asciz "day 7: too many location names"
.Ld7_msg_res1:  .asciz "day 7: residual mismatch on anchor instruction"
.Ld7_msg_res2:  .asciz "day 7: residual mismatch on offset instruction"
.Ld7_msg_res3:  .asciz "day 7: residual mismatch on between instruction"
.Ld7_msg_fx:    .asciz "day 7: fractional X coordinates"

.section .bss
.align 4
d7_ltype:  .skip 16384          /* 4096 * 4 bytes */
d7_lname:  .skip 131072         /* 4096 * 32-byte NUL strings */
d7_o1:     .skip 131072
d7_o2:     .skip 131072
d7_kname:  .skip 131072         /* part 1 known locations */
d7_vnames: .skip 32768          /* part 2 variable names (1024 * 32) */
.align 8
d7_a1:     .skip 32768          /* 4096 doubles */
d7_a2:     .skip 32768
d7_kx:     .skip 32768
d7_ky:     .skip 32768
d7_sxv:    .skip 32768          /* 4096 doubles */
d7_syv:    .skip 32768
d7_xc:     .skip 8192           /* 1024 doubles */
d7_yc:     .skip 8192
.align 4
d7_pcol:   .skip 16384          /* 4096 ints */
d7_done:   .skip 4096
d7_nl:     .skip 4
d7_nk:     .skip 4
d7_nv:     .skip 4
d7_tx:     .skip 4

.text

/* .Ld7_lit_eq: x0=tok ptr, x1=tok len, x2=lit ptr, x3=lit len
   -> x0 = 1 if byte-equal else 0. Clobbers x4,x5,x6. */
.Ld7_lit_eq:
    cmp  x1, x3
    b.ne 3f
    mov  x4, #0
1:  cmp  x4, x1
    b.hs 2f
    ldrb w5, [x0, x4]
    ldrb w6, [x2, x4]
    cmp  w5, w6
    b.ne 3f
    add  x4, x4, #1
    b    1b
2:  mov  x0, #1
    ret
3:  mov  x0, #0
    ret

/* .Ld7_tok: x0=line ptr, x1=line len, x2=pos
   -> x0=ok (1/0), x1=tok ptr, x2=tok len, x4=new pos.
   Skips spaces; token runs to the next space or end of line.
   Clobbers x3,x5. */
.Ld7_tok:
1:  cmp  x2, x1
    b.hs 2f
    ldrb w3, [x0, x2]
    cmp  w3, #' '
    b.ne 4f
    add  x2, x2, #1
    b    1b
2:  mov  x0, #0
    mov  x1, #0
    mov  x2, #0
    mov  x4, #0
    ret
4:  mov  x4, x2                /* start */
5:  cmp  x2, x1
    b.hs 6f
    ldrb w3, [x0, x2]
    cmp  w3, #' '
    b.eq 6f
    add  x2, x2, #1
    b    5b
6:  mov  x5, x2                /* end */
    add  x1, x0, x4            /* tok ptr */
    sub  x2, x5, x4            /* tok len */
    mov  x0, #1
    mov  x4, x5
    ret

/* .Ld7_pair: x0=ptr, x1=len -> x0=ok, x1=x (signed), x2=y (signed).
   Two decimal integers separated by a comma, with optional signs. */
.Ld7_pair:
    mov  x2, #0                /* p */
    mov  x3, #1                /* sx */
    cmp  x2, x1
    b.hs .Ld7_pair_fail
    ldrb w6, [x0, x2]
    cmp  w6, #'-'
    b.ne .Ld7_pair_p1
    mov  x3, #-1
    add  x2, x2, #1
    b    .Ld7_pair_n1
.Ld7_pair_p1:
    cmp  w6, #'+'
    b.ne .Ld7_pair_n1
    add  x2, x2, #1
.Ld7_pair_n1:
    mov  x4, #0                /* v */
    mov  x5, #0                /* digits */
.Ld7_pair_d1:
    cmp  x2, x1
    b.hs .Ld7_pair_e1
    ldrb w6, [x0, x2]
    sub  w7, w6, #'0'
    cmp  w7, #9
    b.hi .Ld7_pair_e1
    mov  x8, #10
    mul  x4, x4, x8
    add  x4, x4, x7
    add  x2, x2, #1
    add  x5, x5, #1
    b    .Ld7_pair_d1
.Ld7_pair_e1:
    cbz  x5, .Ld7_pair_fail
    mul  x9, x3, x4            /* x */
    cmp  x2, x1
    b.hs 1f
    ldrb w6, [x0, x2]
    cmp  w6, #','
    b.ne 1f
    add  x2, x2, #1
1:  mov  x10, #1               /* sy */
    cmp  x2, x1
    b.hs .Ld7_pair_n2
    ldrb w6, [x0, x2]
    cmp  w6, #'-'
    b.ne 2f
    mov  x10, #-1
    add  x2, x2, #1
    b    .Ld7_pair_n2
2:  cmp  w6, #'+'
    b.ne .Ld7_pair_n2
    add  x2, x2, #1
.Ld7_pair_n2:
    mov  x11, #0               /* w */
    mov  x12, #0               /* wdigits */
.Ld7_pair_d2:
    cmp  x2, x1
    b.hs .Ld7_pair_e2
    ldrb w6, [x0, x2]
    sub  w7, w6, #'0'
    cmp  w7, #9
    b.hi .Ld7_pair_e2
    mov  x8, #10
    mul  x11, x11, x8
    add  x11, x11, x7
    add  x2, x2, #1
    add  x12, x12, #1
    b    .Ld7_pair_d2
.Ld7_pair_e2:
    cbz  x12, .Ld7_pair_fail
    mul  x2, x10, x11          /* y */
    mov  x1, x9                /* x */
    mov  x0, #1
    ret
.Ld7_pair_fail:
    mov  x0, #0
    mov  x1, #0
    mov  x2, #0
    ret

/* .Ld7_copy_name: x0=dst, x1=src, x2=len -> NUL-terminated copy. */
.Ld7_copy_name:
    mov  x3, #0
1:  cmp  x3, x2
    b.hs 2f
    ldrb w4, [x1, x3]
    strb w4, [x0, x3]
    add  x3, x3, #1
    b    1b
2:  strb wzr, [x0, x3]
    ret

/* .Ld7_parse: x0=raw ptr, x1=len. Fills rule tables and d7_nl.
   Frame (272): saved x19-x28 at 16..95, locals:
     96 lineptr, 104 linelen, 112 pos, 120/128 t0,
     136/144 t1, 152/160 t2, 168/176 t3,
     184/192 extra tok A, 200/208 extra tok B, 216/224 extra tok C,
     232 nl temp, 240/248 pair doubles. */
.Ld7_parse:
    stp  x29, x30, [sp, #-272]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    mov  x19, x0
    mov  x20, x1
    mov  x21, #0
    mov  w22, #0
    adrp x9, d7_nl
    add  x9, x9, :lo12:d7_nl
    str  w22, [x9]
.Ld7_parse_loop:
    cmp  x21, x20
    b.hs .Ld7_parse_done
    add  x22, x19, x21         /* lineptr */
    mov  x23, x21
.Ld7_find_nl:
    cmp  x23, x20
    b.hs .Ld7_line_ready
    ldrb w9, [x19, x23]
    cmp  w9, #0x0a
    b.eq .Ld7_line_ready
    add  x23, x23, #1
    b    .Ld7_find_nl
.Ld7_line_ready:
    sub  x24, x23, x21         /* linelen */
    add  x21, x23, #1
    cbz  x24, .Ld7_parse_loop
    str  x22, [sp, #96]
    str  x24, [sp, #104]
    mov  x25, #0
    mov  x0, x22
    mov  x1, x24
    mov  x2, x25
    bl   .Ld7_tok
    cbz  x0, .Ld7_parse_loop
    str  x1, [sp, #120]
    str  x2, [sp, #128]
    mov  x25, x4
    mov  x0, x22
    mov  x1, x24
    mov  x2, x25
    bl   .Ld7_tok
    cbz  x0, .Ld7_parse_loop
    str  x1, [sp, #136]
    str  x2, [sp, #144]
    mov  x25, x4
    mov  x0, x22
    mov  x1, x24
    mov  x2, x25
    bl   .Ld7_tok
    cbz  x0, .Ld7_parse_loop
    str  x1, [sp, #152]
    str  x2, [sp, #160]
    mov  x25, x4
    /* t1 == "is" */
    ldr  x0, [sp, #136]
    ldr  x1, [sp, #144]
    adrp x2, .Ld7_s_is
    add  x2, x2, :lo12:.Ld7_s_is
    mov  x3, #2
    bl   .Ld7_lit_eq
    cbz  x0, .Ld7_parse_loop
    /* accept a new rule */
    adrp x9, d7_nl
    add  x9, x9, :lo12:d7_nl
    ldr  w26, [x9]
    add  w26, w26, #1
    cmp  w26, #4096
    b.le 1f
    adrp x0, .Ld7_msg_over
    add  x0, x0, :lo12:.Ld7_msg_over
    bl   rt_err_cstr
    mov  x0, #7
    mov  x8, #93
    svc  #0
1:  str  w26, [x9]
    sub  x27, x26, #1          /* 0-based rule index */
    adrp x28, d7_lname
    add  x28, x28, :lo12:d7_lname
    add  x28, x28, x27, lsl #5
    mov  x0, x28
    ldr  x1, [sp, #120]
    ldr  x2, [sp, #128]
    bl   .Ld7_copy_name
    /* t2 == "at" ? */
    ldr  x0, [sp, #152]
    ldr  x1, [sp, #160]
    adrp x2, .Ld7_s_at
    add  x2, x2, :lo12:.Ld7_s_at
    mov  x3, #2
    bl   .Ld7_lit_eq
    cbz  x0, .Ld7_chk_between
    mov  x0, x22
    mov  x1, x24
    mov  x2, x25
    bl   .Ld7_tok
    cbz  x0, .Ld7_bad8
    mov  x0, x1
    mov  x1, x2
    bl   .Ld7_pair
    cbz  x0, .Ld7_bad8
    scvtf d0, x1
    scvtf d1, x2
    adrp x9, d7_ltype
    add  x9, x9, :lo12:d7_ltype
    mov  w10, #1
    str  w10, [x9, x27, lsl #2]
    adrp x9, d7_a1
    add  x9, x9, :lo12:d7_a1
    str  d0, [x9, x27, lsl #3]
    adrp x9, d7_a2
    add  x9, x9, :lo12:d7_a2
    str  d1, [x9, x27, lsl #3]
    adrp x9, d7_o1
    add  x9, x9, :lo12:d7_o1
    add  x9, x9, x27, lsl #5
    strb wzr, [x9]
    adrp x9, d7_o2
    add  x9, x9, :lo12:d7_o2
    add  x9, x9, x27, lsl #5
    strb wzr, [x9]
    b    .Ld7_parse_loop
.Ld7_chk_between:
    ldr  x0, [sp, #152]
    ldr  x1, [sp, #160]
    adrp x2, .Ld7_s_between
    add  x2, x2, :lo12:.Ld7_s_between
    mov  x3, #7
    bl   .Ld7_lit_eq
    cbz  x0, .Ld7_offset_form
    mov  x0, x22
    mov  x1, x24
    mov  x2, x25
    bl   .Ld7_tok
    cbz  x0, .Ld7_bad9
    str  x1, [sp, #184]
    str  x2, [sp, #192]
    mov  x25, x4
    mov  x0, x22
    mov  x1, x24
    mov  x2, x25
    bl   .Ld7_tok
    cbz  x0, .Ld7_bad9
    str  x1, [sp, #200]
    str  x2, [sp, #208]
    mov  x25, x4
    mov  x0, x22
    mov  x1, x24
    mov  x2, x25
    bl   .Ld7_tok
    cbz  x0, .Ld7_bad9
    str  x1, [sp, #216]
    str  x2, [sp, #224]
    ldr  x0, [sp, #200]
    ldr  x1, [sp, #208]
    adrp x2, .Ld7_s_and
    add  x2, x2, :lo12:.Ld7_s_and
    mov  x3, #3
    bl   .Ld7_lit_eq
    cbz  x0, .Ld7_bad9
    adrp x9, d7_ltype
    add  x9, x9, :lo12:d7_ltype
    mov  w10, #3
    str  w10, [x9, x27, lsl #2]
    adrp x9, d7_o1
    add  x9, x9, :lo12:d7_o1
    add  x9, x9, x27, lsl #5
    mov  x0, x9
    ldr  x1, [sp, #184]
    ldr  x2, [sp, #192]
    bl   .Ld7_copy_name
    adrp x9, d7_o2
    add  x9, x9, :lo12:d7_o2
    add  x9, x9, x27, lsl #5
    mov  x0, x9
    ldr  x1, [sp, #216]
    ldr  x2, [sp, #224]
    bl   .Ld7_copy_name
    adrp x9, d7_a1
    add  x9, x9, :lo12:d7_a1
    str  xzr, [x9, x27, lsl #3]
    adrp x9, d7_a2
    add  x9, x9, :lo12:d7_a2
    str  xzr, [x9, x27, lsl #3]
    b    .Ld7_parse_loop
.Ld7_offset_form:
    ldr  x0, [sp, #152]
    ldr  x1, [sp, #160]
    bl   .Ld7_pair
    cbz  x0, .Ld7_bad10
    scvtf d0, x1
    scvtf d1, x2
    str  d0, [sp, #240]
    str  d1, [sp, #248]
    mov  x0, x22
    mov  x1, x24
    mov  x2, x25
    bl   .Ld7_tok
    cbz  x0, .Ld7_bad10
    str  x1, [sp, #184]
    str  x2, [sp, #192]
    mov  x25, x4
    mov  x0, x22
    mov  x1, x24
    mov  x2, x25
    bl   .Ld7_tok
    cbz  x0, .Ld7_bad10
    str  x1, [sp, #200]
    str  x2, [sp, #208]
    ldr  x0, [sp, #184]
    ldr  x1, [sp, #192]
    adrp x2, .Ld7_s_from
    add  x2, x2, :lo12:.Ld7_s_from
    mov  x3, #4
    bl   .Ld7_lit_eq
    cbz  x0, .Ld7_bad10
    adrp x9, d7_ltype
    add  x9, x9, :lo12:d7_ltype
    mov  w10, #2
    str  w10, [x9, x27, lsl #2]
    adrp x9, d7_o1
    add  x9, x9, :lo12:d7_o1
    add  x9, x9, x27, lsl #5
    mov  x0, x9
    ldr  x1, [sp, #200]
    ldr  x2, [sp, #208]
    bl   .Ld7_copy_name
    adrp x9, d7_o2
    add  x9, x9, :lo12:d7_o2
    add  x9, x9, x27, lsl #5
    strb wzr, [x9]
    adrp x9, d7_a1
    add  x9, x9, :lo12:d7_a1
    ldr  d0, [sp, #240]
    str  d0, [x9, x27, lsl #3]
    adrp x9, d7_a2
    add  x9, x9, :lo12:d7_a2
    ldr  d1, [sp, #248]
    str  d1, [x9, x27, lsl #3]
    b    .Ld7_parse_loop
.Ld7_bad8:
    adrp x0, .Ld7_msg_bad8
    add  x0, x0, :lo12:.Ld7_msg_bad8
    bl   rt_err_cstr
    mov  x0, #8
    mov  x8, #93
    svc  #0
.Ld7_bad9:
    adrp x0, .Ld7_msg_bad9
    add  x0, x0, :lo12:.Ld7_msg_bad9
    bl   rt_err_cstr
    mov  x0, #9
    mov  x8, #93
    svc  #0
.Ld7_bad10:
    adrp x0, .Ld7_msg_bad10
    add  x0, x0, :lo12:.Ld7_msg_bad10
    bl   rt_err_cstr
    mov  x0, #10
    mov  x8, #93
    svc  #0
.Ld7_parse_done:
    ldp  x27, x28, [sp, #80]
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #272
    ret

/* .Ld7_find_known: x0 = NUL name -> x0 = 1-based known index or 0.
   Clobbers x9-x14 only (and rt_cstr_eq's x2-x4). */
.Ld7_find_known:
    stp  x29, x30, [sp, #-16]!
    mov  x14, x0
    adrp x10, d7_nk
    add  x10, x10, :lo12:d7_nk
    ldr  w11, [x10]
    mov  x9, #1
    adrp x12, d7_kname
    add  x12, x12, :lo12:d7_kname
1:  cmp  x9, x11
    b.gt 3f
    sub  x13, x9, #1
    lsl  x13, x13, #5
    add  x13, x12, x13
    mov  x0, x13
    mov  x1, x14
    bl   rt_cstr_eq
    cbnz x0, 2f
    add  x9, x9, #1
    b    1b
2:  mov  x0, x9
    ldp  x29, x30, [sp], #16
    ret
3:  mov  x0, #0
    ldp  x29, x30, [sp], #16
    ret

/* .Ld7_add_known: x0 = NUL name, d0 = x, d1 = y.
   Appends to the known table, erroring on overflow past 4096. */
.Ld7_add_known:
    mov  x14, x0
    adrp x10, d7_nk
    add  x10, x10, :lo12:d7_nk
    ldr  w11, [x10]
    add  w11, w11, #1
    mov  w12, #4096
    cmp  w11, w12
    b.le 1f
    adrp x0, .Ld7_msg_kover
    add  x0, x0, :lo12:.Ld7_msg_kover
    bl   rt_err_cstr
    mov  x0, #12
    mov  x8, #93
    svc  #0
1:  str  w11, [x10]
    sub  x13, x11, #1
    lsl  x13, x13, #5
    adrp x12, d7_kname
    add  x12, x12, :lo12:d7_kname
    add  x12, x12, x13
    /* copy NUL-terminated name from x14 to x12 */
    mov  x9, #0
2:  ldrb w10, [x14, x9]
    strb w10, [x12, x9]
    cbz  w10, 3f
    add  x9, x9, #1
    b    2b
3:  sub  x13, x11, #1
    adrp x12, d7_kx
    add  x12, x12, :lo12:d7_kx
    str  d0, [x12, x13, lsl #3]
    adrp x12, d7_ky
    add  x12, x12, :lo12:d7_ky
    str  d1, [x12, x13, lsl #3]
    ret

/* .Ld7_var_id: x0 = NUL name -> x0 = 1-based variable id.
   Inserts new names up to 1024, erroring past that. */
.Ld7_var_id:
    stp  x29, x30, [sp, #-16]!
    mov  x14, x0
    adrp x10, d7_nv
    add  x10, x10, :lo12:d7_nv
    ldr  w11, [x10]
    mov  x9, #1
    adrp x12, d7_vnames
    add  x12, x12, :lo12:d7_vnames
1:  cmp  x9, x11
    b.gt 4f
    sub  x13, x9, #1
    lsl  x13, x13, #5
    add  x13, x12, x13
    mov  x0, x13
    mov  x1, x14
    bl   rt_cstr_eq
    cbnz x0, 3f
    add  x9, x9, #1
    b    1b
3:  mov  x0, x9
    ldp  x29, x30, [sp], #16
    ret
4:  add  w11, w11, #1
    cmp  w11, #1024
    b.le 5f
    adrp x0, .Ld7_msg_vover
    add  x0, x0, :lo12:.Ld7_msg_vover
    bl   rt_err_cstr
    mov  x0, #16
    mov  x8, #93
    svc  #0
5:  str  w11, [x10]
    sub  x13, x11, #1
    lsl  x13, x13, #5
    add  x12, x12, x13         /* x12 is d7_vnames base */
    mov  x9, #0
6:  ldrb w10, [x14, x9]
    strb w10, [x12, x9]
    cbz  w10, 7f
    add  x9, x9, #1
    b    6b
7:  mov  x0, x11
    ldp  x29, x30, [sp], #16
    ret

/* solve_7_1: parse the instruction lines and resolve SHOVEL by forward
   closure over known locations ("is at" gives anchors, "is dx,dy from"
   and "is between A and B" derive/fill the rest).  Parses as double values
   and prints integer coordinates, erroring if they are non-integral.
   x0=raw, x1=len; returns x0 -> rt_resbuf ("x,y"). */
.global solve_7_1
.type solve_7_1, %function
solve_7_1:
    stp  x29, x30, [sp, #-128]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    mov  x19, x0
    mov  x20, x1
    bl   .Ld7_parse
    adrp x9, d7_nl
    add  x9, x9, :lo12:d7_nl
    ldr  w21, [x9]
    cbnz w21, 1f
    adrp x0, .Ld7_msg_none1
    add  x0, x0, :lo12:.Ld7_msg_none1
    bl   rt_err_cstr
    mov  x0, #11
    mov  x8, #93
    svc  #0
1:  adrp x9, d7_nk
    add  x9, x9, :lo12:d7_nk
    str  wzr, [x9]
    adrp x0, d7_done
    add  x0, x0, :lo12:d7_done
    mov  x1, x21
    bl   rt_memzero
    mov  x22, #1
.Ld7_p1_while:
    cbz  x22, .Ld7_p1_done
    mov  x22, #0
    mov  x23, #0
.Ld7_p1_for:
    cmp  x23, x21
    b.hs .Ld7_p1_while
    adrp x9, d7_done
    add  x9, x9, :lo12:d7_done
    ldrb w10, [x9, x23]
    cbnz w10, .Ld7_p1_next
    adrp x9, d7_ltype
    add  x9, x9, :lo12:d7_ltype
    ldr  w11, [x9, x23, lsl #2]
    cmp  w11, #1
    b.eq .Ld7_p1_at
    cmp  w11, #2
    b.eq .Ld7_p1_from
    /* between */
    adrp x9, d7_o1
    add  x9, x9, :lo12:d7_o1
    add  x9, x9, x23, lsl #5
    mov  x0, x9
    bl   .Ld7_find_known
    cbz  x0, .Ld7_p1_next
    mov  x24, x0
    adrp x9, d7_o2
    add  x9, x9, :lo12:d7_o2
    add  x9, x9, x23, lsl #5
    mov  x0, x9
    bl   .Ld7_find_known
    cbz  x0, .Ld7_p1_next
    mov  x25, x0
    adrp x9, d7_kx
    add  x9, x9, :lo12:d7_kx
    sub  x10, x24, #1
    ldr  d0, [x9, x10, lsl #3]
    sub  x11, x25, #1
    ldr  d1, [x9, x11, lsl #3]
    fadd d0, d0, d1
    adrp x12, .Ld7_c_half
    add  x12, x12, :lo12:.Ld7_c_half
    ldr  d2, [x12]
    fmul d0, d0, d2
    adrp x9, d7_ky
    add  x9, x9, :lo12:d7_ky
    ldr  d1, [x9, x10, lsl #3]
    ldr  d3, [x9, x11, lsl #3]
    fadd d1, d1, d3
    fmul d1, d1, d2
    adrp x9, d7_lname
    add  x9, x9, :lo12:d7_lname
    add  x9, x9, x23, lsl #5
    mov  x0, x9
    bl   .Ld7_add_known
    mov  x22, #1
    b    .Ld7_p1_mark
.Ld7_p1_from:
    adrp x9, d7_o1
    add  x9, x9, :lo12:d7_o1
    add  x9, x9, x23, lsl #5
    mov  x0, x9
    bl   .Ld7_find_known
    cbz  x0, .Ld7_p1_next
    sub  x24, x0, #1
    adrp x9, d7_kx
    add  x9, x9, :lo12:d7_kx
    ldr  d0, [x9, x24, lsl #3]
    adrp x9, d7_a1
    add  x9, x9, :lo12:d7_a1
    ldr  d1, [x9, x23, lsl #3]
    fadd d0, d0, d1
    adrp x9, d7_ky
    add  x9, x9, :lo12:d7_ky
    ldr  d1, [x9, x24, lsl #3]
    adrp x9, d7_a2
    add  x9, x9, :lo12:d7_a2
    ldr  d2, [x9, x23, lsl #3]
    fadd d1, d1, d2
    adrp x9, d7_lname
    add  x9, x9, :lo12:d7_lname
    add  x9, x9, x23, lsl #5
    mov  x0, x9
    bl   .Ld7_add_known
    mov  x22, #1
    b    .Ld7_p1_mark
.Ld7_p1_at:
    adrp x9, d7_lname
    add  x9, x9, :lo12:d7_lname
    add  x9, x9, x23, lsl #5
    mov  x0, x9
    adrp x9, d7_a1
    add  x9, x9, :lo12:d7_a1
    ldr  d0, [x9, x23, lsl #3]
    adrp x9, d7_a2
    add  x9, x9, :lo12:d7_a2
    ldr  d1, [x9, x23, lsl #3]
    bl   .Ld7_add_known
    mov  x22, #1
.Ld7_p1_mark:
    adrp x9, d7_done
    add  x9, x9, :lo12:d7_done
    mov  w10, #1
    strb w10, [x9, x23]
.Ld7_p1_next:
    add  x23, x23, #1
    b    .Ld7_p1_for
.Ld7_p1_done:
    adrp x0, .Ld7_s_shovel
    add  x0, x0, :lo12:.Ld7_s_shovel
    bl   .Ld7_find_known
    cbnz x0, 2f
    adrp x0, .Ld7_msg_nosh
    add  x0, x0, :lo12:.Ld7_msg_nosh
    bl   rt_err_cstr
    mov  x0, #13
    mov  x8, #93
    svc  #0
2:  sub  x9, x0, #1
    adrp x10, d7_kx
    add  x10, x10, :lo12:d7_kx
    ldr  d0, [x10, x9, lsl #3]
    adrp x10, d7_ky
    add  x10, x10, :lo12:d7_ky
    ldr  d1, [x10, x9, lsl #3]
    str  d0, [sp, #96]
    str  d1, [sp, #104]
    adrp x9, .Ld7_c_half
    add  x9, x9, :lo12:.Ld7_c_half
    ldr  d4, [x9]
    fadd d2, d0, d4
    frintm d2, d2
    fcvtzs x26, d2
    fadd d2, d1, d4
    frintm d2, d2
    fcvtzs x27, d2
    /* verify fractional part <= 1e-6 */
    adrp x9, .Ld7_c_eps6
    add  x9, x9, :lo12:.Ld7_c_eps6
    ldr  d5, [x9]
    scvtf d2, x26
    fsub d2, d0, d2
    fabs d2, d2
    fcmp d2, d5
    b.gt .Ld7_p1_frac
    scvtf d2, x27
    fsub d2, d1, d2
    fabs d2, d2
    fcmp d2, d5
    b.gt .Ld7_p1_frac
    bl   rt_reset
    mov  x0, x26
    bl   rt_emit_i64
    mov  x0, #','
    bl   rt_emit_char
    mov  x0, x27
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldp  x27, x28, [sp, #80]
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #128
    ret
.Ld7_p1_frac:
    adrp x0, .Ld7_msg_frac1
    add  x0, x0, :lo12:.Ld7_msg_frac1
    bl   rt_err_cstr
    mov  x0, #14
    mov  x8, #93
    svc  #0

/* solve_7_2: solve for all derived location coordinates as a linear
   system in double precision (Gaussian elimination with partial
   pivoting), then report SHOVEL.  The residual check catches badly
   conditioned or inconsistent systems before printing.  x0=raw, x1=len;
   returns x0 -> rt_resbuf ("x,y"). */
.global solve_7_2
.type solve_7_2, %function
solve_7_2:
    stp  x29, x30, [sp, #-128]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    mov  x19, x0
    mov  x20, x1
    bl   .Ld7_parse
    adrp x9, d7_nl
    add  x9, x9, :lo12:d7_nl
    ldr  w21, [x9]
    cbnz w21, 1f
    adrp x0, .Ld7_msg_none2
    add  x0, x0, :lo12:.Ld7_msg_none2
    bl   rt_err_cstr
    mov  x0, #15
    mov  x8, #93
    svc  #0
1:  /* collect variables in rule order */
    adrp x9, d7_nv
    add  x9, x9, :lo12:d7_nv
    str  wzr, [x9]
    mov  x22, #0
.Ld7_p2_collect:
    cmp  x22, x21
    b.hs .Ld7_p2_collected
    adrp x9, d7_ltype
    add  x9, x9, :lo12:d7_ltype
    ldr  w23, [x9, x22, lsl #2]
    adrp x0, d7_lname
    add  x0, x0, :lo12:d7_lname
    add  x0, x0, x22, lsl #5
    bl   .Ld7_var_id
    cmp  w23, #1
    b.eq .Ld7_p2_cnext
    adrp x0, d7_o1
    add  x0, x0, :lo12:d7_o1
    add  x0, x0, x22, lsl #5
    bl   .Ld7_var_id
    cmp  w23, #2
    b.eq .Ld7_p2_cnext
    adrp x0, d7_o2
    add  x0, x0, :lo12:d7_o2
    add  x0, x0, x22, lsl #5
    bl   .Ld7_var_id
.Ld7_p2_cnext:
    add  x22, x22, #1
    b    .Ld7_p2_collect
.Ld7_p2_collected:
    adrp x0, .Ld7_s_X
    add  x0, x0, :lo12:.Ld7_s_X
    bl   .Ld7_var_id
    adrp x9, d7_tx
    add  x9, x9, :lo12:d7_tx
    str  w0, [x9]
    adrp x9, d7_nv
    add  x9, x9, :lo12:d7_nv
    ldr  w20, [x9]
    /* allocate nl*nv doubles */
    mul  x0, x21, x20
    lsl  x0, x0, #3
    bl   rt_alloc
    mov  x23, x0               /* amat */
    /* zero sxv/syv/xc/yc */
    adrp x0, d7_sxv
    add  x0, x0, :lo12:d7_sxv
    lsl  x1, x21, #3
    bl   rt_memzero
    adrp x0, d7_syv
    add  x0, x0, :lo12:d7_syv
    lsl  x1, x21, #3
    bl   rt_memzero
    adrp x0, d7_xc
    add  x0, x0, :lo12:d7_xc
    lsl  x1, x20, #3
    bl   rt_memzero
    adrp x0, d7_yc
    add  x0, x0, :lo12:d7_yc
    lsl  x1, x20, #3
    bl   rt_memzero
    adrp x0, d7_pcol
    add  x0, x0, :lo12:d7_pcol
    mov  x1, #16384
    bl   rt_memzero
    /* fill matrix rows */
    mov  x22, #0
.Ld7_p2_fill:
    cmp  x22, x21
    b.hs .Ld7_p2_fill_done
    adrp x9, d7_ltype
    add  x9, x9, :lo12:d7_ltype
    ldr  w9, [x9, x22, lsl #2]
    mov  x24, x22
    mov  x25, x20
    mul  x26, x24, x25
    lsl  x26, x26, #3
    add  x26, x23, x26         /* row base */
    cmp  w9, #1
    b.eq .Ld7_p2_f_at
    cmp  w9, #2
    b.eq .Ld7_p2_f_from
    /* between: amat[i,out]=2, amat[i,pa]=-1, amat[i,pb]=-1 */
    adrp x0, d7_lname
    add  x0, x0, :lo12:d7_lname
    add  x0, x0, x22, lsl #5
    bl   .Ld7_var_id
    sub  x0, x0, #1
    adrp x9, .Ld7_c_two
    add  x9, x9, :lo12:.Ld7_c_two
    ldr  d0, [x9]
    str  d0, [x26, x0, lsl #3]
    adrp x27, d7_o1
    add  x27, x27, :lo12:d7_o1
    add  x27, x27, x22, lsl #5
    mov  x0, x27
    bl   .Ld7_var_id
    sub  x0, x0, #1
    adrp x9, .Ld7_c_one
    add  x9, x9, :lo12:.Ld7_c_one
    ldr  d0, [x9]
    fneg d0, d0
    str  d0, [x26, x0, lsl #3]
    adrp x27, d7_o2
    add  x27, x27, :lo12:d7_o2
    add  x27, x27, x22, lsl #5
    mov  x0, x27
    bl   .Ld7_var_id
    sub  x0, x0, #1
    adrp x9, .Ld7_c_one
    add  x9, x9, :lo12:.Ld7_c_one
    ldr  d0, [x9]
    fneg d0, d0
    str  d0, [x26, x0, lsl #3]
    adrp x9, d7_a1
    add  x9, x9, :lo12:d7_a1
    str  xzr, [x9, x22, lsl #3]
    adrp x9, d7_a2
    add  x9, x9, :lo12:d7_a2
    str  xzr, [x9, x22, lsl #3]
    b    .Ld7_p2_fnext
.Ld7_p2_f_at:
    adrp x0, d7_lname
    add  x0, x0, :lo12:d7_lname
    add  x0, x0, x22, lsl #5
    bl   .Ld7_var_id
    sub  x0, x0, #1
    adrp x9, .Ld7_c_one
    add  x9, x9, :lo12:.Ld7_c_one
    ldr  d0, [x9]
    str  d0, [x26, x0, lsl #3]
    adrp x9, d7_a1
    add  x9, x9, :lo12:d7_a1
    ldr  d0, [x9, x22, lsl #3]
    adrp x9, d7_sxv
    add  x9, x9, :lo12:d7_sxv
    str  d0, [x9, x22, lsl #3]
    adrp x9, d7_a2
    add  x9, x9, :lo12:d7_a2
    ldr  d0, [x9, x22, lsl #3]
    adrp x9, d7_syv
    add  x9, x9, :lo12:d7_syv
    str  d0, [x9, x22, lsl #3]
    b    .Ld7_p2_fnext
.Ld7_p2_f_from:
    adrp x0, d7_lname
    add  x0, x0, :lo12:d7_lname
    add  x0, x0, x22, lsl #5
    bl   .Ld7_var_id
    sub  x0, x0, #1
    adrp x9, .Ld7_c_one
    add  x9, x9, :lo12:.Ld7_c_one
    ldr  d0, [x9]
    str  d0, [x26, x0, lsl #3]
    adrp x27, d7_o1
    add  x27, x27, :lo12:d7_o1
    add  x27, x27, x22, lsl #5
    mov  x0, x27
    bl   .Ld7_var_id
    sub  x0, x0, #1
    adrp x9, .Ld7_c_one
    add  x9, x9, :lo12:.Ld7_c_one
    ldr  d0, [x9]
    fneg d0, d0
    str  d0, [x26, x0, lsl #3]
    adrp x9, d7_a1
    add  x9, x9, :lo12:d7_a1
    ldr  d0, [x9, x22, lsl #3]
    adrp x9, d7_sxv
    add  x9, x9, :lo12:d7_sxv
    str  d0, [x9, x22, lsl #3]
    adrp x9, d7_a2
    add  x9, x9, :lo12:d7_a2
    ldr  d0, [x9, x22, lsl #3]
    adrp x9, d7_syv
    add  x9, x9, :lo12:d7_syv
    str  d0, [x9, x22, lsl #3]
.Ld7_p2_fnext:
    add  x22, x22, #1
    b    .Ld7_p2_fill
.Ld7_p2_fill_done:
    /* Gaussian elimination, partial pivoting.  x27 = prow. */
    mov  x27, #0
    mov  x24, #0               /* column c (0-based) */
.Ld7_p2_col_loop:
    cmp  x24, x20
    b.hs .Ld7_p2_col_done
    mov  x25, #-1              /* best row */
    fmov d9, xzr              /* best_abs */
    mov  x26, x27              /* r0 = prow */
.Ld7_p2_scan:
    cmp  x26, x21
    b.hs .Ld7_p2_scan_done
    mul  x9, x26, x20
    add  x9, x9, x24
    lsl  x9, x9, #3
    add  x9, x23, x9
    ldr  d0, [x9]
    fabs d0, d0
    fcmp d0, d9
    b.le .Ld7_p2_scan_next
    fmov d9, d0
    mov  x25, x26
.Ld7_p2_scan_next:
    add  x26, x26, #1
    b    .Ld7_p2_scan
.Ld7_p2_scan_done:
    adrp x9, .Ld7_c_eps12
    add  x9, x9, :lo12:.Ld7_c_eps12
    ldr  d1, [x9]
    fcmp d9, d1
    b.le .Ld7_p2_col_next
    /* swap rows if best != prow */
    cmp  x25, x27
    b.eq .Ld7_p2_no_swap
    mov  x9, #0
.Ld7_p2_swap:
    cmp  x9, x20
    b.hs .Ld7_p2_swap_done
    mul  x10, x25, x20
    add  x10, x10, x9
    lsl  x10, x10, #3
    add  x10, x23, x10
    mul  x11, x27, x20
    add  x11, x11, x9
    lsl  x11, x11, #3
    add  x11, x23, x11
    ldr  d0, [x10]
    ldr  d1, [x11]
    str  d1, [x10]
    str  d0, [x11]
    add  x9, x9, #1
    b    .Ld7_p2_swap
.Ld7_p2_swap_done:
    adrp x10, d7_sxv
    add  x10, x10, :lo12:d7_sxv
    ldr  d0, [x10, x25, lsl #3]
    ldr  d1, [x10, x27, lsl #3]
    str  d1, [x10, x25, lsl #3]
    str  d0, [x10, x27, lsl #3]
    adrp x10, d7_syv
    add  x10, x10, :lo12:d7_syv
    ldr  d0, [x10, x25, lsl #3]
    ldr  d1, [x10, x27, lsl #3]
    str  d1, [x10, x25, lsl #3]
    str  d0, [x10, x27, lsl #3]
.Ld7_p2_no_swap:
    adrp x9, d7_pcol
    add  x9, x9, :lo12:d7_pcol
    str  w24, [x9, x27, lsl #2]
    mov  x26, x27              /* piv = old prow */
    add  x27, x27, #1
    add  x25, x26, #1          /* r0 = piv+1 */
.Ld7_p2_elim_row:
    cmp  x25, x21
    b.hs .Ld7_p2_col_next
    mul  x9, x25, x20
    add  x9, x9, x24
    lsl  x9, x9, #3
    add  x9, x23, x9
    ldr  d0, [x9]              /* amat[r0,c] */
    mul  x10, x26, x20
    add  x10, x10, x24
    lsl  x10, x10, #3
    add  x10, x23, x10
    ldr  d1, [x10]             /* pivot */
    fdiv d0, d0, d1            /* fac */
    fabs d2, d0
    fmov d1, xzr
    fcmp d2, d1
    b.le .Ld7_p2_elim_next
    mov  x9, #0
.Ld7_p2_elim_col:
    cmp  x9, x20
    b.hs .Ld7_p2_elim_col_done
    mul  x10, x25, x20
    add  x10, x10, x9
    lsl  x10, x10, #3
    add  x10, x23, x10
    mul  x11, x26, x20
    add  x11, x11, x9
    lsl  x11, x11, #3
    add  x11, x23, x11
    ldr  d1, [x10]
    ldr  d2, [x11]
    fmul d2, d0, d2
    fsub d1, d1, d2
    str  d1, [x10]
    add  x9, x9, #1
    b    .Ld7_p2_elim_col
.Ld7_p2_elim_col_done:
    adrp x10, d7_sxv
    add  x10, x10, :lo12:d7_sxv
    ldr  d1, [x10, x25, lsl #3]
    ldr  d2, [x10, x26, lsl #3]
    fmul d2, d0, d2
    fsub d1, d1, d2
    str  d1, [x10, x25, lsl #3]
    adrp x10, d7_syv
    add  x10, x10, :lo12:d7_syv
    ldr  d1, [x10, x25, lsl #3]
    ldr  d2, [x10, x26, lsl #3]
    fmul d2, d0, d2
    fsub d1, d1, d2
    str  d1, [x10, x25, lsl #3]
.Ld7_p2_elim_next:
    add  x25, x25, #1
    b    .Ld7_p2_elim_row
.Ld7_p2_col_next:
    add  x24, x24, #1
    b    .Ld7_p2_col_loop
.Ld7_p2_col_done:
    /* back substitution */
    cbz  x27, .Ld7_p2_back_done
    sub  x24, x27, #1
.Ld7_p2_back_loop:
    adrp x9, d7_pcol
    add  x9, x9, :lo12:d7_pcol
    ldr  w25, [x9, x24, lsl #2]   /* col */
    adrp x9, d7_sxv
    add  x9, x9, :lo12:d7_sxv
    ldr  d0, [x9, x24, lsl #3]
    adrp x9, d7_syv
    add  x9, x9, :lo12:d7_syv
    ldr  d1, [x9, x24, lsl #3]
    add  x26, x25, #1
.Ld7_p2_back_j:
    cmp  x26, x20
    b.hs .Ld7_p2_back_jdone
    mul  x9, x24, x20
    add  x9, x9, x26
    lsl  x9, x9, #3
    add  x9, x23, x9
    ldr  d2, [x9]
    adrp x10, d7_xc
    add  x10, x10, :lo12:d7_xc
    ldr  d3, [x10, x26, lsl #3]
    fmul d4, d2, d3
    fsub d0, d0, d4
    adrp x10, d7_yc
    add  x10, x10, :lo12:d7_yc
    ldr  d3, [x10, x26, lsl #3]
    fmul d4, d2, d3
    fsub d1, d1, d4
    add  x26, x26, #1
    b    .Ld7_p2_back_j
.Ld7_p2_back_jdone:
    mul  x9, x24, x20
    add  x9, x9, x25
    lsl  x9, x9, #3
    add  x9, x23, x9
    ldr  d2, [x9]
    fdiv d0, d0, d2
    fdiv d1, d1, d2
    adrp x10, d7_xc
    add  x10, x10, :lo12:d7_xc
    str  d0, [x10, x25, lsl #3]
    adrp x10, d7_yc
    add  x10, x10, :lo12:d7_yc
    str  d1, [x10, x25, lsl #3]
    cbz  x24, .Ld7_p2_back_done
    sub  x24, x24, #1
    b    .Ld7_p2_back_loop
.Ld7_p2_back_done:
    /* residual check over every rule */
    mov  x22, #0
.Ld7_p2_res:
    cmp  x22, x21
    b.hs .Ld7_p2_res_done
    adrp x9, d7_ltype
    add  x9, x9, :lo12:d7_ltype
    ldr  w9, [x9, x22, lsl #2]
    cmp  w9, #1
    b.eq .Ld7_p2_r_at
    cmp  w9, #2
    b.eq .Ld7_p2_r_from
    /* between */
    adrp x0, d7_lname
    add  x0, x0, :lo12:d7_lname
    add  x0, x0, x22, lsl #5
    bl   .Ld7_var_id
    sub  x23, x0, #1
    adrp x27, d7_o1
    add  x27, x27, :lo12:d7_o1
    add  x27, x27, x22, lsl #5
    mov  x0, x27
    bl   .Ld7_var_id
    sub  x24, x0, #1
    adrp x27, d7_o2
    add  x27, x27, :lo12:d7_o2
    add  x27, x27, x22, lsl #5
    mov  x0, x27
    bl   .Ld7_var_id
    sub  x25, x0, #1
    adrp x10, d7_xc
    add  x10, x10, :lo12:d7_xc
    ldr  d0, [x10, x23, lsl #3]
    fmov d2, #2.0
    fmul d0, d0, d2
    ldr  d2, [x10, x24, lsl #3]
    fsub d0, d0, d2
    ldr  d2, [x10, x25, lsl #3]
    fsub d0, d0, d2
    adrp x10, d7_yc
    add  x10, x10, :lo12:d7_yc
    ldr  d1, [x10, x23, lsl #3]
    fmov d2, #2.0
    fmul d1, d1, d2
    ldr  d2, [x10, x24, lsl #3]
    fsub d1, d1, d2
    ldr  d2, [x10, x25, lsl #3]
    fsub d1, d1, d2
    adrp x9, .Ld7_c_eps4
    add  x9, x9, :lo12:.Ld7_c_eps4
    ldr  d4, [x9]
    fabs d0, d0
    fcmp d0, d4
    b.gt .Ld7_p2_res3_fail
    fabs d1, d1
    fcmp d1, d4
    b.gt .Ld7_p2_res3_fail
    b    .Ld7_p2_rnext
.Ld7_p2_r_at:
    adrp x0, d7_lname
    add  x0, x0, :lo12:d7_lname
    add  x0, x0, x22, lsl #5
    bl   .Ld7_var_id
    sub  x23, x0, #1
    adrp x10, d7_xc
    add  x10, x10, :lo12:d7_xc
    ldr  d0, [x10, x23, lsl #3]
    adrp x10, d7_yc
    add  x10, x10, :lo12:d7_yc
    ldr  d1, [x10, x23, lsl #3]
    adrp x9, d7_a1
    add  x9, x9, :lo12:d7_a1
    ldr  d2, [x9, x22, lsl #3]
    adrp x9, d7_a2
    add  x9, x9, :lo12:d7_a2
    ldr  d3, [x9, x22, lsl #3]
    fsub d0, d0, d2
    fsub d2, d1, d3
    adrp x9, .Ld7_c_eps4
    add  x9, x9, :lo12:.Ld7_c_eps4
    ldr  d4, [x9]
    fabs d0, d0
    fcmp d0, d4
    b.gt .Ld7_p2_res1_fail
    fabs d2, d2
    fcmp d2, d4
    b.gt .Ld7_p2_res1_fail
    b    .Ld7_p2_rnext
.Ld7_p2_r_from:
    adrp x0, d7_lname
    add  x0, x0, :lo12:d7_lname
    add  x0, x0, x22, lsl #5
    bl   .Ld7_var_id
    sub  x23, x0, #1
    adrp x27, d7_o1
    add  x27, x27, :lo12:d7_o1
    add  x27, x27, x22, lsl #5
    mov  x0, x27
    bl   .Ld7_var_id
    sub  x24, x0, #1
    adrp x10, d7_xc
    add  x10, x10, :lo12:d7_xc
    ldr  d0, [x10, x23, lsl #3]
    ldr  d2, [x10, x24, lsl #3]
    fsub d0, d0, d2
    adrp x10, d7_yc
    add  x10, x10, :lo12:d7_yc
    ldr  d1, [x10, x23, lsl #3]
    ldr  d2, [x10, x24, lsl #3]
    fsub d1, d1, d2
    adrp x9, d7_a1
    add  x9, x9, :lo12:d7_a1
    ldr  d2, [x9, x22, lsl #3]
    adrp x9, d7_a2
    add  x9, x9, :lo12:d7_a2
    ldr  d3, [x9, x22, lsl #3]
    fsub d0, d0, d2
    fsub d1, d1, d3
    adrp x9, .Ld7_c_eps4
    add  x9, x9, :lo12:.Ld7_c_eps4
    ldr  d4, [x9]
    fabs d0, d0
    fcmp d0, d4
    b.gt .Ld7_p2_res2_fail
    fabs d1, d1
    fcmp d1, d4
    b.gt .Ld7_p2_res2_fail
.Ld7_p2_rnext:
    add  x22, x22, #1
    b    .Ld7_p2_res
.Ld7_p2_res_done:
    /* read X coordinates */
    adrp x9, d7_tx
    add  x9, x9, :lo12:d7_tx
    ldr  w9, [x9]
    sub  x26, x9, #1
    adrp x10, d7_xc
    add  x10, x10, :lo12:d7_xc
    ldr  d0, [x10, x26, lsl #3]
    adrp x10, d7_yc
    add  x10, x10, :lo12:d7_yc
    ldr  d1, [x10, x26, lsl #3]
    adrp x9, .Ld7_c_half
    add  x9, x9, :lo12:.Ld7_c_half
    ldr  d2, [x9]
    fadd d3, d0, d2
    frintm d3, d3
    fcvtzs x24, d3
    fadd d3, d1, d2
    frintm d3, d3
    fcvtzs x25, d3
    adrp x9, .Ld7_c_eps4
    add  x9, x9, :lo12:.Ld7_c_eps4
    ldr  d4, [x9]
    scvtf d3, x24
    fsub d3, d0, d3
    fabs d3, d3
    fcmp d3, d4
    b.gt .Ld7_p2_fx_fail
    scvtf d3, x25
    fsub d3, d1, d3
    fabs d3, d3
    fcmp d3, d4
    b.gt .Ld7_p2_fx_fail
    bl   rt_reset
    mov  x0, x24
    bl   rt_emit_i64
    mov  x0, #','
    bl   rt_emit_char
    mov  x0, x25
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldp  x27, x28, [sp, #80]
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #128
    ret
.Ld7_p2_res1_fail:
    adrp x0, .Ld7_msg_res1
    add  x0, x0, :lo12:.Ld7_msg_res1
    bl   rt_err_cstr
    mov  x0, #20
    mov  x8, #93
    svc  #0
.Ld7_p2_res2_fail:
    adrp x0, .Ld7_msg_res2
    add  x0, x0, :lo12:.Ld7_msg_res2
    bl   rt_err_cstr
    mov  x0, #21
    mov  x8, #93
    svc  #0
.Ld7_p2_res3_fail:
    adrp x0, .Ld7_msg_res3
    add  x0, x0, :lo12:.Ld7_msg_res3
    bl   rt_err_cstr
    mov  x0, #22
    mov  x8, #93
    svc  #0
.Ld7_p2_fx_fail:
    adrp x0, .Ld7_msg_fx
    add  x0, x0, :lo12:.Ld7_msg_fx
    bl   rt_err_cstr
    mov  x0, #19
    mov  x8, #93
    svc  #0

.section .note.GNU-stack,"",%progbits
