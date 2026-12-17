/* day9.s — Peaceful Parlor.
   Part 1 deduces the damaged traces using the local connection rules:
   a trace must be supported by its neighbours and a neighbour that can
   only point back forces this tile to point at it.  Part 2 adds one
   global rule: a tile attached to an end of a decided chain must not
   connect to the far end of that same chain.

   Teaching focus: representing a small set of six candidates as a
   6-bit bitmask in one byte, using `rbit`+`clz` as a bit-index finder,
   and translating the iterative fixed-point deduction faithfully with
   explicit bounds checks on every neighbour lookup. */

.section .rodata
.align 2
/* Direction d ∈ {1,2,3,4} = U,D,L,R, index d-1. */
d9_delta_tbl:
    .byte 0xff, 1, 0, 0       /* dr: U=-1 D=+1 L=0  R=0  */
    .byte 0, 0, 0xff, 1       /* dc: U=0  D=0  L=-1 R=+1 */

/* Direction bitmask per shape, indexed by shape index-1:
   |={U,D}=0011  -={L,R}=1100  F={D,R}=1010
   7={D,L}=0110  L={U,R}=1001  J={U,L}=0101 */
d9_dmask_tbl:
    .byte 3, 12, 10, 6, 9, 5

/* Which shapes can connect in direction d (indexed directly by d=1..4). */
d9_sfd_tbl:
    .byte 0, 49, 13, 42, 22  /* bit masks over shapes 1..6 */

/* Shape base costs, indexed by shape index-1. */
d9_base_tbl:
    .byte 2, 3, 5, 7, 11, 13

d9_msg_board:  .asciz "day 9: no board parsed"
d9_msg_tile:   .asciz "day 9: bad tile"

.section .bss
.align 3
d9_rows: .skip 8
d9_cols: .skip 8
d9_er:   .skip 8
d9_ec:   .skip 8
.align 4
d9_g:    .skip 262144         /* 512 × 512 board bytes            */
d9_cand: .skip 262144         /* 512 × 512 candidate bitmasks     */

.section .text

/* ------------------------------------------------------------------ */
/* .Ld9_chain(sr, sc, backdir) -> x0 = found (1/0)
   Walks a chain of single-candidate tiles until it hits a tile with
   two or more live candidates.  On success writes d9_er/d9_ec.
   Reads rows/cols from bss; clobbers only caller-saved registers. */
.Ld9_chain:
    mov  w3, w0                /* r = sr */
    mov  w4, w1                /* c = sc */
    mov  w5, w2                /* back = backdir */
    mov  w6, #0                /* steps */
    adrp x9, d9_rows
    add  x9, x9, :lo12:d9_rows
    ldr  w8, [x9]              /* rows */
    adrp x9, d9_cols
    add  x9, x9, :lo12:d9_cols
    ldr  w9, [x9]              /* cols */
