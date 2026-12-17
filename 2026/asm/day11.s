/* day11.s — Sprawling Warehouse.
   Part 1 executes a tiny two-instruction machine on the accumulator.
   Part 2 works backwards: each instruction maps a set of accumulator
   values to preimages, stored as sorted merged intervals.

   Teaching focus: line/token scanning without libc, 64-bit signed
   arithmetic, and interval propagation using heap-backed pools. */

.section .rodata
.align 2
d11_s_acc: .asciz "acc"
d11_s_if:  .asciz "if"
d11_s_lt:  .asciz "<"

d11_msg_too_many: .asciz "day 11 part 2: too many instructions"
.equ d11_len_too_many, . - d11_msg_too_many - 1
d11_msg_empty:    .asciz "day 11 part 2: empty preimage set"
.equ d11_len_empty, . - d11_msg_empty - 1
d11_msg_pool:     .asciz "day 11 part 2: interval pool overflow"
.equ d11_len_pool, . - d11_msg_pool - 1
d11_msg_merge:    .asciz "day 11 part 2: interval pool overflow (merge)"
.equ d11_len_merge, . - d11_msg_merge - 1

.section .bss
.align 8
/* Last tokenized line (1-based token slots). */
d11_tw_ptr: .skip 16*8
d11_tw_len: .skip 16*8
/* Part 2 parsed program. */
d11_okind:  .skip 512*4
d11_ocond:  .skip 512*4
d11_ocmp:   .skip 512*4
d11_ox:     .skip 512*8
d11_oy:     .skip 512*8
d11_nins:   .skip 8
/* Heap pointers for interval pools. */
d11_lo_ptr:  .skip 8
d11_hi_ptr:  .skip 8
d11_wlo_ptr: .skip 8
d11_whi_ptr: .skip 8
d11_cnt:     .skip 8

.section .text

/* .Ld11_tokenize(x0 = line ptr, x1 = trimmed len) -> w0 = token count.
   Splits on single spaces, skipping runs of spaces; stores pointers and
   lengths in d11_tw_ptr/d11_tw_len at 1-based slots 1..16. */
.Ld11_tokenize:
    mov  x2, #0                  /* k */
    mov  x3, #0                  /* nt */
.Ltk_loop:
    cmp  x2, x1
    b.hs .Ltk_ret
    ldrb w6, [x0, x2]
    cmp  w6, #' '
    b.ne .Ltk_start
    add  x2, x2, #1
    b    .Ltk_loop
.Ltk_start:
    mov  x4, x2                  /* token start */
.Ltk_scan:
    cmp  x2, x1
    b.hs .Ltk_end
    ldrb w6, [x0, x2]
    cmp  w6, #' '
    b.eq .Ltk_end
    add  x2, x2, #1
    b    .Ltk_scan
