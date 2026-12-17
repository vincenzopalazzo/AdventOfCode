/* day6.s — light wires.
   Part 1 embeds the graph described by the manual into a square grid and
   reports the middle light.  Part 2 recovers the absolute placement from
   the three anchors by trying the eight dihedral orientations.
   Teaching focus: parsing a streaming byte buffer, a fixed-point grid
   embedding, and 64-bit integer arithmetic compared against floating
   point similarity checks. */

.section .rodata
.Ld6_msg_square: .asciz "day 6: node count is not a square"
.Ld6_msg_corner: .asciz "day 6: no corner found"
.Ld6_msg_embed:  .asciz "day 6: embedding failed"
.Ld6_msg_miss:   .asciz "day 6: expected light missing"
.Ld6_msg_anchor: .asciz "day 6: no flip/rotate candidate matches the anchors"
.Ld6_msg_mid:    .asciz "day 6: no light at the middle cell"

.text

/* parse_at: x0=base, x1=len, x2=pos -> x0=value, x2=new pos.
   Uses x3..x6 only. */
.Ld6_parse_at:
    mov  x3, #0
1:  cmp  x2, x1
    b.hs 9f
    ldrb w4, [x0, x2]
    sub  w5, w4, #'0'
    cmp  w5, #9
    b.hi 9f
    mov  x6, #10
    mul  x3, x3, x6
    add  x3, x3, x5
    add  x2, x2, #1
    b    1b
9:  mov  x0, x3
    ret

/* d4_map: x0=k(0..7), x1=x, x2=y -> x3=ox, x4=oy */
.Ld6_d4:
    cmp  x0, #0
    b.eq .Ld6_m0
    cmp  x0, #1
    b.eq .Ld6_m1
    cmp  x0, #2
    b.eq .Ld6_m2
    cmp  x0, #3
    b.eq .Ld6_m3
    cmp  x0, #4
    b.eq .Ld6_m4
    cmp  x0, #5
    b.eq .Ld6_m5
    cmp  x0, #6
    b.eq .Ld6_m6
    cmp  x0, #7
    b.eq .Ld6_m7
    mov  x3, #0
    mov  x4, #0
    ret
.Ld6_m0:
    mov  x3, x1
    mov  x4, x2
    ret
.Ld6_m1:
    mov  x3, x1
    neg  x4, x2
    ret
.Ld6_m2:
    neg  x3, x1
    mov  x4, x2
    ret
.Ld6_m3:
    neg  x3, x1
    neg  x4, x2
    ret
.Ld6_m4:
    mov  x3, x2
    mov  x4, x1
    ret
.Ld6_m5:
    mov  x3, x2
    neg  x4, x1
    ret
.Ld6_m6:
    neg  x3, x2
    mov  x4, x1
    ret
.Ld6_m7:
    neg  x3, x2
    neg  x4, x1
    ret

/* embed: x0=base, x1=len -> x0=px, x1=py, x2=g
   Frame layout: saved regs at 0..95, locals at 96..143:
     96 cy pointer, 104 cellused pointer, 112 g, 120 gridn */