.Ld9_chain_loop:
    /* mask = cand[r*512 + c] */
    lsl  w11, w3, #9
    add  w11, w11, w4
    uxtw x11, w11
    adrp x10, d9_cand
    add  x10, x10, :lo12:d9_cand
    add  x10, x10, x11
    ldrb w12, [x10]
    cbz  w12, .Ld9_chain_nf    /* live = 0: stop, not found */

    /* live == 1 iff mask has exactly one bit. */
    sub  w13, w12, #1
    tst  w12, w13
    b.ne .Ld9_chain_found      /* live >= 2: er,ec = r,c; found */

    /* only shape index = ctz(mask) + 1 */
    rbit w13, w12
    clz  w13, w13
    add  w13, w13, #1
    /* dmask of the only shape */
    sub  w14, w13, #1
    uxtw x14, w14
    adrp x10, d9_dmask_tbl
    add  x10, x10, :lo12:d9_dmask_tbl
    ldrb w14, [x10, x14]
    /* must connect back in direction back */
    sub  w15, w5, #1
    mov  w0, #1
    lsl  w0, w0, w15
    tst  w14, w0
    b.eq .Ld9_chain_nf
    /* the other direction of the shape */
    bic  w14, w14, w0
    rbit w14, w14
    clz  w14, w14
    add  w14, w14, #1          /* d */

    /* delta for d */
    adrp x10, d9_delta_tbl
    add  x10, x10, :lo12:d9_delta_tbl
    sub w15, w14, #1
    ldrsb w0, [x10, x15]       /* dr */
    add  x10, x10, #4
    ldrsb w1, [x10, x15]       /* dc */
    add  w0, w3, w0            /* rr */
    add  w1, w4, w1            /* cc */
    add  w6, w6, #1            /* steps++ */
    /* bounds check */
    cmp  w0, #0
    b.lt .Ld9_chain_nf
    cmp  w0, w8
    b.ge .Ld9_chain_nf
    cmp  w1, #0
    b.lt .Ld9_chain_nf
    cmp  w1, w9
    b.ge .Ld9_chain_nf
    /* neighbour mask */
    lsl  w11, w0, #9
    add  w11, w11, w1
    uxtw x11, w11
    adrp x10, d9_cand
    add  x10, x10, :lo12:d9_cand
    add  x10, x10, x11
    ldrb w12, [x10]
    cbz  w12, .Ld9_chain_nf    /* obstruction */
    /* advance */
    mov  w3, w0
    mov  w4, w1
    /* back = rev(d) = ((d-1) ^ 1) + 1 */
    sub  w13, w14, #1
    eor  w13, w13, #1
    add  w5, w13, #1
    /* stop if steps >= rows * cols */
    mul  w13, w8, w9
    cmp  w6, w13
    b.hs .Ld9_chain_nf
    b    .Ld9_chain_loop
.Ld9_chain_found:
    adrp x9, d9_er
    add  x9, x9, :lo12:d9_er
    str  w3, [x9]
    adrp x9, d9_ec
    add  x9, x9, :lo12:d9_ec
    str  w4, [x9]
    mov  x0, #1
    ret
.Ld9_chain_nf:
    mov  x0, #0
    ret

/* ------------------------------------------------------------------ */
/* .Ld9_infer(subloop) — propagate candidate eliminations to a fixed
   point.  Candidate sets are one byte per tile: bit k means shape k+1
   is still possible. */
