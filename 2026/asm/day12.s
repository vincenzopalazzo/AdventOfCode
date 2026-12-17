/* day12.s — Unfathomable Workshop.
   Each room is described twice: a recursive grid of room names and a
   mundane grid of walls/floor.  We never materialise the 19^9 expanded map.
   Instead we lift door-to-door costs through the recursion tree with
   min-plus DP: at depth 0 the cost is a BFS inside the mundane room, and at
   depth d>0 it is a small Dijkstra over (cell, port) states using depth d-1
   costs as intra-cell edge weights.

   Teaching focus: 1-based Algol array shapes mapped to flat offsets,
   string slicing/trimming during parsing, a binary-heap PQ in the caller's
   frame, and using `udiv`/`msub` for 2-D cell coordinates. */

.section .rodata
.align 2
d12_hdr_room:
    .ascii "Room "

.section .bss
.align 8
/* Parsed rooms.  Each room's concatenated grid is stored at slot
   (room-1)*2048; grids are small (19x19 in the real input). */
d12_rec_flat:  .skip 256*2048
d12_mund_flat: .skip 256*2048
d12_rn:        .skip 256*4      /* recursive grid rows/cols */
d12_gn:        .skip 256*4      /* mundane grid rows/cols */
d12_rid:       .skip 128*4      /* ASCII room char -> room id */
d12_base:      .skip 256*16*8   /* [room, src port, dst port] at depth 0 */
d12_memo:      .skip 256*16*16*8 /* [room, depth, src port, dst port] */
d12_nr:        .skip 8

/* Scratch arrays reused by every BFS/Dijkstra call.  Index 0 is padding so
   Algol's 1-based indexing can be used directly. */
d12_bd:        .skip 4097*8
d12_q:         .skip 4097*4
d12_ds:        .skip 16385*8
d12_hd:        .skip 32769*8
d12_hs:        .skip 32769*4
d12_hn:        .skip 8

.section .text

/* .Ld12_side_cell(x0=gr, x1=side, x2=k) -> x0 = k-th cell on that side.
   Cells are 1-based row-major: side 0=L,1=R,2=top,3=bottom. */
.Ld12_side_cell:
    cmp  x1, #0
    b.ne 1f
    sub  x3, x2, #1
    mul  x3, x3, x0
    add  x0, x3, #1
    ret
1:  cmp  x1, #1
    b.ne 2f
    sub  x3, x2, #1
    mul  x3, x3, x0
    add  x0, x3, x0
    ret
2:  cmp  x1, #2
    b.ne 3f
    mov  x0, x2
    ret
3:  sub  x3, x0, #1
    mul  x3, x3, x0
    add  x0, x3, x2
    ret

/* .Ld12_door(x0=gg, x1=port) -> x0 = door cell index (1-based).
   Port order: 0=L, 1=R, 2=top, 3=bottom. */
.Ld12_door:
    lsr  x2, x0, #1
    add  x2, x2, #1              /* h = gg/2 + 1 */
    cmp  x1, #0
    b.ne 1f
    sub  x3, x2, #1
    mul  x3, x3, x0
    add  x0, x3, #1
    ret
1:  cmp  x1, #1
    b.ne 2f
    sub  x3, x2, #1
    mul  x3, x3, x0
    add  x0, x3, x0
    ret
2:  cmp  x1, #2
    b.ne 3f
    mov  x0, x2
    ret
3:  sub  x3, x0, #1
    mul  x3, x3, x0
    add  x0, x3, x2
    ret

/* .Ld12_parse(x0=raw ptr, x1=raw len) -> x0 = number of rooms.
   Mirrors day12_parse: split lines on '\n', trim trailing whitespace, fill
   rooms' grids, and switch from recursive to mundane grid at a blank line. */
