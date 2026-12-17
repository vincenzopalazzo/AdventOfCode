/* day10.s — Icy Expanse.
   Part 1: every region is parsed into a passable grid.  For each robot a
   BFS fills distances, then a subset DP assigns robots to distinct
   shelters and multiplies the per-region minimum across regions.
   Part 2: broadcast mode.  All robots obey one direction per turn; A*
   searches the joint sorted positions with the max distance to the
   nearest shelter as an admissible heuristic.

   Teaching focus: turning huge Algol heap arrays into lazy zeroed mmap
   regions (`rt_alloc`), a small chained hash table, a binary-heap
   priority queue, and packed coordinates p = y*512 + x used throughout. */

.section .rodata
.align 2
/* Direction index d-1 in {0,1,2,3} = U,D,L,R. */
d10_dy:
    .byte 0xff, 1, 0, 0
d10_dx:
    .byte 0, 0, 0xff, 1

d10_msg_unreach1: .asciz "day 10: unreachable shelter assignment in a region"
.equ d10_len_unreach1, . - d10_msg_unreach1 - 1
d10_msg_unreach2: .asciz "day 10: unreachable shelter occupancy in a region"
.equ d10_len_unreach2, . - d10_msg_unreach2 - 1
d10_msg_pool:     .asciz "day 10 part 2: state pool exhausted"
.equ d10_len_pool, . - d10_msg_pool - 1
d10_msg_pq:       .asciz "day 10 part 2: priority queue exhausted"
.equ d10_len_pq, . - d10_msg_pq - 1
d10_tick_nodes:   .asciz "tick nodes="
d10_tick_nkeys:   .asciz " nkeys="

.section .bss
.align 4
d10_nrows:       .skip 8
d10_product:     .skip 8
d10_dp_ptr:      .skip 8
d10_kpos_ptr:    .skip 8
d10_knext_ptr:   .skip 8
d10_kgscore_ptr: .skip 8
d10_bucket_ptr:  .skip 8
d10_pjid_ptr:    .skip 8
d10_pjf_ptr:     .skip 8
d10_nkeys:       .skip 8
d10_pqn:         .skip 8
d10_p2_status:   .skip 8
d10_rows_ptrs:   .skip 136*8
d10_rowlens:     .skip 136*8
d10_rr:          .skip 40*4
d10_sh:          .skip 40*4
d10_goal:        .skip 40*4
d10_glist:       .skip 40*4
d10_start:       .skip 40*4
d10_wkey:        .skip 40*4
d10_ss:          .skip 40*4
d10_ns:          .skip 40*4
d10_tickbuf:     .skip 128
d10_dd:          .skip 32*32*4
d10_pass:        .skip 132*512
d10_dist:        .skip 132*512*4
d10_pdist:       .skip 132*512*4
d10_queue:       .skip 132*512*4
d10_bq:          .skip 132*512*4

/* Stack-frame slots used by the part 2 region worker. */
.equ D10_L_CF, 96
.equ D10_L_CID, 100
.equ D10_L_CNT, 104
.equ D10_L_HVAL, 108
.equ D10_L_GCUR, 112
.equ D10_L_ANS, 116
.equ D10_L_DONE, 120
.equ D10_L_D, 124
.equ D10_L_G, 128
.equ D10_L_NID, 132
.equ D10_L_NODES, 136
.equ D10_L_ISEQ, 144
.equ D10_L_DY, 148
.equ D10_L_DX, 152
.equ D10_L_NP, 156
.equ D10_L_PVAL, 160
.equ D10_L_STARTID, 164
.equ D10_L_FH, 168

.section .text