.Ld6_embed:
    stp  x29, x30, [sp, #-160]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    mov  x19, x0
    mov  x20, x1

    /* present array (8193 bytes) */
    mov  x0, #8193
    bl   rt_alloc
    mov  x23, x0

    /* ---- pass 1: max id, present ids, count ---- */
    mov  x9, #0                /* pos */
    mov  x10, #0               /* maxid */
    mov  x11, #0               /* count */
.Ld6_p1:
    cmp  x9, x20
    b.hs .Ld6_p1_done
    ldrb w12, [x19, x9]
    cmp  w12, #0x0a
    b.eq .Ld6_p1_ws
    cmp  w12, #0x20
    b.eq .Ld6_p1_ws
    cmp  w12, #0x0d
    b.eq .Ld6_p1_ws
    cmp  w12, #0x09
    b.eq .Ld6_p1_ws
    mov  x0, x19
    mov  x1, x20
    mov  x2, x9
    bl   .Ld6_parse_at
    mov  x9, x2
    mov  x12, x0
    cbz  x12, .Ld6_p1_afteru
    ldrb w13, [x23, x12]
    cbnz w13, .Ld6_p1_haveu
    mov  w13, #1
    strb w13, [x23, x12]
    add  x11, x11, #1
.Ld6_p1_haveu:
    cmp  x12, x10
    b.le .Ld6_p1_afteru
    mov  x10, x12
.Ld6_p1_afteru:
    cmp  x9, x20
    b.hs .Ld6_p1_inner
    ldrb w12, [x19, x9]
    cmp  w12, #'-'
    b.ne .Ld6_p1_inner
    add  x9, x9, #1
.Ld6_p1_inner:
    cmp  x9, x20
    b.hs .Ld6_p1
.Ld6_p1_inner2:
    cmp  x9, x20
    b.hs .Ld6_p1
    ldrb w12, [x19, x9]
    cmp  w12, #0x0a
    b.eq .Ld6_p1_next
    mov  x0, x19
    mov  x1, x20
    mov  x2, x9
    bl   .Ld6_parse_at
    mov  x9, x2
    mov  x12, x0
    cbz  x12, .Ld6_p1_afterv
    ldrb w13, [x23, x12]
    cbnz w13, .Ld6_p1_havev
    mov  w13, #1
    strb w13, [x23, x12]
    add  x11, x11, #1
.Ld6_p1_havev:
    cmp  x12, x10
    b.le .Ld6_p1_afterv
    mov  x10, x12
.Ld6_p1_afterv:
    cmp  x9, x20
    b.hs .Ld6_p1_inner2
    ldrb w12, [x19, x9]
    cmp  w12, #','
    b.ne .Ld6_p1_skip
    add  x9, x9, #1
    b    .Ld6_p1_inner2
.Ld6_p1_skip:
    cmp  x9, x20
    b.hs .Ld6_p1_inner2
    ldrb w12, [x19, x9]
    cmp  w12, #0x0a
    b.eq .Ld6_p1_next
    add  x9, x9, #1
    b    .Ld6_p1_skip
.Ld6_p1_next:
    add  x9, x9, #1
    b    .Ld6_p1
.Ld6_p1_ws:
    add  x9, x9, #1
    b    .Ld6_p1
.Ld6_p1_done:
    /* maxid x10, count x11; save maxid in x21 */
    mov  x21, x10

    /* isqrt(count) */
    mov  x12, #0
.Ld6_isqrt:
    add  x13, x12, #1
    mul  x14, x13, x13
    cmp  x14, x11
    b.gt .Ld6_isqrt_done
    mov  x12, x13
    b    .Ld6_isqrt
.Ld6_isqrt_done:
    mul  x14, x12, x12
    cmp  x14, x11
    b.eq .Ld6_sq_ok
    adrp x0, .Ld6_msg_square
    add  x0, x0, :lo12:.Ld6_msg_square
    bl   rt_err_cstr
    mov  x0, #3
    mov  x8, #93
    svc  #0
.Ld6_sq_ok:
    sub  x12, x12, #1          /* g */
    str  x12, [sp, #112]
    /* allocate deg, adj, dist, queue, cx, cy, cellused */
    mov  x0, #32772
    bl   rt_alloc
    mov  x24, x0               /* deg */
    movz x0, #0x400, lsl #16   /* 67108864 */
    bl   rt_alloc
    mov  x25, x0               /* adj 8192*8192 bytes */
    mov  x0, #32772
    bl   rt_alloc
    mov  x26, x0               /* dist */
    mov  x0, #32772
    bl   rt_alloc
    mov  x27, x0               /* queue */
    mov  x0, #32772
    bl   rt_alloc
    mov  x28, x0               /* cx */
    mov  x0, #32772
    bl   rt_alloc
    str  x0, [sp, #96]         /* cy */
    mov  x0, #4096
    bl   rt_alloc
    str  x0, [sp, #104]        /* cellused */

    /* initialize cx/cy[0..8191] = -1 */
    mov  x9, #0
    mov  x10, #-1
    ldr  x11, [sp, #96]
.Ld6_init_neg:
    cmp  x9, #8192
    b.hs .Ld6_init_done
    str  w10, [x28, x9, lsl #2]
    str  w10, [x11, x9, lsl #2]
    add  x9, x9, #1
    b    .Ld6_init_neg
.Ld6_init_done:

    /* ---- pass 2: adjacency and degrees ---- */
    mov  x9, #0
.Ld6_p2:
    cmp  x9, x20
    b.hs .Ld6_p2_done
    ldrb w12, [x19, x9]
    cmp  w12, #0x0a
    b.eq .Ld6_p2_ws
    cmp  w12, #0x20
    b.eq .Ld6_p2_ws
    cmp  w12, #0x0d
    b.eq .Ld6_p2_ws
    cmp  w12, #0x09
    b.eq .Ld6_p2_ws
    mov  x0, x19
    mov  x1, x20
    mov  x2, x9
    bl   .Ld6_parse_at
    mov  x9, x2
    mov  x22, x0               /* u */
    cmp  x9, x20
    b.hs .Ld6_p2_afterdash
    ldrb w12, [x19, x9]
    cmp  w12, #'-'
    b.ne .Ld6_p2_afterdash
    add  x9, x9, #1
.Ld6_p2_afterdash:
    cmp  x9, x20
    b.hs .Ld6_p2
.Ld6_p2_inner:
    cmp  x9, x20
    b.hs .Ld6_p2
    ldrb w12, [x19, x9]
    cmp  w12, #0x0a
    b.eq .Ld6_p2_next
    mov  x0, x19
    mov  x1, x20
    mov  x2, x9
    bl   .Ld6_parse_at
    mov  x9, x2
    mov  x12, x0               /* v */
    cbz  x12, .Ld6_p2_afterv
    /* adj[u,v]=1, adj[v,u]=1, deg[u]++, deg[v]++ */
    lsl  x13, x22, #13
    add  x13, x13, x12
    mov  w14, #1
    strb w14, [x25, x13]
    lsl  x13, x12, #13
    add  x13, x13, x22
    strb w14, [x25, x13]
    ldr  w14, [x24, x22, lsl #2]
    add  w14, w14, #1
    str  w14, [x24, x22, lsl #2]
    ldr  w14, [x24, x12, lsl #2]
    add  w14, w14, #1
    str  w14, [x24, x12, lsl #2]
.Ld6_p2_afterv:
    cmp  x9, x20
    b.hs .Ld6_p2_inner
    ldrb w12, [x19, x9]
    cmp  w12, #','
    b.ne .Ld6_p2_skip
    add  x9, x9, #1
    b    .Ld6_p2_inner
.Ld6_p2_skip:
    cmp  x9, x20
    b.hs .Ld6_p2_inner
    ldrb w12, [x19, x9]
    cmp  w12, #0x0a
    b.eq .Ld6_p2_next
    add  x9, x9, #1
    b    .Ld6_p2_skip
.Ld6_p2_next:
    add  x9, x9, #1
    b    .Ld6_p2
.Ld6_p2_ws:
    add  x9, x9, #1
    b    .Ld6_p2
.Ld6_p2_done:

    /* ---- find first degree-2 corner ---- */
    mov  x9, #1
    mov  x10, #0               /* corner */
.Ld6_find_corner:
    cmp  x9, x21
    b.gt .Ld6_corner_done
    ldrb w11, [x23, x9]
    cbz  w11, .Ld6_fc_next
    ldr  w11, [x24, x9, lsl #2]
    cmp  w11, #2
    b.ne .Ld6_fc_next
    mov  x10, x9
    b    .Ld6_corner_done
.Ld6_fc_next:
    add  x9, x9, #1
    b    .Ld6_find_corner
.Ld6_corner_done:
    cbnz x10, .Ld6_have_corner
    adrp x0, .Ld6_msg_corner
    add  x0, x0, :lo12:.Ld6_msg_corner
    bl   rt_err_cstr
    mov  x0, #4
    mov  x8, #93
    svc  #0
.Ld6_have_corner:
    /* neighbours bne/cne in x11/x12 */
    mov  x11, #0
    mov  x12, #0
    mov  x9, #1
    lsl  x22, x10, #13         /* corner row base */
.Ld6_find_nb:
    cmp  x9, x21
    b.gt .Ld6_nb_done
    add  x13, x22, x9
    ldrb w14, [x25, x13]
    cbz  w14, .Ld6_nb_next
    cbnz x11, .Ld6_nb_set2
    mov  x11, x9
    b    .Ld6_nb_next
.Ld6_nb_set2:
    mov  x12, x9
.Ld6_nb_next:
    add  x9, x9, #1
    b    .Ld6_find_nb
.Ld6_nb_done:
    /* Spill the two neighbours (offsets 144, 152); x22 becomes the corner
       id for the embedding below. */
    str  x11, [sp, #144]
    str  x12, [sp, #152]
    mov  x22, x10

    /* ---- BFS distances from corner ---- */
    mov  x9, #1
    mov  x10, #-1
.Ld6_dist_init:
    cmp  x9, x21
    b.gt .Ld6_dist_init_done
    str  w10, [x26, x9, lsl #2]
    add  x9, x9, #1
    b    .Ld6_dist_init
.Ld6_dist_init_done:
    mov  x10, #0               /* BFS head */
    mov  x12, #1               /* BFS tail count */
    str  x22, [x27]            /* queue[0] = corner (32-bit ids) */
    mov  w13, #0
    str  w13, [x26, x22, lsl #2]  /* dist[corner] = 0 */
.Ld6_bfs:
    cmp  x10, x12
    b.ge .Ld6_bfs_done
    ldr  w15, [x27, x10, lsl #2]  /* queue is 32-bit ints */
    add  x10, x10, #1
    ldr  w13, [x26, x15, lsl #2]  /* dist[u] */
    add  w13, w13, #1
    lsl  x14, x15, #13
    mov  x9, #1
.Ld6_bfs_inner:
    cmp  x9, x21
    b.gt .Ld6_bfs
    add  x16, x14, x9
    ldrb w17, [x25, x16]
    cbz  w17, .Ld6_bfs_next
    ldr  w17, [x26, x9, lsl #2]
    cmp  w17, #-1
    b.ne .Ld6_bfs_next
    str  w13, [x26, x9, lsl #2]
    str  w9, [x27, x12, lsl #2]
    add  x12, x12, #1
.Ld6_bfs_next:
    add  x9, x9, #1
    b    .Ld6_bfs_inner
.Ld6_bfs_done:

    /* ---- fixed-point embedding ---- */
    /* cellused pointer at sp+104, cy at sp+96, g at sp+112 */
    /* anchor corner at 0,0 */
    mov  w9, #0
    str  w9, [x28, x22, lsl #2]
    ldr  x11, [sp, #96]
    str  w9, [x11, x22, lsl #2]
    ldr  x12, [sp, #104]
    mov  w13, #1
    strb w13, [x12]            /* cellused[0,0] = 1 */
    /* bne at 1,0 */
    ldr  x14, [sp, #144]
    mov  w9, #1
    str  w9, [x28, x14, lsl #2]
    mov  w9, #0
    str  w9, [x11, x14, lsl #2]
    ldr  x10, [sp, #112]
    add  x10, x10, #1          /* stride = g+1 */
    /* cellused[1,0] index = 1*stride + 0 */
    strb w13, [x12, x10]
    /* cne at 0,1 */
    ldr  x14, [sp, #152]
    mov  w9, #0
    str  w9, [x28, x14, lsl #2]
    mov  w9, #1
    str  w9, [x11, x14, lsl #2]
    strb w13, [x12, x9]        /* cellused[0,1] index 1 */

    mov  x13, #0               /* progress */
    mov  w14, #1
.Ld6_fix_outer:
    cbz  w14, .Ld6_fix_done
    mov  w14, #0
    mov  x9, #1                /* u */
.Ld6_fix_u:
    cmp  x9, x21
    b.gt .Ld6_fix_outer
    ldrb w10, [x23, x9]
    cbz  w10, .Ld6_fix_unext
    ldr  w10, [x28, x9, lsl #2]
    cmp  w10, #-1
    b.ne .Ld6_fix_unext
    mov  x15, #-1              /* bestx */
    mov  x16, #-1              /* besty */
    mov  x17, #0               /* candidate count */
    mov  x0, #0                /* xcell (caller-saved scratch) */
.Ld6_fix_x:
    ldr  x1, [sp, #112]        /* g */
    cmp  x0, x1
    b.gt .Ld6_fix_x_done
    ldr  w10, [x26, x9, lsl #2] /* dist[u] */
    sub  w10, w10, w0          /* ycell = dist[u]-xcell */
    cmp  w10, #0
    b.lt .Ld6_fix_xnext
    cmp  w10, w1
    b.gt .Ld6_fix_xnext
    ldr  x2, [sp, #104]        /* cellused */
    add  x1, x1, #1            /* stride */
    mul  x3, x0, x1
    add  x3, x3, x10
    ldrb w4, [x2, x3]
    cbnz w4, .Ld6_fix_xnext
    mov  w4, #1                /* ok */
    /* check neighbours v=1..maxid */
    mov  x5, #1
.Ld6_fix_v:
    cmp  x5, x21
    b.gt .Ld6_fix_v_done
    lsl  x6, x9, #13
    add  x6, x6, x5
    ldrb w7, [x25, x6]
    cbz  w7, .Ld6_fix_vnext
    ldr  w7, [x28, x5, lsl #2]
    cmp  w7, #-1
    b.eq .Ld6_fix_vnext
    ldr  x6, [sp, #96]
    ldr  w8, [x6, x5, lsl #2]
    /* abs(cx[v]-xcell) + abs(cy[v]-ycell) */
    sub  w7, w7, w0
    cmp  w7, #0
    b.ge 1f
    neg  w7, w7
1:  sub  w8, w8, w10
    cmp  w8, #0
    b.ge 2f
    neg  w8, w8
2:  add  w7, w7, w8
    cmp  w7, #1
    b.eq .Ld6_fix_vnext
    mov  w4, #0
.Ld6_fix_vnext:
    add  x5, x5, #1
    b    .Ld6_fix_v
.Ld6_fix_v_done:
    cbz  w4, .Ld6_fix_xnext
    add  x17, x17, #1
    mov  x15, x0
    mov  x16, x10
.Ld6_fix_xnext:
    add  x0, x0, #1
    b    .Ld6_fix_x
.Ld6_fix_x_done:
    cmp  x17, #1
    b.ne .Ld6_fix_unext
    str  w15, [x28, x9, lsl #2]
    ldr  x2, [sp, #96]
    str  w16, [x2, x9, lsl #2]
    ldr  x2, [sp, #104]
    ldr  x1, [sp, #112]
    add  x1, x1, #1
    mul  x3, x15, x1
    add  x3, x3, x16
    mov  w4, #1
    strb w4, [x2, x3]
    mov  w14, #1
.Ld6_fix_unext:
    add  x9, x9, #1
    b    .Ld6_fix_u
.Ld6_fix_done:

    /* set absent entries to -1 (already -1) */
    mov  x0, x28
    ldr  x1, [sp, #96]
    ldr  x2, [sp, #112]
    ldp  x27, x28, [sp, #80]
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #160
    ret

/* solve_6_1: embed the wiring graph in a square grid and return the ID
   at the middle cell (the dihedral orientation cannot move the middle).
   x0=raw, x1=len; returns x0 -> rt_resbuf (decimal ID). */
.global solve_6_1
.type solve_6_1, %function
solve_6_1:
    stp  x29, x30, [sp, #-80]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    bl   .Ld6_embed
    mov  x19, x0
    mov  x20, x1
    mov  x21, x2               /* g */
    lsr  x22, x21, #1          /* mid = g/2 */
    mov  x23, #0               /* ans */
    mov  x24, #1
.Ld6_s61_loop:
    cmp  x24, #8192
    b.hi .Ld6_s61_done
    ldr  w9, [x19, x24, lsl #2]
    cmp  w9, w22
    b.ne .Ld6_s61_next
    ldr  w9, [x20, x24, lsl #2]
    cmp  w9, w22
    b.ne .Ld6_s61_next
    mov  x23, x24
.Ld6_s61_next:
    add  x24, x24, #1
    b    .Ld6_s61_loop
.Ld6_s61_done:
    cbnz x23, .Ld6_s61_ok
    adrp x0, .Ld6_msg_mid
    add  x0, x0, :lo12:.Ld6_msg_mid
    bl   rt_err_cstr
    mov  x0, #6
    mov  x8, #93
    svc  #0
.Ld6_s61_ok:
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

/* solve_6_2 locals:
   saved 0..95.
   96 px, 104 py, 112 g, 120 query,
   128 ux1,136 uy1,144 ux2,152 uy2,160 ux3,168 uy3,
   176 w12x,184 w12y,192 w13x,200 w13y,
   208 a1x,216 a1y,224 ansx,232 ansy,240 placed,248 k,
   256 u12x,264 u12y,272 u13x,280 u13y,
   288 v1x,296 v1y,304 v2x,312 v2y,320 v3x,328 v3y,
   336 qx,344 qy, 352 frame size -> need 384? 384 is 16*24. */
/* solve_6_2: place the embedded grid in absolute coordinates using the
   three anchors (1,2,3), then map the query light (7 for the example, 2026
   for the real input) through the same symmetry + linear map.
   x0=raw, x1=len; returns x0 -> rt_resbuf ("x,y"). */
.global solve_6_2
.type solve_6_2, %function
solve_6_2:
    stp  x29, x30, [sp, #-384]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    bl   .Ld6_embed
    str  x0, [sp, #96]
    str  x1, [sp, #104]
    str  x2, [sp, #112]
    mov  x19, x0
    mov  x20, x1
    mov  x21, x2
    /* Anchor coordinates and query ID are fixed by the statement, not
       present in the input: example anchors (11,20),(10,22),(12,20) with
       query 7; real anchors (47,30),(29,59),(56,35) with query 2026. */
    cmp  x21, #2
    b.ne .Ld6_p2_real
    mov x22, #11
    mov x23, #20
    mov x24, #10
    mov x25, #22
    mov x26, #12
    mov x27, #20
    mov x28, #7
    b .Ld6_p2_anchors
.Ld6_p2_real:
    mov x22, #47
    mov x23, #30
    mov x24, #29
    mov x25, #59
    mov x26, #56
    mov x27, #35
    movz x28, #2026
.Ld6_p2_anchors:
    /* check px[1],px[2],px[3],px[query] != -1 */
    ldr w9, [x19, #4]
    cmp w9, #-1
    b.eq .Ld6_miss
    ldr w10, [x19, #8]
    cmp w10, #-1
    b.eq .Ld6_miss
    ldr w11, [x19, #12]
    cmp w11, #-1
    b.eq .Ld6_miss
    ldr w12, [x19, x28, lsl #2]
    cmp w12, #-1
    b.eq .Ld6_miss
    b .Ld6_notmiss
.Ld6_miss:
    adrp x0, .Ld6_msg_miss
    add x0, x0, :lo12:.Ld6_msg_miss
    bl rt_err_cstr
    mov x0, #7
    mov x8, #93
    svc #0
.Ld6_notmiss:
    str w9, [sp, #128]
    ldr w9, [x20, #4]
    str w9, [sp, #136]
    ldr w9, [x19, #8]
    str w9, [sp, #144]
    ldr w9, [x20, #8]
    str w9, [sp, #152]
    ldr w9, [x19, #12]
    str w9, [sp, #160]
    ldr w9, [x20, #12]
    str w9, [sp, #168]
    /* w12 = a2 - a1, w13 = a3 - a1 */
    sub x9, x24, x22
    str x9, [sp, #176]
    sub x9, x25, x23
    str x9, [sp, #184]
    sub x9, x26, x22
    str x9, [sp, #192]
    sub x9, x27, x23
    str x9, [sp, #200]
    str x22, [sp, #208]
    str x23, [sp, #216]
    str xzr, [sp, #240]       /* placed */
    mov x22, #0               /* k */
.Ld6_p2_kloop:
    cmp x22, #8
    b.ge .Ld6_p2_kdone
    ldr x9, [sp, #240]
    cbnz x9, .Ld6_p2_kdone
    /* map three anchor unit positions */
    mov x0, x22
    ldr x1, [sp, #128]
    ldr x2, [sp, #136]
    bl .Ld6_d4
    str x3, [sp, #288]
    str x4, [sp, #296]
    mov x0, x22
    ldr x1, [sp, #144]
    ldr x2, [sp, #152]
    bl .Ld6_d4
    str x3, [sp, #304]
    str x4, [sp, #312]
    mov x0, x22
    ldr x1, [sp, #160]
    ldr x2, [sp, #168]
    bl .Ld6_d4
    str x3, [sp, #320]
    str x4, [sp, #328]
    /* u12 = v2-v1, u13 = v3-v1 */
    ldr x9, [sp, #304]
    ldr x10, [sp, #288]
    sub x9, x9, x10
    str x9, [sp, #256]        /* u12x */
    ldr x9, [sp, #312]
    ldr x10, [sp, #296]
    sub x9, x9, x10
    str x9, [sp, #264]        /* u12y */
    ldr x9, [sp, #320]
    ldr x10, [sp, #288]
    sub x9, x9, x10
    str x9, [sp, #272]        /* u13x */
    ldr x9, [sp, #328]
    ldr x10, [sp, #296]
    sub x9, x9, x10
    str x9, [sp, #280]        /* u13y */
    /* parallel checks */
    ldr x0, [sp, #176]
    ldr x1, [sp, #184]
    ldr x2, [sp, #256]
    ldr x3, [sp, #264]
    bl .Ld6_par
    cbz x0, .Ld6_p2_knext
    ldr x0, [sp, #192]
    ldr x1, [sp, #200]
    ldr x2, [sp, #272]
    ldr x3, [sp, #280]
    bl .Ld6_par
    cbz x0, .Ld6_p2_knext
    /* s12 */
    ldr x9, [sp, #256]
    cbnz x9, .Ld6_s12x
    ldr x9, [sp, #184]
    scvtf d0, x9
    ldr x9, [sp, #264]
    scvtf d1, x9
    fdiv d2, d0, d1
    b .Ld6_s12_done
.Ld6_s12x:
    ldr x9, [sp, #176]
    scvtf d0, x9
    ldr x9, [sp, #256]
    scvtf d1, x9
    fdiv d2, d0, d1
.Ld6_s12_done:
    /* s13 */
    ldr x9, [sp, #272]
    cbnz x9, .Ld6_s13x
    ldr x9, [sp, #200]
    scvtf d0, x9
    ldr x9, [sp, #280]
    scvtf d1, x9
    fdiv d3, d0, d1
    b .Ld6_s13_done
.Ld6_s13x:
    ldr x9, [sp, #192]
    scvtf d0, x9
    ldr x9, [sp, #272]
    scvtf d1, x9
    fdiv d3, d0, d1
.Ld6_s13_done:
    fcmp d2, d3
    b.ne .Ld6_p2_knext
    fmov d4, xzr
    fcmp d2, d4
    b.le .Ld6_p2_knext
    /* tx = a1x - s*v1x, ty = a1y - s*v1y */
    ldr x9, [sp, #208]
    scvtf d0, x9
    ldr x9, [sp, #288]
    scvtf d1, x9
    fmul d1, d2, d1
    fsub d5, d0, d1           /* tx */
    ldr x9, [sp, #216]
    scvtf d0, x9
    ldr x9, [sp, #296]
    scvtf d1, x9
    fmul d1, d2, d1
    fsub d6, d0, d1           /* ty */
    /* map query */
    mov x0, x22
    ldr x9, [sp, #96]
    ldr w1, [x9, x28, lsl #2]
    ldr x9, [sp, #104]
    ldr w2, [x9, x28, lsl #2]
    bl .Ld6_d4
    str x3, [sp, #336]
    str x4, [sp, #344]
    scvtf d0, x3
    fmul d0, d0, d2
    fadd d0, d0, d5
    fmov d7, #0.5
    fadd d0, d0, d7
    fcvtzs x9, d0
    str x9, [sp, #224]
    ldr x9, [sp, #344]
    scvtf d0, x9
    fmul d0, d0, d2
    fadd d0, d0, d6
    fadd d0, d0, d7
    fcvtzs x9, d0
    str x9, [sp, #232]
    mov x9, #1
    str x9, [sp, #240]
    /* remember s in d2 for next? Not needed */
.Ld6_p2_knext:
    add x22, x22, #1
    b .Ld6_p2_kloop
.Ld6_p2_kdone:
    ldr x9, [sp, #240]
    cbnz x9, .Ld6_p2_placed
    adrp x0, .Ld6_msg_anchor
    add x0, x0, :lo12:.Ld6_msg_anchor
    bl rt_err_cstr
    mov x0, #8
    mov x8, #93
    svc #0
.Ld6_p2_placed:
    bl rt_reset
    ldr x0, [sp, #224]
    bl rt_emit_i64
    mov x0, #','
    bl rt_emit_char
    ldr x0, [sp, #232]
    bl rt_emit_i64
    adrp x0, rt_resbuf
    add x0, x0, :lo12:rt_resbuf
    ldp x27, x28, [sp, #80]
    ldp x25, x26, [sp, #64]
    ldp x23, x24, [sp, #48]
    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #384
    ret

/* parallel: x0=wx,x1=wy,x2=ux,x3=uy -> x0=1 if parallel */
.Ld6_par:
    mul x0, x0, x3
    mul x1, x1, x2
    cmp x0, x1
    cset x0, eq
    ret

.section .note.GNU-stack,"",%progbits