.Ld9_infer:
    stp  x29, x30, [sp, #-96]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    mov  w27, w0               /* subloop flag */
    adrp x9, d9_rows
    add  x9, x9, :lo12:d9_rows
    ldr  x20, [x9]             /* rows */
    adrp x9, d9_cols
    add  x9, x9, :lo12:d9_cols
    ldr  x21, [x9]             /* cols */

    mov  w19, #1               /* changed = true */
.Ld9_inf_outer:
    cbz  w19, .Ld9_inf_done
    mov  w19, #0               /* changed = false */
    mov  x22, #0               /* r */
.Ld9_inf_r:
    cmp  x22, x20
    b.hs .Ld9_inf_scan_done
    mov  x23, #0               /* c */
.Ld9_inf_c:
    cmp  x23, x21
    b.hs .Ld9_inf_next_row
    lsl  x9, x22, #9
    add  x9, x9, x23
    adrp x10, d9_cand
    add  x10, x10, :lo12:d9_cand
    add  x24, x10, x9          /* cell pointer */
    ldrb w25, [x24]            /* cell candidate mask */
    cbz  w25, .Ld9_inf_next_c  /* anyc == 0 */

    /* forb mask: directions forbidden by the chain rule */
    mov  w26, #0
    cbz  w27, .Ld9_inf_no_subloop
    mov  x28, #1               /* o4 = 1..4 */
.Ld9_inf_o4:
    cmp  x28, #4
    b.hi .Ld9_inf_forb_done
    adrp x9, d9_delta_tbl
    add  x9, x9, :lo12:d9_delta_tbl
    sub  x10, x28, #1
    ldrsb w0, [x9, x10]        /* dr(o4) */
    add  x12, x9, #4
    ldrsb w1, [x12, x10]       /* dc(o4) */
    add  w0, w22, w0           /* nr */
    add  w1, w23, w1           /* nc */
    /* bounds */
    cmp  w0, #0
    b.lt .Ld9_inf_o4_next
    cmp  w0, w20
    b.ge .Ld9_inf_o4_next
    cmp  w1, #0
    b.lt .Ld9_inf_o4_next
    cmp  w1, w21
    b.ge .Ld9_inf_o4_next
    /* neighbour mask */
    lsl  w9, w0, #9
    add  w9, w9, w1
    uxtw x9, w9
    adrp x10, d9_cand
    add  x10, x10, :lo12:d9_cand
    add  x10, x10, x9
    ldrb w2, [x10]
    cbz  w2, .Ld9_inf_o4_next
    /* live == 1 */
    sub  w3, w2, #1
    tst  w2, w3
    b.ne .Ld9_inf_o4_next
    /* only shape */
    rbit w4, w2
    clz  w4, w4
    add  w4, w4, #1
    /* rd = rev(o4) */
    sub  w9, w28, #1
    eor  w9, w9, #1
    add  w9, w9, #1
    /* dirset(only, rd) */
    adrp x10, d9_dmask_tbl
    add  x10, x10, :lo12:d9_dmask_tbl
    sub  w5, w4, #1
    uxtw x5, w5
    ldrb w5, [x10, x5]
    sub  w6, w9, #1
    lsr  w5, w5, w6
    and  w5, w5, #1
    cbz  w5, .Ld9_inf_o4_next
    /* chain_end(nr, nc, rd) */
    mov  w2, w9
    bl   .Ld9_chain
    cbz  x0, .Ld9_inf_o4_next
    /* found: er/ec */
    adrp x9, d9_er
    add  x9, x9, :lo12:d9_er
    ldr  w9, [x9]              /* er */
    adrp x10, d9_ec
    add  x10, x10, :lo12:d9_ec
    ldr  w10, [x10]            /* ec */
    /* for d=1..4 if (r,c)+delta(d) == (er,ec) set forb bit */
    mov  x11, #1
.Ld9_inf_cmpd:
    cmp  x11, #4
    b.hi .Ld9_inf_o4_next
    adrp x12, d9_delta_tbl
    add  x12, x12, :lo12:d9_delta_tbl
    sub  x13, x11, #1
    ldrsb w0, [x12, x13]
    add  x14, x12, #4
    ldrsb w1, [x14, x13]
    add  w0, w22, w0
    add  w1, w23, w1
    cmp  w0, w9
    b.ne .Ld9_inf_cmpd_next
    cmp  w1, w10
    b.ne .Ld9_inf_cmpd_next
    mov  w12, #1
    sub  w13, w11, #1
    lsl  w12, w12, w13
    orr  w26, w26, w12
.Ld9_inf_cmpd_next:
    add  x11, x11, #1
    b    .Ld9_inf_cmpd
.Ld9_inf_o4_next:
    add  x28, x28, #1
    b    .Ld9_inf_o4
.Ld9_inf_forb_done:
    /* fall through */
.Ld9_inf_no_subloop:
    /* iterate candidate shapes k = 0..5 (shape = k+1) */
    mov  x28, #0
.Ld9_inf_shape:
    cmp  x28, #6
    b.hs .Ld9_inf_next_c
    /* is bit k set in cell mask? */
    mov  w9, #1
    lsl  w9, w9, w28
    tst  w25, w9
    b.eq .Ld9_inf_shape_next
    /* shape direction mask */
    adrp x10, d9_dmask_tbl
    add  x10, x10, :lo12:d9_dmask_tbl
    ldrb w13, [x10, x28]       /* dir mask of shape */

    /* Rule 1: every direction of the shape must land on a
       non-obstruction whose survivors include a shape facing back. */
    mov  x11, #1               /* d = 1..4 */
.Ld9_inf_r1:
    cmp  x11, #4
    b.hi .Ld9_inf_r2_start
    sub  w10, w11, #1
    mov  w9, #1
    lsl  w9, w9, w10
    tst  w13, w9
    b.eq .Ld9_inf_r1_next
    /* neighbour coordinate */
    adrp x9, d9_delta_tbl
    add  x9, x9, :lo12:d9_delta_tbl
    ldrsb w0, [x9, x10]
    add  x12, x9, #4
    ldrsb w1, [x12, x10]
    add  w0, w22, w0           /* rr */
    add  w1, w23, w1           /* cc */
    cmp  w0, #0
    b.lt .Ld9_inf_shape_invalid
    cmp  w0, w20
    b.ge .Ld9_inf_shape_invalid
    cmp  w1, #0
    b.lt .Ld9_inf_shape_invalid
    cmp  w1, w21
    b.ge .Ld9_inf_shape_invalid
    lsl  w9, w0, #9
    add  w9, w9, w1
    uxtw x9, w9
    adrp x10, d9_cand
    add  x10, x10, :lo12:d9_cand
    add  x10, x10, x9
    ldrb w2, [x10]             /* neighbour mask */
    cbz  w2, .Ld9_inf_shape_invalid
    /* rd = rev(d) */
    sub  w9, w11, #1
    eor  w9, w9, #1
    add  w9, w9, #1
    adrp x10, d9_sfd_tbl
    add  x10, x10, :lo12:d9_sfd_tbl
    ldrb w10, [x10, x9]        /* shapes connecting rd */
    tst  w2, w10
    b.eq .Ld9_inf_shape_invalid
.Ld9_inf_r1_next:
    add  x11, x11, #1
    b    .Ld9_inf_r1

    /* Rule 2: if every surviving candidate of a neighbour faces this
       tile, this shape must face that neighbour in turn. */
.Ld9_inf_r2_start:
    mov  x11, #1               /* adir = 1..4 */
.Ld9_inf_r2:
    cmp  x11, #4
    b.hi .Ld9_inf_r3
    sub  w10, w11, #1
    adrp x9, d9_delta_tbl
    add  x9, x9, :lo12:d9_delta_tbl
    ldrsb w0, [x9, x10]
    add  x12, x9, #4
    ldrsb w1, [x12, x10]
    add  w0, w22, w0           /* rr */
    add  w1, w23, w1           /* cc */
    cmp  w0, #0
    b.lt .Ld9_inf_r2_next
    cmp  w0, w20
    b.ge .Ld9_inf_r2_next
    cmp  w1, #0
    b.lt .Ld9_inf_r2_next
    cmp  w1, w21
    b.ge .Ld9_inf_r2_next
    lsl  w9, w0, #9
    add  w9, w9, w1
    uxtw x9, w9
    adrp x10, d9_cand
    add  x10, x10, :lo12:d9_cand
    add  x10, x10, x9
    ldrb w2, [x10]             /* neighbour mask */
    cbz  w2, .Ld9_inf_r2_next
    /* rd = rev(adir) */
    sub  w9, w11, #1
    eor  w9, w9, #1
    add  w9, w9, #1
    adrp x10, d9_sfd_tbl
    add  x10, x10, :lo12:d9_sfd_tbl
    ldrb w10, [x10, x9]        /* shapes connecting rd */
    /* allf iff neighbour mask has no shape outside shapes for rd */
    bic  w12, w2, w10
    cbnz w12, .Ld9_inf_r2_next /* not allf */
    /* this shape must connect adir */
    sub  w10, w11, #1
    mov  w12, #1
    lsl  w12, w12, w10
    tst  w13, w12
    b.eq .Ld9_inf_shape_invalid
.Ld9_inf_r2_next:
    add  x11, x11, #1
    b    .Ld9_inf_r2

.Ld9_inf_r3:
    /* Rule 3: forbidden directions cannot be used by this shape. */
    tst  w13, w26
    b.eq .Ld9_inf_shape_next
.Ld9_inf_shape_invalid:
    /* clear candidate bit k in cell mask and record change */
    mov  w9, #1
    lsl  w9, w9, w28
    bic  w25, w25, w9
    strb w25, [x24]
    mov  w19, #1
.Ld9_inf_shape_next:
    add  x28, x28, #1
    b    .Ld9_inf_shape

.Ld9_inf_next_c:
    add  x23, x23, #1
    b    .Ld9_inf_c
.Ld9_inf_next_row:
    add  x22, x22, #1
    b    .Ld9_inf_r
.Ld9_inf_scan_done:
    b    .Ld9_inf_outer
.Ld9_inf_done:
    ldp  x27, x28, [sp, #80]
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #96
    ret

/* ------------------------------------------------------------------ */
/* Shared solve body: x0 = raw ptr, x1 = len, x2 = subloop flag. */
.Ld9_solve:
    stp  x29, x30, [sp, #-96]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    mov  x19, x0               /* raw pointer */
    mov  x20, x1               /* raw length */
    mov  w27, w2               /* subloop */

    /* Parse grid into d9_g with 512-byte stride.  Rows/cols count the
       number of non-empty lines and the widest line. */
    mov  x21, #0               /* i = 0 */
    mov  x22, #0               /* r = 0 */
    mov  x23, #0               /* c = 0 */
    mov  x24, #0               /* rows = 0 */
    mov  x25, #0               /* cols = 0 */
.Ld9_parse_loop:
    cmp  x21, x20
    b.hs .Ld9_parse_tail
    ldrb w0, [x19, x21]
    cmp  w0, #'\n'
    b.ne .Ld9_parse_nonl
    /* end of a line */
    cbz  x23, .Ld9_parse_nl_adv
    add  x9, x22, #1           /* r + 1 */
    mov  x24, x9               /* rows = r + 1 */
    cmp  x23, x25
    b.le .Ld9_parse_nl_adv
    mov  x25, x23              /* cols = c */
.Ld9_parse_nl_adv:
    add  x22, x22, #1
    mov  x23, #0
    b    .Ld9_parse_next
.Ld9_parse_nonl:
    cmp  w0, #' '
    b.eq .Ld9_parse_skip
    cmp  w0, #'\t'
    b.eq .Ld9_parse_skip
    cmp  w0, #'\r'
    b.eq .Ld9_parse_skip
    /* if r < 512 and c < 512 store */
    cmp  x22, #512
    b.hs .Ld9_parse_inc_c
    cmp  x23, #512
    b.hs .Ld9_parse_inc_c
    lsl  x9, x22, #9
    add  x9, x9, x23
    adrp x10, d9_g
    add  x10, x10, :lo12:d9_g
    strb w0, [x10, x9]
.Ld9_parse_inc_c:
    add  x23, x23, #1
    b    .Ld9_parse_next
.Ld9_parse_skip:
    /* whitespace other than newline: skipped */
.Ld9_parse_next:
    add  x21, x21, #1
    b    .Ld9_parse_loop
.Ld9_parse_tail:
    cbz  x23, .Ld9_parse_rows_done
    add  x9, x22, #1
    cmp  x9, x24
    b.le 1f
    mov  x24, x9
1:  cmp  x23, x25
    b.le .Ld9_parse_rows_done
    mov  x25, x23
.Ld9_parse_rows_done:
    adrp x9, d9_rows
    add  x9, x9, :lo12:d9_rows
    str  x24, [x9]
    adrp x9, d9_cols
    add  x9, x9, :lo12:d9_cols
    str  x25, [x9]
    /* if rows < 1 or cols < 1 -> error exit 2 */
    cmp  x24, #1
    b.lt .Ld9_err_board
    cmp  x25, #1
    b.lt .Ld9_err_board

    /* Build initial candidate bitmasks. */
    mov  x22, #0               /* r */
.Ld9_init_r:
    cmp  x22, x24
    b.hs .Ld9_init_done
    mov  x23, #0               /* c */
.Ld9_init_c:
    cmp  x23, x25
    b.hs .Ld9_init_next_r
    lsl  x9, x22, #9
    add  x9, x9, x23
    adrp x10, d9_g
    add  x10, x10, :lo12:d9_g
    ldrb w0, [x10, x9]         /* tile char */
    mov  x11, #0               /* mask */
    cmp  w0, #'#'
    b.eq .Ld9_init_store
    cmp  w0, #'.'
    b.ne .Ld9_init_char
    mov  x11, #0x3f            /* all six candidates */
    b    .Ld9_init_store
.Ld9_init_char:
    mov  x11, #1               /* bit for shape 1..6 */
    cmp  w0, #'|'
    b.eq .Ld9_init_store
    mov  x11, #2
    cmp  w0, #'-'
    b.eq .Ld9_init_store
    mov  x11, #4
    cmp  w0, #'F'
    b.eq .Ld9_init_store
    mov  x11, #8
    cmp  w0, #'7'
    b.eq .Ld9_init_store
    mov  x11, #16
    cmp  w0, #'L'
    b.eq .Ld9_init_store
    mov  x11, #32
    cmp  w0, #'J'
    b.eq .Ld9_init_store
    b    .Ld9_err_tile
.Ld9_init_store:
    adrp x10, d9_cand
    add  x10, x10, :lo12:d9_cand
    strb w11, [x10, x9]
    add  x23, x23, #1
    b    .Ld9_init_c
.Ld9_init_next_r:
    add  x22, x22, #1
    b    .Ld9_init_r

.Ld9_init_done:
    mov  w0, w27               /* subloop */
    bl   .Ld9_infer

    /* Sum costs of tiles pinned to exactly one shape. */
    mov  x23, #0               /* total (64-bit) */
    mov  x22, #0               /* r */
.Ld9_sum_r:
    cmp  x22, x24
    b.hs .Ld9_sum_done
    mov  x21, #0               /* c */
.Ld9_sum_c:
    cmp  x21, x25
    b.hs .Ld9_sum_next_r
    lsl  x9, x22, #9
    add  x9, x9, x21
    adrp x10, d9_cand
    add  x10, x10, :lo12:d9_cand
    ldrb w0, [x10, x9]
    cbz  w0, .Ld9_sum_next_c   /* obstruction / empty */
    /* single bit? */
    sub  w1, w0, #1
    tst  w0, w1
    b.ne .Ld9_sum_next_c
    /* shape base cost from bit index */
    rbit w2, w0
    clz  w2, w2                /* k = 0..5 */
    adrp x10, d9_base_tbl
    add  x10, x10, :lo12:d9_base_tbl
    ldrb w3, [x10, x2]         /* base */
    /* pf = 1 + r + 1000*c */
    mov  x9, #1000
    mul  x9, x21, x9
    add  x9, x9, x22
    add  x9, x9, #1
    mul  x9, x9, x3
    add  x23, x23, x9
.Ld9_sum_next_c:
    add  x21, x21, #1
    b    .Ld9_sum_c
.Ld9_sum_next_r:
    add  x22, x22, #1
    b    .Ld9_sum_r
.Ld9_sum_done:
    bl   rt_reset
    mov  x0, x23
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    b    .Ld9_ret

.Ld9_err_board:
    adrp x0, d9_msg_board
    add  x0, x0, :lo12:d9_msg_board
    bl   rt_err_cstr
    mov  x0, #2
    mov  x8, #93
    svc  #0
.Ld9_err_tile:
    adrp x0, d9_msg_tile
    add  x0, x0, :lo12:d9_msg_tile
    bl   rt_err_cstr
    mov  x0, #3
    mov  x8, #93
    svc  #0
.Ld9_ret:
    ldp  x27, x28, [sp, #80]
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #96
    ret

/* solve_9_1: decode the board and run the local fixed-point deduction
   rules until every tile has a unique shape, then sum the tile costs.
   x0=raw, x1=len; returns x0 -> rt_resbuf (decimal sum). */
.global solve_9_1
.type solve_9_1, %function
solve_9_1:
    mov  x2, #0
    b    .Ld9_solve

/* solve_9_2: as part 1, but add the global chain rule (a tile attached to
   one end of a decided chain must not connect to the far end of that same
   chain) and run the extra fixed-point pass to completion.
   x0=raw, x1=len; returns x0 -> rt_resbuf (decimal sum). */
.global solve_9_2
.type solve_9_2, %function
solve_9_2:
    mov  x2, #1
    b    .Ld9_solve

.section .note.GNU-stack,"",%progbits