/* ------------------------------------------------------------------ */
/* Part 1 region worker.  Rows were collected by solve_10_1; this     */
/* converts them to a passable map, solves distances + assignment DP, */
/* multiplies into d10_product and clears d10_nrows.                  */
.Ld10_p1_flush:
    stp  x29, x30, [sp, #-96]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    ldr  x19, =d10_nrows
    ldr  x19, [x19]      /* nrows */
    cbz  x19, .Lp1_done
    mov  x20, #0               /* rob */
    mov  x21, #0               /* shl */
    mov  x22, #1               /* y */
.Lp1_gather_y:
    cmp  x22, x19
    b.hi .Lp1_gather_done
    adrp x9, d10_rows_ptrs
    add  x9, x9, :lo12:d10_rows_ptrs
    ldr  x23, [x9, x22, lsl #3]
    adrp x9, d10_rowlens
    add  x9, x9, :lo12:d10_rowlens
    ldr  x24, [x9, x22, lsl #3]
    mov  x25, #1               /* x */
.Lp1_gather_x:
    cmp  x25, x24
    b.hi .Lp1_gather_ny
    sub  x9, x25, #1
    ldrb w26, [x23, x9]        /* ch */
    lsl  x27, x22, #9
    add  x27, x27, x25         /* p = y*512 + x */
    mov  w9, #1
    cmp  w26, #'#'
    b.ne 1f
    mov  w9, #0
1:  adrp x10, d10_pass
    add  x10, x10, :lo12:d10_pass
    strb w9, [x10, x27]
    cmp  w26, #'@'
    b.ne 2f
    add  x20, x20, #1
    adrp x10, d10_rr
    add  x10, x10, :lo12:d10_rr
    str  w27, [x10, x20, lsl #2]
    b    .Lp1_gather_nx
2:  cmp  w26, #'S'
    b.ne .Lp1_gather_nx
    add  x21, x21, #1
    adrp x10, d10_sh
    add  x10, x10, :lo12:d10_sh
    str  w27, [x10, x21, lsl #2]
.Lp1_gather_nx:
    add  x25, x25, #1
    b    .Lp1_gather_x
.Lp1_gather_ny:
    add  x22, x22, #1
    b    .Lp1_gather_y
.Lp1_gather_done:

    mov  x22, #1               /* robot r = 1..rob */
.Lp1_robot:
    cmp  x22, x20
    b.hi .Lp1_robots_done
    mov  x23, #1               /* reset dist valid cells to -1 */
.Lp1_init_y:
    cmp  x23, x19
    b.hi .Lp1_init_done
    adrp x9, d10_rowlens
    add  x9, x9, :lo12:d10_rowlens
    ldr  x24, [x9, x23, lsl #3]
    mov  x25, #1
.Lp1_init_x:
    cmp  x25, x24
    b.hi .Lp1_init_ny
    lsl  x26, x23, #9
    add  x26, x26, x25
    adrp x9, d10_dist
    add  x9, x9, :lo12:d10_dist
    mov  w10, #-1
    str  w10, [x9, x26, lsl #2]
    add  x25, x25, #1
    b    .Lp1_init_x
.Lp1_init_ny:
    add  x23, x23, #1
    b    .Lp1_init_y
.Lp1_init_done:
    adrp x9, d10_rr
    add  x9, x9, :lo12:d10_rr
    ldr  w27, [x9, x22, lsl #2]
    adrp x9, d10_dist
    add  x9, x9, :lo12:d10_dist
    str  wzr, [x9, x27, lsl #2]
    mov  x23, #1               /* head */
    mov  x24, #1               /* tail */
    adrp x9, d10_queue
    add  x9, x9, :lo12:d10_queue
    str  w27, [x9, x23, lsl #2]
.Lp1_bfs:
    cmp  x23, x24
    b.gt .Lp1_bfs_done
    adrp x9, d10_queue
    add  x9, x9, :lo12:d10_queue
    ldr  w25, [x9, x23, lsl #2]
    add  x23, x23, #1
    adrp x10, d10_dist
    add  x10, x10, :lo12:d10_dist
    ldr  w26, [x10, x25, lsl #2] /* qd */
    lsr  w27, w25, #9            /* qy */
    and  w28, w25, #511          /* qx */
    mov  x9, #1                  /* d = 1..4 */
.Lp1_dirloop:
    cmp  x9, #4
    b.hi .Lp1_bfs
    sub  x10, x9, #1
    adrp x11, d10_dy
    add  x11, x11, :lo12:d10_dy
    ldrsb w0, [x11, x10]
    adrp x11, d10_dx
    add  x11, x11, :lo12:d10_dx
    ldrsb w1, [x11, x10]
    add  w0, w27, w0             /* ny */
    add  w1, w28, w1             /* nx */
    cmp  w0, #1
    b.lt .Lp1_nextdir
    cmp  w0, w19
    b.gt .Lp1_nextdir
    cmp  w1, #1
    b.lt .Lp1_nextdir
    adrp x11, d10_rowlens
    add  x11, x11, :lo12:d10_rowlens
    ldr  x2, [x11, x0, lsl #3]
    cmp  w1, w2
    b.gt .Lp1_nextdir
    lsl  w3, w0, #9
    add  w3, w3, w1              /* np */
    adrp x11, d10_pass
    add  x11, x11, :lo12:d10_pass
    ldrb w4, [x11, x3]
    cmp  w4, #1
    b.ne .Lp1_nextdir
    adrp x11, d10_dist
    add  x11, x11, :lo12:d10_dist
    ldr  w4, [x11, x3, lsl #2]
    cmp  w4, #-1
    b.ne .Lp1_nextdir
    add  w4, w26, #1
    str  w4, [x11, x3, lsl #2]
    add  x24, x24, #1
    adrp x11, d10_queue
    add  x11, x11, :lo12:d10_queue
    str  w3, [x11, x24, lsl #2]
.Lp1_nextdir:
    add  x9, x9, #1
    b    .Lp1_dirloop
.Lp1_bfs_done:
    sub  x27, x22, #1
    lsl  x27, x27, #5            /* (r-1)*32 */
    mov  x25, #1                 /* shelter s */
.Lp1_ddfill:
    cmp  x25, x21
    b.hi .Lp1_ddfill_done
    adrp x9, d10_sh
    add  x9, x9, :lo12:d10_sh
    ldr  w0, [x9, x25, lsl #2]
    adrp x10, d10_dist
    add  x10, x10, :lo12:d10_dist
    ldr  w1, [x10, x0, lsl #2]
    sub  x11, x25, #1
    add  x11, x27, x11
    adrp x10, d10_dd
    add  x10, x10, :lo12:d10_dd
    str  w1, [x10, x11, lsl #2]
    add  x25, x25, #1
    b    .Lp1_ddfill
.Lp1_ddfill_done:
    add  x22, x22, #1
    b    .Lp1_robot
.Lp1_robots_done:
    mov  x22, #1
    lsl  x22, x22, x21           /* 1 << shl */
    sub  x22, x22, #1            /* maxmask */
    ldr  x23, =1000000999        /* big */
    ldr  x2, =d10_dp_ptr
    ldr  x2, [x2]
    /* Initialise rows 0..rob, all masks 0..maxmask, to big. */
    mov  x3, #0                  /* ri */
.Lp1_dpinit_r:
    cmp  x3, x20
    b.hi .Lp1_dpinit_done
    mov  x4, #0
.Lp1_dpinit_m:
    cmp  x4, x22
    b.hi .Lp1_dpinit_next
    lsl  x5, x3, #13
    add  x5, x5, x4
    str  x23, [x2, x5, lsl #3]
    add  x4, x4, #1
    b    .Lp1_dpinit_m
.Lp1_dpinit_next:
    add  x3, x3, #1
    b    .Lp1_dpinit_r
.Lp1_dpinit_done:
    str  xzr, [x2]               /* dp[0,0] = 0 */
    mov  x3, #0                  /* ri = 0..rob-1 */
.Lp1_dp_ri:
    cmp  x3, x20
    b.hs .Lp1_dp_done
    lsl  x6, x3, #16             /* 8192 * 8 */
    add  x4, x2, x6              /* row ptr */
    add  x5, x4, #65536          /* next row ptr */
    mov  x6, #0                  /* m */
.Lp1_dp_m:
    cmp  x6, x22
    b.hi .Lp1_dp_nextri
    ldr  x7, [x4, x6, lsl #3]
    cmp  x7, x23
    b.hs .Lp1_dp_nextm
    mov  x8, #0                  /* s = 0..shl-1 */
.Lp1_dp_s:
    cmp  x8, x21
    b.hs .Lp1_dp_nextm
    mov  x9, #1
    lsl  x9, x9, x8              /* bit = 1 << s */
    tst  x6, x9
    b.ne .Lp1_dp_nexts
    lsl  x10, x3, #5
    add  x10, x10, x8            /* ri*32 + s */
    adrp x11, d10_dd
    add  x11, x11, :lo12:d10_dd
    ldr  w11, [x11, x10, lsl #2]
    cmp  w11, #0
    b.lt .Lp1_dp_nexts
    sxtw x12, w11
    add  x12, x7, x12            /* cand = val + dd */
    add  x13, x6, x9             /* nm = m + bit */
    ldr  x14, [x5, x13, lsl #3]
    cmp  x12, x14
    b.ge .Lp1_dp_nexts
    str  x12, [x5, x13, lsl #3]
.Lp1_dp_nexts:
    add  x8, x8, #1
    b    .Lp1_dp_s
.Lp1_dp_nextm:
    add  x6, x6, #1
    b    .Lp1_dp_m
.Lp1_dp_nextri:
    add  x3, x3, #1
    b    .Lp1_dp_ri
.Lp1_dp_done:
    mov  x24, x23                /* best = big */
    lsl  x4, x20, #16
    add  x4, x2, x4              /* dp[rob,*] */
    mov  x6, #0
.Lp1_best:
    cmp  x6, x22
    b.hi .Lp1_best_done
    ldr  x7, [x4, x6, lsl #3]
    cmp  x7, x24
    b.ge 1f
    mov  x24, x7
1:  add  x6, x6, #1
    b    .Lp1_best
.Lp1_best_done:
    cmp  x24, x23
    b.lt .Lp1_ok
    adrp x0, d10_msg_unreach1
    add  x0, x0, :lo12:d10_msg_unreach1
    mov  x1, #d10_len_unreach1
    bl   rt_die
.Lp1_ok:
    ldr  x9, =d10_product
    ldr  x9, [x9]
    mul  x9, x9, x24
    ldr  x16, =d10_product
    str  x9, [x16]
    ldr  x16, =d10_nrows
    str  xzr, [x16]
.Lp1_done:
    ldp  x27, x28, [sp, #80]
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #96
    ret

/* ------------------------------------------------------------------ */
/* Part 2 state table: hash table of joint robot-position keys.       */
/* Keys are arrays of 32-bit positions stored 1-based (key[1] at +4). */
/* .Ld10_hash(x0=key,x1=count)->x0 bucket index 1..2000003.           */
.Ld10_hash:
    mov  w2, #131
    mov  w3, #131
    ldr  w4, =2000003
    mov  x5, #1
1:  cmp  x5, x1
    b.gt 2f
    ldr  w6, [x0, x5, lsl #2]
    mul  w2, w2, w3
    add  w2, w2, w6
    udiv w7, w2, w4
    msub w2, w7, w4, w2
    add  x5, x5, #1
    b    1b
2:  add  w2, w2, #1
    mov  x0, x2
    ret

/* .Ld10_find(x0=key,x1=count)->x0 state id or 0 */
.Ld10_find:
    stp  x29, x30, [sp, #-48]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    mov  x19, x0
    mov  x20, x1
    bl   .Ld10_hash
    ldr  x9, =d10_bucket_ptr
    ldr  x9, [x9]
    ldr  w21, [x9, x0, lsl #2]
    mov  x22, #0
.Lf_loop:
    cbz  x21, .Lf_done
    ldr  x9, =d10_kpos_ptr
    ldr  x9, [x9]
    mov  x10, #68
    mul  x10, x21, x10
    add  x9, x9, x10
    ldr  w11, [x9]
    cmp  w11, w20
    b.ne .Lf_next
    mov  x11, #1
.Lf_key:
    cmp  x11, x20
    b.gt .Lf_found
    ldr  w12, [x19, x11, lsl #2]
    ldr  w13, [x9, x11, lsl #2]
    cmp  w12, w13
    b.ne .Lf_next
    add  x11, x11, #1
    b    .Lf_key
.Lf_found:
    mov  x22, x21
    b    .Lf_done
.Lf_next:
    ldr  x9, =d10_knext_ptr
    ldr  x9, [x9]
    ldr  w21, [x9, x21, lsl #2]
    b    .Lf_loop
.Lf_done:
    mov  x0, x22
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #48
    ret

/* .Ld10_probe(x0=key,x1=count,x2=g)->x0 state id.
   Sets d10_p2_status: 1 new, 2 relaxed, 0 unchanged. */
.Ld10_probe:
    stp  x29, x30, [sp, #-64]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    mov  x19, x0
    mov  x20, x1
    mov  x21, x2
    bl   .Ld10_find
    cbnz x0, .Lprobe_known
    ldr  x9, =d10_nkeys
    ldr  x9, [x9]
    ldr  x10, =50000000
    cmp  x9, x10
    b.lt 1f
    adrp x0, d10_msg_pool
    add  x0, x0, :lo12:d10_msg_pool
    mov  x1, #d10_len_pool
    bl   rt_die
1:  add  x9, x9, #1
    ldr  x16, =d10_nkeys
    str  x9, [x16]
    ldr  x10, =d10_kpos_ptr
    ldr  x10, [x10]
    mov  x11, #68
    mul  x11, x9, x11
    add  x10, x10, x11
    str  w20, [x10]
    mov  x12, #1
2:  cmp  x12, x20
    b.gt 3f
    ldr  w13, [x19, x12, lsl #2]
    str  w13, [x10, x12, lsl #2]
    add  x12, x12, #1
    b    2b
3:  ldr  x10, =d10_kgscore_ptr
    ldr  x10, [x10]
    str  w21, [x10, x9, lsl #2]
    mov  x0, x19
    mov  x1, x20
    bl   .Ld10_hash
    ldr  x10, =d10_bucket_ptr
    ldr  x10, [x10]
    ldr  w12, [x10, x0, lsl #2]
    ldr  x13, =d10_knext_ptr
    ldr  x13, [x13]
    ldr  x14, =d10_nkeys
    ldr  x14, [x14]
    str  w12, [x13, x14, lsl #2]
    str  w14, [x10, x0, lsl #2]
    mov  x9, x14
    mov  x0, x9
    mov  w22, #1
    ldr  x16, =d10_p2_status
    str  w22, [x16]
    b    .Lprobe_ret
.Lprobe_known:
    mov  w22, #0
    ldr  x16, =d10_p2_status
    str  w22, [x16]
    ldr  x10, =d10_kgscore_ptr
    ldr  x10, [x10]
    ldr  w11, [x10, x0, lsl #2]
    cmp  w11, w21
    b.le .Lprobe_ret
    str  w21, [x10, x0, lsl #2]
    mov  w22, #2
    ldr  x16, =d10_p2_status
    str  w22, [x16]
.Lprobe_ret:
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #64
    ret

/* Binary min-heap: pjf[1..pqn] priorities, pjid[1..pqn] state ids. */
/* .Ld10_pq_push(x0=id,x1=fval) */
.Ld10_pq_push:
    stp  x29, x30, [sp, #-32]!
    stp  x19, x20, [sp, #16]
    mov  w19, w0
    mov  w20, w1
    ldr  x9, =d10_pqn
    ldr  x9, [x9]
    add  x9, x9, #1
    ldr  x10, =40000000
    cmp  x9, x10
    b.le 1f
    adrp x0, d10_msg_pq
    add  x0, x0, :lo12:d10_msg_pq
    mov  x1, #d10_len_pq
    bl   rt_die
1:  ldr  x16, =d10_pqn
    str  x9, [x16]
    ldr  x10, =d10_pjid_ptr
    ldr  x10, [x10]
    str  w19, [x10, x9, lsl #2]
    ldr  x10, =d10_pjf_ptr
    ldr  x10, [x10]
    str  w20, [x10, x9, lsl #2]
    mov  x11, x9
.Lpp_up:
    cmp  x11, #1
    b.le .Lpp_done
    lsr  x12, x11, #1
    ldr  x13, =d10_pjf_ptr
    ldr  x13, [x13]
    ldr  w14, [x13, x12, lsl #2]
    ldr  w15, [x13, x11, lsl #2]
    cmp  w14, w15
    b.le .Lpp_done
    str  w15, [x13, x12, lsl #2]
    str  w14, [x13, x11, lsl #2]
    ldr  x13, =d10_pjid_ptr
    ldr  x13, [x13]
    ldr  w14, [x13, x12, lsl #2]
    ldr  w15, [x13, x11, lsl #2]
    str  w15, [x13, x12, lsl #2]
    str  w14, [x13, x11, lsl #2]
    mov  x11, x12
    b    .Lpp_up
.Lpp_done:
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #32
    ret

/* .Ld10_pq_pop -> x0 = fval, x1 = id */
.Ld10_pq_pop:
    ldr  x9, =d10_pjf_ptr
    ldr  x9, [x9]
    ldr  w0, [x9, #4]
    ldr  x9, =d10_pjid_ptr
    ldr  x9, [x9]
    ldr  w1, [x9, #4]
    ldr  x10, =d10_pqn
    ldr  x10, [x10]
    sub  x10, x10, #1
    ldr  x16, =d10_pqn
    str  x10, [x16]
    cmp  x10, #0
    b.le .Lpop_done
    add  x11, x10, #1
    ldr  x9, =d10_pjf_ptr
    ldr  x9, [x9]
    ldr  w12, [x9, x11, lsl #2]
    str  w12, [x9, #4]
    ldr  x9, =d10_pjid_ptr
    ldr  x9, [x9]
    ldr  w12, [x9, x11, lsl #2]
    str  w12, [x9, #4]
    mov  x13, #1
.Lpop_down:
    lsl  x14, x13, #1
    add  x15, x14, #1
    mov  x16, x13
    cmp  x14, x10
    b.gt 1f
    ldr  x9, =d10_pjf_ptr
    ldr  x9, [x9]
    ldr  w17, [x9, x14, lsl #2]
    ldr  w18, [x9, x16, lsl #2]
    cmp  w17, w18
    b.ge 1f
    mov  x16, x14
1:  cmp  x15, x10
    b.gt 2f
    ldr  x9, =d10_pjf_ptr
    ldr  x9, [x9]
    ldr  w17, [x9, x15, lsl #2]
    ldr  w18, [x9, x16, lsl #2]
    cmp  w17, w18
    b.ge 2f
    mov  x16, x15
2:  cmp  x16, x13
    b.eq .Lpop_done
    ldr  x9, =d10_pjf_ptr
    ldr  x9, [x9]
    ldr  w17, [x9, x16, lsl #2]
    ldr  w18, [x9, x13, lsl #2]
    str  w17, [x9, x13, lsl #2]
    str  w18, [x9, x16, lsl #2]
    ldr  x9, =d10_pjid_ptr
    ldr  x9, [x9]
    ldr  w17, [x9, x16, lsl #2]
    ldr  w18, [x9, x13, lsl #2]
    str  w17, [x9, x13, lsl #2]
    str  w18, [x9, x16, lsl #2]
    mov  x13, x16
    b    .Lpop_down
.Lpop_done:
    ret

/* ------------------------------------------------------------------ */
/* Part 2 region worker.                                               */
.Ld10_p2_flush:
    stp  x29, x30, [sp, #-320]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    ldr  x21, =d10_nrows
    ldr  x21, [x21]
    cbz  x21, .Lp2_ret
    mov  x19, #0                 /* rob */
    mov  x20, #0                 /* shl */
    mov  x22, #1                 /* y */
.Lp2_g_y:
    cmp  x22, x21
    b.hi .Lp2_g_done
    adrp x9, d10_rows_ptrs
    add  x9, x9, :lo12:d10_rows_ptrs
    ldr  x23, [x9, x22, lsl #3]
    adrp x9, d10_rowlens
    add  x9, x9, :lo12:d10_rowlens
    ldr  x24, [x9, x22, lsl #3]
    mov  x25, #1                 /* x */
.Lp2_g_x:
    cmp  x25, x24
    b.hi .Lp2_g_ny
    sub  x9, x25, #1
    ldrb w26, [x23, x9]
    lsl  x27, x22, #9
    add  x27, x27, x25
    mov  w28, #1
    cmp  w26, #'#'
    b.ne 1f
    mov  w28, #0
1:  adrp x9, d10_pass
    add  x9, x9, :lo12:d10_pass
    strb w28, [x9, x27]
    cmp  w26, #'@'
    b.ne 2f
    add  x19, x19, #1
    adrp x9, d10_rr
    add  x9, x9, :lo12:d10_rr
    str  w27, [x9, x19, lsl #2]
    b    .Lp2_g_nx
2:  cmp  w26, #'S'
    b.ne .Lp2_g_nx
    add  x20, x20, #1
    adrp x9, d10_sh
    add  x9, x9, :lo12:d10_sh
    str  w27, [x9, x20, lsl #2]
.Lp2_g_nx:
    add  x25, x25, #1
    b    .Lp2_g_x
.Lp2_g_ny:
    add  x22, x22, #1
    b    .Lp2_g_y
.Lp2_g_done:
    /* goal[i] = shelter[i], selection-sorted ascending */
    mov  x22, #1
.Lp2_gc_copy:
    cmp  x22, x20
    b.hi .Lp2_gc_done
    adrp x9, d10_sh
    add  x9, x9, :lo12:d10_sh
    ldr  w10, [x9, x22, lsl #2]
    adrp x9, d10_goal
    add  x9, x9, :lo12:d10_goal
    str  w10, [x9, x22, lsl #2]
    add  x22, x22, #1
    b    .Lp2_gc_copy
.Lp2_gc_done:
    mov  x22, #1
.Lp2_gs_a:
    cmp  x22, x20
    b.hs .Lp2_gs_done
    mov  x23, x22
    add  x24, x22, #1
.Lp2_gs_b:
    cmp  x24, x20
    b.hi .Lp2_gs_swap
    adrp x9, d10_goal
    add  x9, x9, :lo12:d10_goal
    ldr  w10, [x9, x24, lsl #2]
    ldr  w11, [x9, x23, lsl #2]
    cmp  w10, w11
    b.ge 1f
    mov  x23, x24
1:  add  x24, x24, #1
    b    .Lp2_gs_b
.Lp2_gs_swap:
    adrp x9, d10_goal
    add  x9, x9, :lo12:d10_goal
    ldr  w10, [x9, x22, lsl #2]
    ldr  w11, [x9, x23, lsl #2]
    str  w11, [x9, x22, lsl #2]
    str  w10, [x9, x23, lsl #2]
    add  x22, x22, #1
    b    .Lp2_gs_a
.Lp2_gs_done:
    mov  x22, #1
.Lp2_gl_copy:
    cmp  x22, x20
    b.hi .Lp2_gl_done
    adrp x9, d10_goal
    add  x9, x9, :lo12:d10_goal
    ldr  w10, [x9, x22, lsl #2]
    adrp x9, d10_glist
    add  x9, x9, :lo12:d10_glist
    str  w10, [x9, x22, lsl #2]
    add  x22, x22, #1
    b    .Lp2_gl_copy
.Lp2_gl_done:
    /* start[i] = robot[i], selection-sorted ascending */
    mov  x22, #1
.Lp2_st_copy:
    cmp  x22, x19
    b.hi .Lp2_st_done
    adrp x9, d10_rr
    add  x9, x9, :lo12:d10_rr
    ldr  w10, [x9, x22, lsl #2]
    adrp x9, d10_start
    add  x9, x9, :lo12:d10_start
    str  w10, [x9, x22, lsl #2]
    add  x22, x22, #1
    b    .Lp2_st_copy
.Lp2_st_done:
    mov  x22, #1
.Lp2_ss_a:
    cmp  x22, x19
    b.hs .Lp2_ss_done
    mov  x23, x22
    add  x24, x22, #1
.Lp2_ss_b:
    cmp  x24, x19
    b.hi .Lp2_ss_swap
    adrp x9, d10_start
    add  x9, x9, :lo12:d10_start
    ldr  w10, [x9, x24, lsl #2]
    ldr  w11, [x9, x23, lsl #2]
    cmp  w10, w11
    b.ge 1f
    mov  x23, x24
1:  add  x24, x24, #1
    b    .Lp2_ss_b
.Lp2_ss_swap:
    adrp x9, d10_start
    add  x9, x9, :lo12:d10_start
    ldr  w10, [x9, x22, lsl #2]
    ldr  w11, [x9, x23, lsl #2]
    str  w11, [x9, x22, lsl #2]
    str  w10, [x9, x23, lsl #2]
    add  x22, x22, #1
    b    .Lp2_ss_a
.Lp2_ss_done:
    /* pdist valid cells = -1 */
    mov  x22, #1
.Lp2_pdiy:
    cmp  x22, x21
    b.hi .Lp2_pdidone
    adrp x9, d10_rowlens
    add  x9, x9, :lo12:d10_rowlens
    ldr  x24, [x9, x22, lsl #3]
    mov  x23, #1
.Lp2_pdix:
    cmp  x23, x24
    b.hi .Lp2_pdiny
    lsl  x25, x22, #9
    add  x25, x25, x23
    adrp x9, d10_pdist
    add  x9, x9, :lo12:d10_pdist
    mov  w10, #-1
    str  w10, [x9, x25, lsl #2]
    add  x23, x23, #1
    b    .Lp2_pdix
.Lp2_pdiny:
    add  x22, x22, #1
    b    .Lp2_pdiy
.Lp2_pdidone:
    /* multi-source BFS from all shelters */
    mov  x22, #1                 /* head */
    mov  x23, #0                 /* tail */
    mov  x24, #1
.Lp2_seed:
    cmp  x24, x20
    b.hi .Lp2_seed_done
    adrp x9, d10_sh
    add  x9, x9, :lo12:d10_sh
    ldr  w25, [x9, x24, lsl #2]
    adrp x9, d10_pdist
    add  x9, x9, :lo12:d10_pdist
    str  wzr, [x9, x25, lsl #2]
    add  x23, x23, #1
    adrp x9, d10_bq
    add  x9, x9, :lo12:d10_bq
    str  w25, [x9, x23, lsl #2]
    add  x24, x24, #1
    b    .Lp2_seed
.Lp2_seed_done:
.Lp2_bfs:
    cmp  x22, x23
    b.gt .Lp2_bfs_done
    adrp x9, d10_bq
    add  x9, x9, :lo12:d10_bq
    ldr  w24, [x9, x22, lsl #2]
    add  x22, x22, #1
    adrp x10, d10_pdist
    add  x10, x10, :lo12:d10_pdist
    ldr  w25, [x10, x24, lsl #2]
    lsr  w26, w24, #9
    and  w27, w24, #511
    mov  x28, #1
.Lp2_bfs_dir:
    cmp  x28, #4
    b.hi .Lp2_bfs
    sub  x9, x28, #1
    adrp x11, d10_dy
    add  x11, x11, :lo12:d10_dy
    ldrsb w0, [x11, x9]
    adrp x11, d10_dx
    add  x11, x11, :lo12:d10_dx
    ldrsb w1, [x11, x9]
    add  w0, w26, w0             /* ny */
    add  w1, w27, w1             /* nx */
    cmp  w0, #1
    b.lt .Lp2_bfs_nd
    cmp  w0, w21
    b.gt .Lp2_bfs_nd
    cmp  w1, #1
    b.lt .Lp2_bfs_nd
    adrp x11, d10_rowlens
    add  x11, x11, :lo12:d10_rowlens
    ldr  x2, [x11, x0, lsl #3]
    cmp  w1, w2
    b.gt .Lp2_bfs_nd
    lsl  w3, w0, #9
    add  w3, w3, w1
    adrp x11, d10_pass
    add  x11, x11, :lo12:d10_pass
    ldrb w4, [x11, x3]
    cmp  w4, #1
    b.ne .Lp2_bfs_nd
    adrp x11, d10_pdist
    add  x11, x11, :lo12:d10_pdist
    ldr  w4, [x11, x3, lsl #2]
    cmp  w4, #-1
    b.ne .Lp2_bfs_nd
    add  w4, w25, #1
    str  w4, [x11, x3, lsl #2]
    add  x23, x23, #1
    adrp x11, d10_bq
    add  x11, x11, :lo12:d10_bq
    str  w3, [x11, x23, lsl #2]
.Lp2_bfs_nd:
    add  x28, x28, #1
    b    .Lp2_bfs_dir
.Lp2_bfs_done:
    /* wkey[1..rob] = start[1..rob], reset search tables */
    mov  x22, #1
.Lp2_wk:
    cmp  x22, x19
    b.hi .Lp2_wk_done
    adrp x9, d10_start
    add  x9, x9, :lo12:d10_start
    ldr  w10, [x9, x22, lsl #2]
    adrp x9, d10_wkey
    add  x9, x9, :lo12:d10_wkey
    str  w10, [x9, x22, lsl #2]
    add  x22, x22, #1
    b    .Lp2_wk
.Lp2_wk_done:
    ldr  x16, =d10_nkeys
    str  xzr, [x16]
    ldr  x16, =d10_pqn
    str  xzr, [x16]
    ldr  x9, =d10_bucket_ptr
    ldr  x9, [x9]
    ldr  x10, =1000002
.Lp2_clr_bucket:
    stp  wzr, wzr, [x9], #8
    subs x10, x10, #1
    b.ne .Lp2_clr_bucket
    adrp x0, d10_wkey
    add  x0, x0, :lo12:d10_wkey
    mov  x1, x19
    mov  x2, #0
    bl   .Ld10_probe
    str  w0, [sp, #D10_L_STARTID]
    /* initial heuristic = max pdist over start positions */
    mov  x22, #0                 /* sh */
    mov  x23, #1
.Lp2_h0:
    cmp  x23, x19
    b.hi .Lp2_h0_done
    adrp x9, d10_start
    add  x9, x9, :lo12:d10_start
    ldr  w24, [x9, x23, lsl #2]
    adrp x9, d10_pdist
    add  x9, x9, :lo12:d10_pdist
    ldr  w25, [x9, x24, lsl #2]
    cmp  w25, w22
    b.le 1f
    mov  w22, w25
1:  add  x23, x23, #1
    b    .Lp2_h0
.Lp2_h0_done:
    ldr  w0, [sp, #D10_L_STARTID]
    mov  w1, w22
    bl   .Ld10_pq_push
    mov  w9, #-1
    str  w9, [sp, #D10_L_ANS]
    str  wzr, [sp, #D10_L_DONE]
    str  xzr, [sp, #D10_L_NODES]
.Lp2_astar:
    ldr  x9, =d10_pqn
    ldr  x9, [x9]
    cmp  x9, #0
    b.le .Lp2_astar_done
    ldr  w9, [sp, #D10_L_DONE]
    cbnz w9, .Lp2_astar_done
    bl   .Ld10_pq_pop
    str  w0, [sp, #D10_L_CF]
    str  w1, [sp, #D10_L_CID]
    ldr  x9, [sp, #D10_L_NODES]
    add  x9, x9, #1
    str  x9, [sp, #D10_L_NODES]
    ldr  x10, =5000000
    udiv x11, x9, x10
    msub x12, x11, x10, x9
    cbnz x12, .Lp2_notick
    adrp x0, d10_tickbuf
    add  x0, x0, :lo12:d10_tickbuf
    adrp x1, d10_tick_nodes
    add  x1, x1, :lo12:d10_tick_nodes
    bl   rt_append_cstr
    mov  x1, x9
    bl   rt_append_i64
    adrp x1, d10_tick_nkeys
    add  x1, x1, :lo12:d10_tick_nkeys
    bl   rt_append_cstr
    ldr  x1, =d10_nkeys
    ldr  x1, [x1]
    bl   rt_append_i64
    adrp x1, d10_tickbuf
    add  x1, x1, :lo12:d10_tickbuf
    sub  x2, x0, x1
    mov  x0, x1
    mov  x1, x2
    bl   rt_err_line
.Lp2_notick:
    ldr  w9, [sp, #D10_L_CID]
    ldr  x10, =d10_kpos_ptr
    ldr  x10, [x10]
    mov  x11, #68
    mul  x9, x9, x11
    add  x10, x10, x9
    mov  x12, #1
.Lp2_load:
    cmp  x12, #17
    b.hi .Lp2_load_done
    sub  x13, x12, #1
    ldr  w14, [x10, x13, lsl #2]
    adrp x15, d10_ss
    add  x15, x15, :lo12:d10_ss
    str  w14, [x15, x12, lsl #2]
    add  x12, x12, #1
    b    .Lp2_load
.Lp2_load_done:
    adrp x9, d10_ss
    add  x9, x9, :lo12:d10_ss
    ldr  w9, [x9, #4]            /* ss[1] = count */
    str  w9, [sp, #D10_L_CNT]
    mov  x22, #0                 /* hval */
    mov  x23, #1                 /* i */
.Lp2_hv:
    ldr  w9, [sp, #D10_L_CNT]
    cmp  w23, w9
    b.gt .Lp2_hv_done
    adrp x10, d10_ss
    add  x10, x10, :lo12:d10_ss
    add  x12, x23, #1
    ldr  w11, [x10, x12, lsl #2] /* ss[i+1] */
    adrp x10, d10_pdist
    add  x10, x10, :lo12:d10_pdist
    ldr  w12, [x10, x11, lsl #2]
    cmp  w12, w22
    b.le 1f
    mov  w22, w12
1:  add  x23, x23, #1
    b    .Lp2_hv
.Lp2_hv_done:
    ldr  w9, [sp, #D10_L_CF]
    sub  w9, w9, w22             /* gcur = cf - hval */
    str  w9, [sp, #D10_L_GCUR]
    ldr  w10, [sp, #D10_L_CID]
    ldr  x11, =d10_kgscore_ptr
    ldr  x11, [x11]
    ldr  w12, [x11, x10, lsl #2]
    cmp  w12, w9
    b.ne .Lp2_astar
    ldr  w9, [sp, #D10_L_CNT]
    cmp  w9, w20
    b.ne .Lp2_notgoal
    mov  x22, #1
.Lp2_iseq_loop:
    ldr  w9, [sp, #D10_L_CNT]
    cmp  w22, w9
    b.gt .Lp2_isgoal
    adrp x10, d10_ss
    add  x10, x10, :lo12:d10_ss
    add  x11, x22, #1
    ldr  w12, [x10, x11, lsl #2]
    adrp x10, d10_glist
    add  x10, x10, :lo12:d10_glist
    ldr  w13, [x10, x22, lsl #2]
    cmp  w12, w13
    b.ne .Lp2_notgoal
    add  x22, x22, #1
    b    .Lp2_iseq_loop
.Lp2_isgoal:
    ldr  w9, [sp, #D10_L_GCUR]
    str  w9, [sp, #D10_L_ANS]
    mov  w9, #1
    str  w9, [sp, #D10_L_DONE]
    b    .Lp2_astar
.Lp2_notgoal:
    ldr  w9, [sp, #D10_L_GCUR]
    add  w9, w9, #1
    str  w9, [sp, #D10_L_G]
    mov  x22, #1                 /* d = 1..4 */
.Lp2_dir:
    cmp  x22, #4
    b.hi .Lp2_astar
    sub  x23, x22, #1
    adrp x9, d10_dy
    add  x9, x9, :lo12:d10_dy
    ldrsb w0, [x9, x23]
    str  w0, [sp, #D10_L_DY]
    adrp x9, d10_dx
    add  x9, x9, :lo12:d10_dx
    ldrsb w1, [x9, x23]
    str  w1, [sp, #D10_L_DX]
    mov  x24, #1                 /* i = 1..cnt */
.Lp2_pred:
    ldr  w9, [sp, #D10_L_CNT]
    cmp  w24, w9
    b.gt .Lp2_pred_done
    adrp x10, d10_ss
    add  x10, x10, :lo12:d10_ss
    add  x11, x24, #1
    ldr  w25, [x10, x11, lsl #2]
    str  w25, [sp, #D10_L_PVAL]
    lsr  w26, w25, #9
    and  w27, w25, #511
    ldr  w9, [sp, #D10_L_DY]
    add  w26, w26, w9
    ldr  w9, [sp, #D10_L_DX]
    add  w27, w27, w9
    lsl  w9, w26, #9
    add  w9, w9, w27
    str  w9, [sp, #D10_L_NP]
    mov  w28, #0
    cmp  w26, #1
    b.lt .Lp2_okdone
    cmp  w26, w21
    b.gt .Lp2_okdone
    cmp  w27, #1
    b.lt .Lp2_okdone
    adrp x10, d10_rowlens
    add  x10, x10, :lo12:d10_rowlens
    ldr  x9, [x10, x26, lsl #3]
    mov  w10, w9
    cmp  w27, w10
    b.gt .Lp2_okdone
    ldr  w9, [sp, #D10_L_NP]
    adrp x10, d10_pass
    add  x10, x10, :lo12:d10_pass
    ldrb w10, [x10, x9]
    cmp  w10, #1
    b.ne .Lp2_okdone
    mov  w28, #1
.Lp2_okdone:
    mov  x23, #0                 /* occupied */
    mov  x25, #1
.Lp2_occ:
    ldr  w9, [sp, #D10_L_CNT]
    cmp  w25, w9
    b.gt .Lp2_occ_done
    adrp x10, d10_ss
    add  x10, x10, :lo12:d10_ss
    add  x11, x25, #1
    ldr  w10, [x10, x11, lsl #2]
    ldr  w9, [sp, #D10_L_NP]
    cmp  w10, w9
    b.ne 1f
    mov  x23, #1
1:  add  x25, x25, #1
    b    .Lp2_occ
.Lp2_occ_done:
    cbz  w28, .Lp2_keep
    cbnz w23, .Lp2_keep
    adrp x10, d10_ns
    add  x10, x10, :lo12:d10_ns
    ldr  w9, [sp, #D10_L_NP]
    str  w9, [x10, x24, lsl #2]
    b    .Lp2_pred_next
.Lp2_keep:
    adrp x10, d10_ns
    add  x10, x10, :lo12:d10_ns
    ldr  w9, [sp, #D10_L_PVAL]
    str  w9, [x10, x24, lsl #2]
.Lp2_pred_next:
    add  x24, x24, #1
    b    .Lp2_pred
.Lp2_pred_done:
    str  w22, [sp, #D10_L_D]
    mov  x22, #2                 /* insertion sort a = 2..cnt */
.Lp2_isort_a:
    ldr  w9, [sp, #D10_L_CNT]
    cmp  w22, w9
    b.gt .Lp2_isort_done
    adrp x10, d10_ns
    add  x10, x10, :lo12:d10_ns
    ldr  w23, [x10, x22, lsl #2] /* v */
    mov  x24, x22                /* j */
.Lp2_isort_j:
    cmp  x24, #1
    b.le .Lp2_isort_place
    adrp x10, d10_ns
    add  x10, x10, :lo12:d10_ns
    sub  x11, x24, #1
    ldr  w25, [x10, x11, lsl #2]
    cmp  w25, w23
    b.le .Lp2_isort_place
    str  w25, [x10, x24, lsl #2]
    sub  x24, x24, #1
    b    .Lp2_isort_j
.Lp2_isort_place:
    adrp x10, d10_ns
    add  x10, x10, :lo12:d10_ns
    str  w23, [x10, x24, lsl #2]
    add  x22, x22, #1
    b    .Lp2_isort_a
.Lp2_isort_done:
    adrp x0, d10_ns
    add  x0, x0, :lo12:d10_ns
    ldr  w1, [sp, #D10_L_CNT]
    ldr  w2, [sp, #D10_L_G]
    bl   .Ld10_probe
    str  w0, [sp, #D10_L_NID]
    ldr  x9, =d10_p2_status
    ldr  w9, [x9]
    cbz  w9, .Lp2_dir_next
    mov  x22, #0                 /* fh */
    mov  x23, #1
.Lp2_fh:
    ldr  w9, [sp, #D10_L_CNT]
    cmp  w23, w9
    b.gt .Lp2_fh_done
    adrp x10, d10_ns
    add  x10, x10, :lo12:d10_ns
    ldr  w11, [x10, x23, lsl #2]
    adrp x10, d10_pdist
    add  x10, x10, :lo12:d10_pdist
    ldr  w12, [x10, x11, lsl #2]
    cmp  w12, w22
    b.le 1f
    mov  w22, w12
1:  add  x23, x23, #1
    b    .Lp2_fh
.Lp2_fh_done:
    ldr  w0, [sp, #D10_L_NID]
    ldr  w1, [sp, #D10_L_G]
    add  w1, w1, w22
    bl   .Ld10_pq_push
.Lp2_dir_next:
    ldr  w22, [sp, #D10_L_D]
    add  x22, x22, #1
    b    .Lp2_dir
.Lp2_astar_done:
    ldr  w9, [sp, #D10_L_ANS]
    cmp  w9, #-1
    b.ne .Lp2_have_ans
    adrp x0, d10_msg_unreach2
    add  x0, x0, :lo12:d10_msg_unreach2
    mov  x1, #d10_len_unreach2
    bl   rt_die
.Lp2_have_ans:
    ldr  w10, [sp, #D10_L_ANS]
    sxtw x10, w10
    ldr  x11, =d10_product
    ldr  x11, [x11]
    mul  x11, x11, x10
    ldr  x16, =d10_product
    str  x11, [x16]
    ldr  x16, =d10_nrows
    str  xzr, [x16]
.Lp2_ret:
    ldp  x27, x28, [sp, #80]
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #320
    ret

/* ------------------------------------------------------------------ */
/* solve_10_1: parse blank-line separated regions, compute each region's
   minimum robot-to-shelter assignment cost via subset DP and multiply the
   per-region answers.  x0=raw, x1=len; returns x0 -> rt_resbuf. */
.global solve_10_1
.type solve_10_1, %function
solve_10_1:
    stp  x29, x30, [sp, #-48]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    mov  x19, x0
    mov  x20, x1
    ldr  x0, =2162688            /* 33 * 8192 * 8 dp table */
    bl   rt_alloc
    ldr  x16, =d10_dp_ptr
    str  x0, [x16]
    mov  x9, #1
    ldr  x16, =d10_product
    str  x9, [x16]
    ldr  x16, =d10_nrows
    str  xzr, [x16]
    mov  x21, #0                 /* i */
.Ls1_parse_loop:
    cmp  x21, x20
    b.hs .Ls1_parse_done
    mov  x22, x21
.Ls1_find_nl:
    cmp  x22, x20
    b.hs .Ls1_found
    ldrb w9, [x19, x22]
    cmp  w9, #'\n'
    b.eq .Ls1_found
    add  x22, x22, #1
    b    .Ls1_find_nl
.Ls1_found:
    add  x10, x19, x21
    sub  x11, x22, x21
    mov  x9, x11
.Ls1_trim:
    cbz  x9, .Ls1_blank
    sub  x12, x9, #1
    ldrb w13, [x10, x12]
    cmp  w13, #0x20
    b.eq .Ls1_trim_dec
    cmp  w13, #0x09
    b.eq .Ls1_trim_dec
    cmp  w13, #0x0d
    b.eq .Ls1_trim_dec
    b    .Ls1_nonblank
.Ls1_trim_dec:
    sub  x9, x9, #1
    b    .Ls1_trim
.Ls1_blank:
    bl   .Ld10_p1_flush
    b    .Ls1_next
.Ls1_nonblank:
    ldr  x23, =d10_nrows
    ldr  x23, [x23]
    add  x23, x23, #1
    ldr  x16, =d10_nrows
    str  x23, [x16]
    adrp x12, d10_rows_ptrs
    add  x12, x12, :lo12:d10_rows_ptrs
    str  x10, [x12, x23, lsl #3]
    adrp x12, d10_rowlens
    add  x12, x12, :lo12:d10_rowlens
    str  x11, [x12, x23, lsl #3]
.Ls1_next:
    add  x21, x22, #1
    b    .Ls1_parse_loop
.Ls1_parse_done:
    bl   .Ld10_p1_flush
    bl   rt_reset
    ldr  x0, =d10_product
    ldr  x0, [x0]
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #48
    ret

/* solve_10_2: parse the broadcast-mode regions into packed coordinates
   and run the joint A* search over robots' sorted positions; flush writes
   the product of per-region minimum turn counts into rt_resbuf.
   x0=raw, x1=len; returns x0 -> rt_resbuf. */
.global solve_10_2
.type solve_10_2, %function
solve_10_2:
    stp  x29, x30, [sp, #-64]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    mov  x19, x0
    mov  x20, x1
    ldr  x0, =3400000068         /* kpos: 50000001 rows * 68 bytes */
    bl   rt_alloc
    ldr  x16, =d10_kpos_ptr
    str  x0, [x16]
    ldr  x0, =200000004
    bl   rt_alloc
    ldr  x16, =d10_knext_ptr
    str  x0, [x16]
    ldr  x0, =200000004
    bl   rt_alloc
    ldr  x16, =d10_kgscore_ptr
    str  x0, [x16]
    ldr  x0, =8000016
    bl   rt_alloc
    ldr  x16, =d10_bucket_ptr
    str  x0, [x16]
    ldr  x0, =160000004
    bl   rt_alloc
    ldr  x16, =d10_pjid_ptr
    str  x0, [x16]
    ldr  x0, =160000004
    bl   rt_alloc
    ldr  x16, =d10_pjf_ptr
    str  x0, [x16]
    mov  x9, #1
    ldr  x16, =d10_product
    str  x9, [x16]
    ldr  x16, =d10_nrows
    str  xzr, [x16]
    mov  x21, #0                 /* i */
.Ls2_parse_loop:
    cmp  x21, x20
    b.hs .Ls2_parse_done
    mov  x22, x21
.Ls2_find_nl:
    cmp  x22, x20
    b.hs .Ls2_found
    ldrb w9, [x19, x22]
    cmp  w9, #'\n'
    b.eq .Ls2_found
    add  x22, x22, #1
    b    .Ls2_find_nl
.Ls2_found:
    add  x10, x19, x21
    sub  x11, x22, x21
    mov  x9, x11
.Ls2_trim:
    cbz  x9, .Ls2_blank
    sub  x12, x9, #1
    ldrb w13, [x10, x12]
    cmp  w13, #0x20
    b.eq .Ls2_trim_dec
    cmp  w13, #0x09
    b.eq .Ls2_trim_dec
    cmp  w13, #0x0d
    b.eq .Ls2_trim_dec
    b    .Ls2_nonblank
.Ls2_trim_dec:
    sub  x9, x9, #1
    b    .Ls2_trim
.Ls2_blank:
    bl   .Ld10_p2_flush
    b    .Ls2_next
.Ls2_nonblank:
    ldr  x23, =d10_nrows
    ldr  x23, [x23]
    add  x23, x23, #1
    ldr  x16, =d10_nrows
    str  x23, [x16]
    adrp x12, d10_rows_ptrs
    add  x12, x12, :lo12:d10_rows_ptrs
    str  x10, [x12, x23, lsl #3]
    adrp x12, d10_rowlens
    add  x12, x12, :lo12:d10_rowlens
    str  x11, [x12, x23, lsl #3]
.Ls2_next:
    add  x21, x22, #1
    b    .Ls2_parse_loop
.Ls2_parse_done:
    bl   .Ld10_p2_flush
    bl   rt_reset
    ldr  x0, =d10_product
    ldr  x0, [x0]
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #64
    ret

.section .note.GNU-stack,"",%progbits