.Ld12_parse:
    stp  x29, x30, [sp, #-128]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    str  x27, [sp, #80]
    mov  x19, x0                 /* raw ptr */
    mov  x20, x1                 /* m = len */
    mov  x21, #1                 /* i (1-based) */
    mov  x22, #0                 /* cur */
    mov  x23, #1                 /* block (only meaningful after header) */
    mov  x24, #0                 /* rec_rows */
    mov  x25, #0                 /* mund_rows */
    mov  x26, #0                 /* current rec byte length */
    mov  x27, #0                 /* current mund byte length */
.Lp12_loop:
    cmp  x21, x20
    b.gt .Lp12_done
    mov  x28, x21                /* j = i */
.Lp12_nl:
    cmp  x28, x20
    b.gt .Lp12_found
    sub  x9, x28, #1
    ldrb w10, [x19, x9]
    cmp  w10, #'\n'
    b.eq .Lp12_found
    add  x28, x28, #1
    b    .Lp12_nl
.Lp12_found:
    str  x28, [sp, #88]          /* save j (slot at 88) */
    sub  x9, x21, #1
    add  x0, x19, x9             /* line start */
    mov  x1, x28
    sub  x1, x1, x21             /* raw line length */
    bl   rt_trim_len
    str  x0, [sp, #96]           /* trimmed length */
    cbz  x0, .Lp12_empty
    cmp  x0, #5
    b.lt .Lp12_body
    /* Header test: first five bytes == "Room ". */
    sub  x10, x21, #1
    add  x10, x19, x10
    ldrb w11, [x10]
    cmp  w11, #'R'
    b.ne .Lp12_body
    ldrb w11, [x10, #1]
    cmp  w11, #'o'
    b.ne .Lp12_body
    ldrb w11, [x10, #2]
    cmp  w11, #'o'
    b.ne .Lp12_body
    ldrb w11, [x10, #3]
    cmp  w11, #'m'
    b.ne .Lp12_body
    ldrb w11, [x10, #4]
    cmp  w11, #' '
    b.ne .Lp12_body
    /* Flush previous room's row counts. */
    cbz  x22, .Lp12_no_flush
    adrp x9, d12_rn
    add  x9, x9, :lo12:d12_rn
    str  w24, [x9, x22, lsl #2]
    adrp x9, d12_gn
    add  x9, x9, :lo12:d12_gn
    str  w25, [x9, x22, lsl #2]
.Lp12_no_flush:
    add  x22, x22, #1
    mov  x23, #1                 /* block = 1 */
    mov  x24, #0                 /* rec_rows = 0 */
    mov  x25, #0                 /* mund_rows = 0 */
    mov  x26, #0                 /* rec length = 0 */
    mov  x27, #0                 /* mund length = 0 */
    /* room id = ABS line[7] (1-based LWB+6). */
    sub  x10, x21, #1
    add  x10, x19, x10
    ldrb w11, [x10, #6]
    adrp x9, d12_rid
    add  x9, x9, :lo12:d12_rid
    str  w22, [x9, x11, lsl #2]
    b    .Lp12_next
.Lp12_body:
    sub  x10, x21, #1
    add  x10, x19, x10           /* line start */
    ldr  x11, [sp, #96]          /* trimmed length */
    cmp  x23, #1
    b.ne .Lp12_mund
    /* Append to recursive grid. */
    adrp x12, d12_rec_flat
    add  x12, x12, :lo12:d12_rec_flat
    sub  x13, x22, #1
    mov  x14, #2048
    mul  x13, x13, x14
    add  x12, x12, x13
    add  x12, x12, x26
    mov  x14, #0
1:  cmp  x14, x11
    b.hs 2f
    ldrb w15, [x10, x14]
    strb w15, [x12, x14]
    add  x14, x14, #1
    b    1b
2:  add  x26, x26, x11
    add  x24, x24, #1
    b    .Lp12_next
.Lp12_mund:
    /* Append to mundane grid. */
    adrp x12, d12_mund_flat
    add  x12, x12, :lo12:d12_mund_flat
    sub  x13, x22, #1
    mov  x14, #2048
    mul  x13, x13, x14
    add  x12, x12, x13
    add  x12, x12, x27
    mov  x14, #0
1:  cmp  x14, x11
    b.hs 2f
    ldrb w15, [x10, x14]
    strb w15, [x12, x14]
    add  x14, x14, #1
    b    1b
2:  add  x27, x27, x11
    add  x25, x25, #1
    b    .Lp12_next
.Lp12_empty:
    cmp  x23, #1
    b.ne .Lp12_next
    cbz  x24, .Lp12_next
    mov  x23, #2
.Lp12_next:
    ldr  x9, [sp, #88]
    add  x21, x9, #1
    b    .Lp12_loop
.Lp12_done:
    cbz  x22, .Lp12_ret
    adrp x9, d12_rn
    add  x9, x9, :lo12:d12_rn
    str  w24, [x9, x22, lsl #2]
    adrp x9, d12_gn
    add  x9, x9, :lo12:d12_gn
    str  w25, [x9, x22, lsl #2]
.Lp12_ret:
    adrp x9, d12_nr
    add  x9, x9, :lo12:d12_nr
    str  x22, [x9]
    mov  x0, x22
    ldr  x27, [sp, #80]
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #128
    ret

/* .Ld12_bfs(x0=rr, x1=port, x2=bd ptr): BFS over mundane grid from door
   `port`; fills bd[1..gg*gg] with distances (-1 for unreachable). */
.Ld12_bfs:
    stp  x29, x30, [sp, #-96]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    mov  x19, x2                 /* bd ptr */
    mov  x20, x1                 /* port (temporarily) */
    adrp x9, d12_gn
    add  x9, x9, :lo12:d12_gn
    ldr  w21, [x9, x0, lsl #2]   /* gg */
    /* mund room base = d12_mund_flat + (rr-1)*2048 */
    adrp x9, d12_mund_flat
    add  x9, x9, :lo12:d12_mund_flat
    sub  x10, x0, #1
    mov  x11, #2048
    mul  x10, x10, x11
    add  x25, x9, x10
    /* src door */
    mov  x0, x21
    mov  x1, x20
    bl   .Ld12_door
    mov  x26, x0                 /* src */
    mul  x22, x21, x21           /* total */
    adrp x20, d12_q
    add  x20, x20, :lo12:d12_q
    /* init bd[1..total] = -1 */
    mov  x9, #1
    mov  x10, #-1
1:  cmp  x9, x22
    b.hi 2f
    str  x10, [x19, x9, lsl #3]
    add  x9, x9, #1
    b    1b
2:
    str  xzr, [x19, x26, lsl #3] /* bd[src] = 0 */
    str  w26, [x20, #4]          /* q[1] = src */
    mov  x23, #1                 /* qh */
    mov  x24, #1                 /* qt */
.Lbfs_loop:
    cmp  x23, x24
    b.gt .Lbfs_done
    ldr  w26, [x20, x23, lsl #2] /* c */
    add  x23, x23, #1
    ldr  x27, [x19, x26, lsl #3] /* bd[c] */
    add  x27, x27, #1            /* nd */
    sub  x9, x26, #1
    udiv x28, x9, x21            /* row0 */
    msub x10, x28, x21, x9       /* col0 */
    add  x28, x28, #1            /* row */
    add  x9, x10, #1             /* col */
    mov  x8, #1                  /* dir = 1..4 */
.Lbfs_dir:
    cmp  x8, #4
    b.gt .Lbfs_loop
    mov  x6, x28                 /* nr = row */
    mov  x7, x9                  /* nc = col */
    cmp  x8, #1
    b.ne 1f
    sub  x6, x28, #1
    b    .Lbfs_chk
1:  cmp  x8, #2
    b.ne 2f
    add  x6, x28, #1
    b    .Lbfs_chk
2:  cmp  x8, #3
    b.ne 3f
    sub  x7, x9, #1
    b    .Lbfs_chk
3:  add  x7, x9, #1
.Lbfs_chk:
    cmp  x6, #1
    b.lt .Lbfs_next
    cmp  x6, x21
    b.gt .Lbfs_next
    cmp  x7, #1
    b.lt .Lbfs_next
    cmp  x7, x21
    b.gt .Lbfs_next
    sub  x10, x6, #1
    mul  x10, x10, x21
    add  x10, x10, x7            /* nidx (1-based) */
    sub  x11, x10, #1
    ldrb w12, [x25, x11]         /* mund[nidx] */
    cmp  w12, #'.'
    b.ne .Lbfs_next
    ldr  x13, [x19, x10, lsl #3] /* bd[nidx] */
    cmp  x13, #0
    b.ge .Lbfs_next
    str  x27, [x19, x10, lsl #3]
    add  x24, x24, #1
    str  w10, [x20, x24, lsl #2]
.Lbfs_next:
    add  x8, x8, #1
    b    .Lbfs_dir
.Lbfs_done:
    ldp  x27, x28, [sp, #80]
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #96
    ret

/* .Ld12_base(x0=rr): fill base[rr][src][dst] for all four doors using BFS. */
.Ld12_base:
    stp  x29, x30, [sp, #-80]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    str  x25, [sp, #64]
    mov  x19, x0                 /* rr */
    adrp x9, d12_gn
    add  x9, x9, :lo12:d12_gn
    ldr  w20, [x9, x19, lsl #2]  /* gg */
    mov  x21, #0                 /* src = 0..3 */
.Lbase_src:
    cmp  x21, #4
    b.ge .Lbase_done
    mov  x0, x19
    mov  x1, x21
    adrp x2, d12_bd
    add  x2, x2, :lo12:d12_bd
    bl   .Ld12_bfs
    mov  x22, #0                 /* dst = 0..3 */
.Lbase_dst:
    cmp  x22, #4
    b.ge .Lbase_next_src
    mov  x0, x20
    mov  x1, x22
    bl   .Ld12_door
    adrp x9, d12_bd
    add  x9, x9, :lo12:d12_bd
    ldr  x10, [x9, x0, lsl #3]   /* bd[door(dst)] */
    /* base[rr, src+1, dst+1] offset = (((rr-1)*4 + src)*4 + dst) */
    sub  x11, x19, #1
    lsl  x11, x11, #2
    add  x11, x11, x21
    lsl  x11, x11, #2
    add  x11, x11, x22
    adrp x9, d12_base
    add  x9, x9, :lo12:d12_base
    str  x10, [x9, x11, lsl #3]
    add  x22, x22, #1
    b    .Lbase_dst
.Lbase_next_src:
    add  x21, x21, #1
    b    .Lbase_src
.Lbase_done:
    ldr  x25, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #80
    ret

/* Binary-heap priority queue shared by every Dijkstra in dp_room.
   .Ld12_pq_push(x0=distance, w1=state): inserts into hd/hs and sifts up. */
.Ld12_pq_push:
    adrp x9, d12_hn
    add  x9, x9, :lo12:d12_hn
    ldr  x2, [x9]
    add  x2, x2, #1
    str  x2, [x9]
    adrp x10, d12_hd
    add  x10, x10, :lo12:d12_hd
    adrp x11, d12_hs
    add  x11, x11, :lo12:d12_hs
    str  x0, [x10, x2, lsl #3]
    str  w1, [x11, x2, lsl #2]
    mov  x12, x2                 /* i */
.Lpq_push_loop:
    cmp  x12, #1
    b.le .Lpq_push_ret
    lsr  x13, x12, #1            /* p = i/2 */
    ldr  x14, [x10, x13, lsl #3]
    ldr  x15, [x10, x12, lsl #3]
    cmp  x14, x15
    b.le .Lpq_push_ret
    str  x15, [x10, x13, lsl #3]
    str  x14, [x10, x12, lsl #3]
    ldr  w14, [x11, x13, lsl #2]
    ldr  w15, [x11, x12, lsl #2]
    str  w15, [x11, x13, lsl #2]
    str  w14, [x11, x12, lsl #2]
    mov  x12, x13
    b    .Lpq_push_loop
.Lpq_push_ret:
    ret

/* .Ld12_pq_pop -> w0=ok, x1=out_d, w2=out_s. */
.Ld12_pq_pop:
    adrp x9, d12_hn
    add  x9, x9, :lo12:d12_hn
    ldr  x3, [x9]                /* hn */
    cmp  x3, #0
    b.lt .Lpq_pop_none
    adrp x10, d12_hd
    add  x10, x10, :lo12:d12_hd
    adrp x11, d12_hs
    add  x11, x11, :lo12:d12_hs
    ldr  x1, [x10, #8]           /* hd[1] */
    ldr  w2, [x11, #4]           /* hs[1] */
    sub  x3, x3, #1
    str  x3, [x9]                /* hn -= 1 */
    cmp  x3, #1
    b.lt .Lpq_pop_yes
    add  x4, x3, #1              /* old hn = hn+1 */
    ldr  x12, [x10, x4, lsl #3]
    ldr  w13, [x11, x4, lsl #2]
    str  x12, [x10, #8]
    str  w13, [x11, #4]
    mov  x5, #1                  /* i = 1 */
.Lpq_pop_sift:
    lsl  x6, x5, #1              /* l = 2*i */
    add  x7, x6, #1              /* r = 2*i+1 */
    mov  x8, x5                  /* small = i */
    cmp  x6, x3
    b.gt 1f
    ldr  x12, [x10, x6, lsl #3]
    ldr  x13, [x10, x8, lsl #3]
    cmp  x12, x13
    b.ge 1f
    mov  x8, x6
1:  cmp  x7, x3
    b.gt 2f
    ldr  x12, [x10, x7, lsl #3]
    ldr  x13, [x10, x8, lsl #3]
    cmp  x12, x13
    b.ge 2f
    mov  x8, x7
2:  cmp  x8, x5
    b.eq .Lpq_pop_yes
    ldr  x12, [x10, x5, lsl #3]
    ldr  x13, [x10, x8, lsl #3]
    str  x13, [x10, x5, lsl #3]
    str  x12, [x10, x8, lsl #3]
    ldr  w12, [x11, x5, lsl #2]
    ldr  w13, [x11, x8, lsl #2]
    str  w13, [x11, x5, lsl #2]
    str  w12, [x11, x8, lsl #2]
    mov  x5, x8
    b    .Lpq_pop_sift
.Lpq_pop_yes:
    mov  w0, #1
    ret
.Lpq_pop_none:
    mov  w0, #0
    mov  x1, #0
    mov  w2, #0
    ret

/* .Ld12_dp_room(x0=rr, x1=dd): compute memo[rr, dd+1, *, *] for one room
   and one depth.  Runs one Dijkstra per source side p over (cell, port)
   states; intra-cell moves cost base/memo from depth 0/dd, inter-cell moves
   cost 1. */
.Ld12_dp_room:
    stp  x29, x30, [sp, #-160]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    mov  x19, x0                 /* rr */
    mov  x20, x1                 /* dd */
    adrp x9, d12_rn
    add  x9, x9, :lo12:d12_rn
    ldr  w21, [x9, x19, lsl #2]  /* gr */
    mul  x22, x21, x21
    lsl  x22, x22, #2            /* nstates = gr*gr*4 */
    /* rec room base = d12_rec_flat + (rr-1)*2048 */
    adrp x9, d12_rec_flat
    add  x9, x9, :lo12:d12_rec_flat
    sub  x10, x19, #1
    mov  x11, #2048
    mul  x10, x10, x11
    add  x23, x9, x10
    mov  x24, #0                 /* p = 0..3 */
.Ldp12_p_loop:
    cmp  x24, #4
    b.ge .Ldp12_done
    adrp x9, d12_hn
    add  x9, x9, :lo12:d12_hn
    str  xzr, [x9]               /* hn = 0 */
    /* ds[1..nstates] = -1 */
    mov  x25, #1
    mov  x9, #-1
    adrp x10, d12_ds
    add  x10, x10, :lo12:d12_ds
1:  cmp  x25, x22
    b.hi 2f
    str  x9, [x10, x25, lsl #3]
    add  x25, x25, #1
    b    1b
2:
    /* multi-source: every cell on side p, port p, distance 0 */
    mov  x25, #1
.Ldp12_ms:
    cmp  x25, x21
    b.gt .Ldp12_ms_done
    mov  x0, x21
    mov  x1, x24
    mov  x2, x25
    bl   .Ld12_side_cell
    sub  x0, x0, #1
    lsl  x0, x0, #2
    add  x0, x0, x24
    add  x0, x0, #1              /* st */
    adrp x9, d12_ds
    add  x9, x9, :lo12:d12_ds
    str  xzr, [x9, x0, lsl #3]
    mov  x1, x0
    mov  x0, #0
    bl   .Ld12_pq_push
    add  x25, x25, #1
    b    .Ldp12_ms
.Ldp12_ms_done:
    /* Dijkstra relax loop */
.Ldp12_relax:
    bl   .Ld12_pq_pop
    cbz  w0, .Ldp12_relax_done
    str  x1, [sp, #96]           /* pval */
    mov  w3, w2                  /* pst */
    adrp x9, d12_ds
    add  x9, x9, :lo12:d12_ds
    ldr  x10, [x9, x3, lsl #3]   /* ds[pst] */
    cmp  x1, x10
    b.gt .Ldp12_relax            /* stale entry */
    str  w3, [sp, #104]
    sub  x4, x3, #1
    lsr  x5, x4, #2
    and  x6, x4, #3
    add  x5, x5, #1              /* cell */
    str  w5, [sp, #112]
    str  w6, [sp, #108]          /* port */
    sub  x7, x5, #1
    udiv x8, x7, x21
    msub x9, x8, x21, x7
    add  x8, x8, #1              /* cr */
    add  x9, x9, #1              /* cc */
    str  w8, [sp, #116]
    str  w9, [sp, #120]
    ldrb w10, [x23, x7]          /* rc = rec[cell] */
    adrp x11, d12_rid
    add  x11, x11, :lo12:d12_rid
    ldr  w11, [x11, x10, lsl #2] /* room */
    str  w11, [sp, #124]
    /* intra-cell edges: qi = 0..3, qi != port */
    mov  x25, #0
.Ldp12_intra:
    cmp  x25, #4
    b.ge .Ldp12_intra_done
    ldr  w6, [sp, #108]          /* port */
    cmp  x25, x6
    b.eq .Ldp12_intra_next
    ldr  w11, [sp, #124]         /* room */
    sub  x12, x11, #1
    lsl  x12, x12, #2
    add  x12, x12, x6
    lsl  x12, x12, #2
    add  x12, x12, x25
    cbnz x20, .Ldp12_use_memo
    adrp x13, d12_base
    add  x13, x13, :lo12:d12_base
    ldr  x14, [x13, x12, lsl #3]
    b    .Ldp12_have_w
.Ldp12_use_memo:
    sub  x14, x20, #1            /* dd-1 = slot of second index dd */
    sub  x15, x11, #1
    lsl  x15, x15, #4
    add  x14, x15, x14
    lsl  x14, x14, #2
    add  x14, x14, x6
    lsl  x14, x14, #2
    add  x14, x14, x25
    adrp x13, d12_memo
    add  x13, x13, :lo12:d12_memo
    ldr  x14, [x13, x14, lsl #3]
.Ldp12_have_w:
    cmp  x14, #0
    b.lt .Ldp12_intra_next
    ldr  x15, [sp, #96]
    add  x15, x15, x14
    str  x15, [sp, #136]         /* nd */
    ldr  w4, [sp, #112]          /* cell */
    sub  x4, x4, #1
    lsl  x4, x4, #2
    add  x4, x4, x25
    add  x4, x4, #1              /* vs */
    str  w4, [sp, #132]
    adrp x9, d12_ds
    add  x9, x9, :lo12:d12_ds
    ldr  x10, [x9, x4, lsl #3]
    cmp  x10, #0
    b.lt .Ldp12_intra_upd
    cmp  x15, x10
    b.ge .Ldp12_intra_next
.Ldp12_intra_upd:
    str  x15, [x9, x4, lsl #3]
    mov  x0, x15
    mov  x1, x4
    bl   .Ld12_pq_push
.Ldp12_intra_next:
    add  x25, x25, #1
    b    .Ldp12_intra
.Ldp12_intra_done:
    /* inter-cell edge through current port */
    ldr  w6, [sp, #108]
    ldr  w8, [sp, #116]          /* cr */
    ldr  w9, [sp, #120]          /* cc */
    mov  x10, #0                 /* oport */
    cmp  w6, #0
    b.ne 1f
    sub  x9, x9, #1
    mov  x10, #1
    b    .Ldp12_bounds
1:  cmp  w6, #1
    b.ne 2f
    add  x9, x9, #1
    mov  x10, #0
    b    .Ldp12_bounds
2:  cmp  w6, #2
    b.ne 3f
    sub  x8, x8, #1
    mov  x10, #3
    b    .Ldp12_bounds
3:  add  x8, x8, #1
    mov  x10, #2
.Ldp12_bounds:
    cmp  x8, #1
    b.lt .Ldp12_relax
    cmp  x8, x21
    b.gt .Ldp12_relax
    cmp  x9, #1
    b.lt .Ldp12_relax
    cmp  x9, x21
    b.gt .Ldp12_relax
    sub  x11, x8, #1
    mul  x11, x11, x21
    add  x11, x11, x9            /* tcell */
    sub  x12, x11, #1
    lsl  x12, x12, #2
    add  x12, x12, x10
    add  x12, x12, #1            /* ts */
    ldr  x13, [sp, #96]
    add  x13, x13, #1            /* nd = pval + 1 */
    adrp x9, d12_ds
    add  x9, x9, :lo12:d12_ds
    ldr  x14, [x9, x12, lsl #3]
    cmp  x14, #0
    b.lt .Ldp12_inter_upd
    cmp  x13, x14
    b.ge .Ldp12_relax
.Ldp12_inter_upd:
    str  x13, [x9, x12, lsl #3]
    mov  x0, x13
    mov  x1, x12
    bl   .Ld12_pq_push
    b    .Ldp12_relax
.Ldp12_relax_done:
    /* read off sink sets for q = 0..3 */
    mov  x25, #0
.Ldp12_q_loop:
    cmp  x25, #4
    b.ge .Ldp12_q_done
    mov  x9, #-1
    str  x9, [sp, #144]          /* best = -1 */
    cmp  x24, x25
    b.ne .Ldp12_q_scan
    str  xzr, [sp, #144]         /* p == q -> 0 */
    b    .Ldp12_q_store
.Ldp12_q_scan:
    mov  x26, #1
.Ldp12_q_k:
    cmp  x26, x21
    b.gt .Ldp12_q_store
    mov  x0, x21
    mov  x1, x25
    mov  x2, x26
    bl   .Ld12_side_cell
    sub  x0, x0, #1
    lsl  x0, x0, #2
    add  x0, x0, x25
    add  x0, x0, #1              /* st */
    adrp x9, d12_ds
    add  x9, x9, :lo12:d12_ds
    ldr  x10, [x9, x0, lsl #3]
    cmp  x10, #0
    b.lt .Ldp12_q_knext
    ldr  x11, [sp, #144]
    cmp  x11, #0
    b.lt .Ldp12_q_set
    cmp  x10, x11
    b.ge .Ldp12_q_knext
.Ldp12_q_set:
    str  x10, [sp, #144]
.Ldp12_q_knext:
    add  x26, x26, #1
    b    .Ldp12_q_k
.Ldp12_q_store:
    sub  x12, x19, #1
    lsl  x12, x12, #4            /* (rr-1)*16 */
    add  x12, x12, x20           /* + dd (write slot for dd+1) */
    lsl  x12, x12, #2
    add  x12, x12, x24           /* + p */
    lsl  x12, x12, #2
    add  x12, x12, x25           /* + q */
    adrp x9, d12_memo
    add  x9, x9, :lo12:d12_memo
    ldr  x10, [sp, #144]
    str  x10, [x9, x12, lsl #3]
    add  x25, x25, #1
    b    .Ldp12_q_loop
.Ldp12_q_done:
    add  x24, x24, #1
    b    .Ldp12_p_loop
.Ldp12_done:
    ldp  x27, x28, [sp, #80]
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #160
    ret

/* ------------------------------------------------------------------ */
/* solve_12_1: parse the recursive room hierarchy, compute depth-0
   door-to-door costs with BFS and lift them through each higher depth
   with a min-plus Dijkstra over (cell, port) states.  The result is the
   nesting-weighted path length between room 1's entry and exit.
   x0=raw, x1=len; returns x0 -> rt_resbuf. */
.global solve_12_1
.type solve_12_1, %function
solve_12_1:
    stp  x29, x30, [sp, #-96]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    str  x25, [sp, #64]
    mov  x19, x0
    mov  x20, x1
    bl   .Ld12_parse
    mov  x21, x0                 /* nr */
    /* depth-0 base costs for every room */
    mov  x22, #1
.Ls12_base_loop:
    cmp  x22, x21
    b.gt .Ls12_base_done
    mov  x0, x22
    bl   .Ld12_base
    add  x22, x22, #1
    b    .Ls12_base_loop
.Ls12_base_done:
    /* kk=1..9 => dd=0..8 */
    mov  x22, #0
.Ls12_depth:
    cmp  x22, #9
    b.ge .Ls12_depth_done
    mov  x23, #1
.Ls12_room:
    cmp  x23, x21
    b.gt .Ls12_next_depth
    mov  x0, x23
    mov  x1, x22
    bl   .Ld12_dp_room
    add  x23, x23, #1
    b    .Ls12_room
.Ls12_next_depth:
    add  x22, x22, #1
    b    .Ls12_depth
.Ls12_depth_done:
    /* answer = memo[rid['T'], 9, 1, 2] */
    adrp x9, d12_rid
    add  x9, x9, :lo12:d12_rid
    mov  w10, #'T'
    ldr  w11, [x9, x10, lsl #2]  /* tid */
    sub  x12, x11, #1
    lsl  x12, x12, #4            /* (tid-1)*16 */
    add  x12, x12, #8            /* second index 9 -> slot 8 */
    lsl  x12, x12, #2
    /* p+1=1 -> slot 0 */
    lsl  x12, x12, #2
    add  x12, x12, #1            /* q+1=2 -> slot 1 */
    adrp x9, d12_memo
    add  x9, x9, :lo12:d12_memo
    ldr  x13, [x9, x12, lsl #3]
    bl   rt_reset
    mov  x0, x13
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldr  x25, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #96
    ret

.section .note.GNU-stack,"",%progbits