.Ltk_end:
    add  x3, x3, #1
    cmp  x3, #16
    b.hi .Ltk_ret
    ldr  x7, =d11_tw_ptr
    add  x9, x0, x4
    str  x9, [x7, x3, lsl #3]
    ldr  x8, =d11_tw_len
    sub  x9, x2, x4
    str  x9, [x8, x3, lsl #3]
    b    .Ltk_loop
.Ltk_ret:
    mov  w0, w3
    ret

/* .Ld11_tok_eq(x0 = token index, x1 = ptr, x2 = len) -> w0 bool.
   Compares a token with the given bytes (used for acc / if / <). */
.Ld11_tok_eq:
    ldr  x3, =d11_tw_ptr
    ldr  x4, [x3, x0, lsl #3]
    ldr  x3, =d11_tw_len
    ldr  x5, [x3, x0, lsl #3]
    cmp  x5, x2
    b.ne .Lteq_no
    mov  x6, #0
.Lteq_cmp:
    cmp  x6, x2
    b.hs .Lteq_yes
    ldrb w7, [x4, x6]
    ldrb w8, [x1, x6]
    cmp  w7, w8
    b.ne .Lteq_no
    add  x6, x6, #1
    b    .Lteq_cmp
.Lteq_yes:
    mov  w0, #1
    ret
.Lteq_no:
    mov  w0, #0
    ret

/* .Ld11_parse_tok(x0 = token index) -> x0 signed parse of token */
.Ld11_parse_tok:
    mov  x2, x0
    ldr  x3, =d11_tw_ptr
    ldr  x0, [x3, x2, lsl #3]
    ldr  x3, =d11_tw_len
    ldr  x1, [x3, x2, lsl #3]
    b    rt_parse_i64

/* .Ld11_run(x0 = acc, x1 = nt) -> x0 = new acc. */
.Ld11_run:
    stp  x29, x30, [sp, #-64]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    mov  x19, x0                 /* acc */
    mov  x20, x1                 /* nt */
    /* Determine plus vs minus: tw[3] == "acc". */
    ldr  x9, =d11_tw_ptr
    ldr  x10, [x9, #24]          /* tw_ptr[3] */
    ldr  x9, =d11_tw_len
    ldr  x11, [x9, #24]          /* len[3] */
    cmp  x11, #3
    b.ne .Lrun_minus
    ldrb w12, [x10]
    cmp  w12, #'a'
    b.ne .Lrun_minus
    ldrb w12, [x10, #1]
    cmp  w12, #'c'
    b.ne .Lrun_minus
    ldrb w12, [x10, #2]
    cmp  w12, #'c'
    b.ne .Lrun_minus
    mov  x24, #1                 /* is_plus */
    /* X = tw[5] */
    ldr  x9, =d11_tw_ptr
    ldr  x0, [x9, #40]           /* slot 5 * 8 */
    ldr  x9, =d11_tw_len
    ldr  x1, [x9, #40]
    bl   rt_parse_i64
    mov  x21, x0                 /* X */
    b    .Lrun_cond
.Lrun_minus:
    mov  x24, #0                 /* is_plus = false */
    mov  x0, x10
    mov  x1, x11
    bl   rt_parse_i64
    mov  x21, x0                 /* X = tw[3] */
.Lrun_cond:
    /* Check nt >= 9 and tw[6] == "if". */
    cmp  x20, #9
    b.lt .Lrun_apply
    mov  x0, #6
    ldr  x1, =d11_s_if
    mov  x2, #2
    bl   .Ld11_tok_eq
    cbz  w0, .Lrun_apply
    /* Comparator tw[8] == "<" => 1 else 2. */
    mov  x0, #8
    ldr  x1, =d11_s_lt
    mov  x2, #1
    bl   .Ld11_tok_eq
    mov  x22, #1
    cbnz w0, .Lrun_cmp_done
    mov  x22, #2
.Lrun_cmp_done:
    /* Y = parse(tw[9]) */
    ldr  x9, =d11_tw_ptr
    ldr  x0, [x9, #72]           /* slot 9 * 8 */
    ldr  x9, =d11_tw_len
    ldr  x1, [x9, #72]
    bl   rt_parse_i64
    mov  x23, x0                 /* Y */
    cmp  x22, #1
    b.eq .Lrun_is_lt
    /* run = (acc > Y) */
    cmp  x19, x23
    b.gt .Lrun_apply
    b    .Lrun_skip
.Lrun_is_lt:
    /* run = (acc < Y) */
    cmp  x19, x23
    b.lt .Lrun_apply
    b    .Lrun_skip
.Lrun_apply:
    cbnz x24, .Lrun_add
    /* acc = X - acc */
    sub  x19, x21, x19
    b    .Lrun_skip
.Lrun_add:
    add  x19, x19, x21
.Lrun_skip:
    mov  x0, x19
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #64
    ret

/* ------------------------------------------------------------------ */
/* solve_11_1: parse the line-oriented instructions and execute them
   forwards with acc = 2026, evaluating each optional "if acc < Y" /
   "if acc > Y" gate on the pre-instruction value.  x0=raw, x1=len;
   returns x0 -> rt_resbuf (decimal final accumulator). */
.global solve_11_1
.type solve_11_1, %function
solve_11_1:
    stp  x29, x30, [sp, #-64]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    mov  x19, x0                 /* raw ptr */
    mov  x20, x1                 /* raw len */
    mov  x21, #0                 /* i */
    mov  x22, #2026              /* acc */
.Ls11_1_loop:
    cmp  x21, x20
    b.hs .Ls11_1_done
    mov  x23, x21
.Ls11_1_nl:
    cmp  x23, x20
    b.hs .Ls11_1_found
    ldrb w9, [x19, x23]
    cmp  w9, #'\n'
    b.eq .Ls11_1_found
    add  x23, x23, #1
    b    .Ls11_1_nl
.Ls11_1_found:
    add  x24, x19, x21           /* line ptr */
    sub  x9, x23, x21            /* raw line len */
    mov  x0, x24
    mov  x1, x9
    bl   rt_trim_len
    mov  x1, x0
    cbz  x1, .Ls11_1_next
    mov  x0, x24
    bl   .Ld11_tokenize
    mov  w24, w0                 /* nt */
    cmp  x24, #5
    b.lt .Ls11_1_next
    mov  x0, x22
    mov  x1, x24
    bl   .Ld11_run
    mov  x22, x0
.Ls11_1_next:
    add  x21, x23, #1
    b    .Ls11_1_loop
.Ls11_1_done:
    bl   rt_reset
    mov  x0, x22
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #64
    ret

/* .Ld11_qsort(x0 = a, x1 = b, w2 = qlo, w3 = qhi): sort by a ascending,
   carrying b along.  Mirrors the Algol quicksort exactly. */
.Ld11_qsort:
    stp  x29, x30, [sp, #-80]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    str  x25, [sp, #64]
    mov  x19, x0
    mov  x20, x1
    mov  w21, w2
    mov  w22, w3
    cmp  w21, w22
    b.ge .Lqs_ret
    mov  w23, w21                /* i = qlo */
    mov  w24, w22                /* j = qhi */
    lsr  x9, x21, #1
    lsr  x10, x22, #1
    add  x9, x9, x10
    ldr  x25, [x19, x9, lsl #3]  /* pivot = a[qlo/2 + qhi/2] */
.Lqs_outer:
    cmp  w23, w24
    b.gt .Lqs_partitioned
.Lqs_li:
    ldr  x9, [x19, x23, lsl #3]
    cmp  x9, x25
    b.ge .Lqs_lj
    add  w23, w23, #1
    b    .Lqs_li
.Lqs_lj:
    ldr  x9, [x19, x24, lsl #3]
    cmp  x9, x25
    b.le .Lqs_check_swap
    sub  w24, w24, #1
    b    .Lqs_lj
.Lqs_check_swap:
    cmp  w23, w24
    b.gt .Lqs_outer
    ldr  x9, [x19, x23, lsl #3]
    ldr  x10, [x19, x24, lsl #3]
    str  x10, [x19, x23, lsl #3]
    str  x9, [x19, x24, lsl #3]
    ldr  x9, [x20, x23, lsl #3]
    ldr  x10, [x20, x24, lsl #3]
    str  x10, [x20, x23, lsl #3]
    str  x9, [x20, x24, lsl #3]
    add  w23, w23, #1
    sub  w24, w24, #1
    b    .Lqs_outer
.Lqs_partitioned:
    cmp  w21, w24
    b.ge .Lqs_right
    mov  x0, x19
    mov  x1, x20
    mov  w2, w21
    mov  w3, w24
    bl   .Ld11_qsort
.Lqs_right:
    cmp  w23, w22
    b.ge .Lqs_ret
    mov  x0, x19
    mov  x1, x20
    mov  w2, w23
    mov  w3, w22
    bl   .Ld11_qsort
.Lqs_ret:
    ldr  x25, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #80
    ret

/* ------------------------------------------------------------------ */
/* solve_11_2: start from the singleton output set {2026} and walk the
   instructions backwards, computing the preimage of a union of integer
   intervals under each piecewise map.  Intervals are sorted and merged
   after each step; the final total interval size is the count of starting
   location IDs that end at 2026.  x0=raw, x1=len; returns x0 -> rt_resbuf. */
.global solve_11_2
.type solve_11_2, %function
solve_11_2:
    stp  x29, x30, [sp, #-112]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    mov  x19, x0                 /* raw ptr */
    mov  x20, x1                 /* raw len */
    /* Allocate interval pools (one extra slot so 1-based indexing fits). */
    ldr  x0, =2097160
    bl   rt_alloc
    ldr  x9, =d11_lo_ptr
    str  x0, [x9]
    ldr  x0, =2097160
    bl   rt_alloc
    ldr  x9, =d11_hi_ptr
    str  x0, [x9]
    ldr  x0, =4194312
    bl   rt_alloc
    ldr  x9, =d11_wlo_ptr
    str  x0, [x9]
    ldr  x0, =4194312
    bl   rt_alloc
    ldr  x9, =d11_whi_ptr
    str  x0, [x9]
    mov  x21, #0                 /* i */
    mov  x22, #0                 /* nins */
.Ls11_2_parse:
    cmp  x21, x20
    b.hs .Ls11_2_parsed
    mov  x23, x21
.Ls11_2_nl:
    cmp  x23, x20
    b.hs .Ls11_2_found
    ldrb w9, [x19, x23]
    cmp  w9, #'\n'
    b.eq .Ls11_2_found
    add  x23, x23, #1
    b    .Ls11_2_nl
.Ls11_2_found:
    add  x24, x19, x21
    sub  x9, x23, x21
    mov  x0, x24
    mov  x1, x9
    bl   rt_trim_len
    mov  x1, x0
    cbz  x1, .Ls11_2_next
    mov  x0, x24
    bl   .Ld11_tokenize
    mov  w25, w0                 /* nt */
    cmp  w25, #5
    b.lt .Ls11_2_next
    add  x22, x22, #1
    cmp  x22, #512
    b.le .Ls11_2_ins_ok
    adrp x0, d11_msg_too_many
    add  x0, x0, :lo12:d11_msg_too_many
    mov  x1, #d11_len_too_many
    bl   rt_die
.Ls11_2_ins_ok:
    mov  x0, #3
    ldr  x1, =d11_s_acc
    mov  x2, #3
    bl   .Ld11_tok_eq
    mov  x26, #1                 /* minus */
    cbz  w0, .Ls11_2_kind_done
    mov  x26, #0                 /* plus */
.Ls11_2_kind_done:
    ldr  x9, =d11_okind
    str  w26, [x9, x22, lsl #2]
    cmp  w26, #0
    b.ne .Ls11_2_x_minus
    mov  x0, #5
    b    .Ls11_2_x_parse
.Ls11_2_x_minus:
    mov  x0, #3
.Ls11_2_x_parse:
    bl   .Ld11_parse_tok
    ldr  x9, =d11_ox
    str  x0, [x9, x22, lsl #3]
    /* Defaults: no condition. */
    ldr  x9, =d11_ocond
    str  wzr, [x9, x22, lsl #2]
    ldr  x9, =d11_ocmp
    str  wzr, [x9, x22, lsl #2]
    ldr  x9, =d11_oy
    str  xzr, [x9, x22, lsl #3]
    cmp  w25, #9
    b.lt .Ls11_2_next
    mov  x0, #6
    ldr  x1, =d11_s_if
    mov  x2, #2
    bl   .Ld11_tok_eq
    cbz  w0, .Ls11_2_next
    ldr  x9, =d11_ocond
    mov  w10, #1
    str  w10, [x9, x22, lsl #2]
    mov  x0, #8
    ldr  x1, =d11_s_lt
    mov  x2, #1
    bl   .Ld11_tok_eq
    mov  x26, #2
    cbz  w0, .Ls11_2_cmp_done
    mov  x26, #1
.Ls11_2_cmp_done:
    ldr  x9, =d11_ocmp
    str  w26, [x9, x22, lsl #2]
    mov  x0, #9
    bl   .Ld11_parse_tok
    ldr  x9, =d11_oy
    str  x0, [x9, x22, lsl #3]
.Ls11_2_next:
    add  x21, x23, #1
    b    .Ls11_2_parse
.Ls11_2_parsed:
    ldr  x9, =d11_nins
    str  x22, [x9]
    ldr  x9, =d11_nins
    ldr  x26, [x9]               /* nins */
    ldr  x9, =d11_lo_ptr
    ldr  x19, [x9]
    ldr  x9, =d11_hi_ptr
    ldr  x20, [x9]
    ldr  x9, =d11_wlo_ptr
    ldr  x21, [x9]
    ldr  x9, =d11_whi_ptr
    ldr  x22, [x9]
    mov  x23, #1                 /* cnt */
    mov  x9, #2026
    str  x9, [x19, #8]           /* lo[1] */
    str  x9, [x20, #8]           /* hi[1] */
    mov  x24, x26                /* k = nins */
.Ls11_2_back:
    cmp  x24, #1
    b.lt .Ls11_2_back_done
    ldr  x9, =d11_ox
    ldr  x25, [x9, x24, lsl #3]  /* x */
    ldr  x9, =d11_okind
    ldr  w11, [x9, x24, lsl #2]
    ldr  x9, =d11_ocond
    ldr  w12, [x9, x24, lsl #2]
    ldr  x9, =d11_ocmp
    ldr  w13, [x9, x24, lsl #2]
    ldr  x9, =d11_oy
    ldr  x14, [x9, x24, lsl #3]  /* y */
    mov  x27, #0                 /* m */
    mov  x28, #1                 /* q */
.Ls11_2_q:
    cmp  x28, x23
    b.gt .Ls11_2_qdone
    ldr  x15, [x19, x28, lsl #3] /* lo[q] */
    ldr  x16, [x20, x28, lsl #3] /* hi[q] */
    cmp  w11, #0
    b.ne .LB_minus
    sub  x17, x15, x25           /* plus: clo = lo - x */
    sub  x0, x16, x25            /* chi = hi - x */
    b    .LA_cond
.LB_minus:
    sub  x17, x25, x16           /* minus: clo = x - hi */
    sub  x0, x25, x15            /* chi = x - lo */
.LA_cond:
    cmp  w12, #1
    b.ne .LA_check
    cmp  w13, #1
    b.ne .LA_cmp_gt
    sub  x9, x14, #1             /* ub = y - 1 */
    cmp  x0, x9
    b.le .LA_check
    mov  x0, x9
    b    .LA_check
.LA_cmp_gt:
    add  x9, x14, #1             /* lb = y + 1 */
    cmp  x17, x9
    b.ge .LA_check
    mov  x17, x9
.LA_check:
    cmp  x17, x0
    b.gt .Lrun_B
    add  x27, x27, #1
    str  x17, [x21, x27, lsl #3]
    str  x0, [x22, x27, lsl #3]
.Lrun_B:
    cmp  w12, #1
    b.ne .Ls11_2_qnext
    mov  x1, x15                 /* clo2 = lo[q] */
    mov  x2, x16                 /* chi2 = hi[q] */
    cmp  w13, #1
    b.ne .LB_cmp_gt
    /* cmp < : not run means acc >= y */
    cmp  x2, x14
    b.lt .Ls11_2_qnext
    cmp  x1, x14
    b.ge 1f
    mov  x1, x14
1:  add  x27, x27, #1
    str  x1, [x21, x27, lsl #3]
    str  x2, [x22, x27, lsl #3]
    b    .Ls11_2_qnext
.LB_cmp_gt:
    /* cmp > : not run means acc <= y */
    cmp  x1, x14
    b.gt .Ls11_2_qnext
    cmp  x2, x14
    ble 1f
    mov  x2, x14
1:  add  x27, x27, #1
    str  x1, [x21, x27, lsl #3]
    str  x2, [x22, x27, lsl #3]
.Ls11_2_qnext:
    add  x28, x28, #1
    b    .Ls11_2_q
.Ls11_2_qdone:
    cbz  x27, .Lerr_empty
    ldr  x9, =524288
    cmp  x27, x9
    b.le .Ls11_2_pool_ok
    b    .Lerr_pool
.Ls11_2_pool_ok:
    mov  x0, x21
    mov  x1, x22
    mov  w2, #1
    mov  w3, w27
    bl   .Ld11_qsort
    /* Merge sorted/touching intervals into lo/hi. */
    mov  x28, #1                 /* mo */
    ldr  x9, [x21, #8]
    str  x9, [x19, #8]
    ldr  x9, [x22, #8]
    str  x9, [x20, #8]
    mov  x15, #1                 /* q */
.Ls11_2_merge:
    sub  x9, x27, #1
    cmp  x15, x9
    b.gt .Ls11_2_merged
    add  x10, x15, #1            /* q+1 */
    ldr  x11, [x21, x10, lsl #3]
    ldr  x12, [x22, x10, lsl #3]
    ldr  x13, [x20, x28, lsl #3] /* hi[mo] */
    add  x14, x13, #1
    cmp  x11, x14
    b.gt .Ls11_2_new_iv
    cmp  x12, x13
    ble .Ls11_2_merge_next
    str  x12, [x20, x28, lsl #3]
    b    .Ls11_2_merge_next
.Ls11_2_new_iv:
    add  x28, x28, #1
    mov  x9, #262144
    cmp  x28, x9
    b.le 1f
    b    .Lerr_merge
1:  str  x11, [x19, x28, lsl #3]
    str  x12, [x20, x28, lsl #3]
.Ls11_2_merge_next:
    add  x15, x15, #1
    b    .Ls11_2_merge
.Ls11_2_merged:
    mov  x23, x28                /* cnt = mo */
    sub  x24, x24, #1
    b    .Ls11_2_back
.Ls11_2_back_done:
    mov  x0, #0                  /* total */
    mov  x1, #1
.Ls11_2_sum:
    cmp  x1, x23
    b.gt .Ls11_2_sum_done
    ldr  x2, [x19, x1, lsl #3]
    ldr  x3, [x20, x1, lsl #3]
    sub  x4, x3, x2
    add  x4, x4, #1
    add  x0, x0, x4
    add  x1, x1, #1
    b    .Ls11_2_sum
.Ls11_2_sum_done:
    mov  x25, x0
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
    ldp  x29, x30, [sp], #112
    ret
.Lerr_empty:
    adrp x0, d11_msg_empty
    add  x0, x0, :lo12:d11_msg_empty
    mov  x1, #d11_len_empty
    bl   rt_die
.Lerr_pool:
    adrp x0, d11_msg_pool
    add  x0, x0, :lo12:d11_msg_pool
    mov  x1, #d11_len_pool
    bl   rt_die
.Lerr_merge:
    adrp x0, d11_msg_merge
    add  x0, x0, :lo12:d11_msg_merge
    mov  x1, #d11_len_merge
    bl   rt_die

.section .note.GNU-stack,"",%progbits
