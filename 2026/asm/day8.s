/* day8.s — word pass.
   Part 1 materialises the extension until it is long enough to read the
   password.  Part 2 starts 10^14 positions into the extension, so it
   traces each requested position backwards through the triangular blocks
   instead of building the string.
   Teaching focus: a small hand-written tokeniser, signed 64-bit parsing,
   and reducing a giant generated string to a closed-form lookup. */

.section .rodata
.Ld8_seed_kw:   .asciz "Seed:"
.Ld8_start_kw:  .asciz "start:"
.Ld8_length_kw: .asciz "length:"
.Ld8_msg_parse: .asciz "day8: could not parse input"

.section .bss
.align 3
d8_seed_ptr: .skip 8
d8_seed_len: .skip 8
d8_pstart:   .skip 8
d8_plen:     .skip 8
d8_extbuf:   .skip 8

.text

/* is_ws(w0) -> x0 = 1 for space, tab, CR, LF. */
.Ld8_isws:
    cmp  w0, #0x20
    b.eq 1f
    cmp  w0, #0x09
    b.eq 1f
    cmp  w0, #0x0a
    b.eq 1f
    cmp  w0, #0x0d
    b.eq 1f
    mov  x0, #0
    ret
1:  mov  x0, #1
    ret

/* parse_long(x0 = ptr, x1 = len) -> x0 = signed long.
   Skips leading whitespace, accepts optional +/-, reads digits. */
.Ld8_parse_long:
    mov  x2, #0
1:  cmp  x2, x1
    b.hs 3f
    ldrb w3, [x0, x2]
    cmp  w3, #0x20
    b.eq 2f
    cmp  w3, #0x09
    b.eq 2f
    cmp  w3, #0x0a
    b.eq 2f
    cmp  w3, #0x0d
    b.ne 3f
2:  add  x2, x2, #1
    b    1b
3:  mov  x4, #1               /* sign */
    cmp  x2, x1
    b.hs 6f
    ldrb w3, [x0, x2]
    cmp  w3, #'-'
    b.ne 4f
    mov  x4, #-1
    add  x2, x2, #1
    b    6f
4:  cmp  w3, #'+'
    b.ne 6f
    add  x2, x2, #1
6:  mov  x5, #0
7:  cmp  x2, x1
    b.hs 8f
    ldrb w3, [x0, x2]
    sub  w6, w3, #'0'
    cmp  w6, #9
    b.hi 8f
    mov  x7, #10
    mul  x5, x5, x7
    add  x5, x5, x6
    add  x2, x2, #1
    b    7b
8:  mul  x5, x5, x4
    mov  x0, x5
    ret

/* parse(x0 = raw, x1 = len) -> fills the bss parse results.
   Mirrors day8_parse in the Algol source. Returns x0 = 1 on success. */
.Ld8_parse:
    stp  x29, x30, [sp, #-80]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    mov  x19, x0               /* raw */
    mov  x20, x1               /* m = len */
    mov  x21, #0               /* i */
    mov  x22, #0               /* got_seed */
    mov  x23, #0               /* got_start */
    mov  x24, #0               /* got_length */
.Ld8_parse_loop:
    cmp  x21, x20
    b.hs .Ld8_parse_done
    ldrb w0, [x19, x21]
    bl   .Ld8_isws
    cbz  x0, .Ld8_tok_start
    add  x21, x21, #1
    b    .Ld8_parse_loop
.Ld8_tok_start:
    mov  x25, x21              /* t0 */
.Ld8_tok_scan:
    cmp  x21, x20
    b.hs .Ld8_tok_ready
    ldrb w0, [x19, x21]
    bl   .Ld8_isws
    cbnz x0, .Ld8_tok_ready
    add  x21, x21, #1
    b    .Ld8_tok_scan
.Ld8_tok_ready:
    sub  x26, x21, x25         /* tok len */
    /* tok == "Seed:" ? */
    add  x0, x19, x25
    mov  x1, x26
    adrp x2, .Ld8_seed_kw
    add  x2, x2, :lo12:.Ld8_seed_kw
    mov  x3, #5
    bl   rt_streq
    cbnz x0, .Ld8_do_seed
    add  x0, x19, x25
    mov  x1, x26
    adrp x2, .Ld8_start_kw
    add  x2, x2, :lo12:.Ld8_start_kw
    mov  x3, #6
    bl   rt_streq
    cbnz x0, .Ld8_do_start
    add  x0, x19, x25
    mov  x1, x26
    adrp x2, .Ld8_length_kw
    add  x2, x2, :lo12:.Ld8_length_kw
    mov  x3, #7
    bl   rt_streq
    cbnz x0, .Ld8_do_length
    b    .Ld8_parse_loop
.Ld8_do_seed:
    /* skip whitespace after "Seed:" */
.Ld8_seed_skip:
    cmp  x21, x20
    b.hs .Ld8_seed_done
    ldrb w0, [x19, x21]
    bl   .Ld8_isws
    cbz  x0, .Ld8_seed_capture
    add  x21, x21, #1
    b    .Ld8_seed_skip
.Ld8_seed_capture:
    mov  x25, x21              /* s0 */
.Ld8_seed_scan:
    cmp  x21, x20
    b.hs .Ld8_seed_ready
    ldrb w0, [x19, x21]
    bl   .Ld8_isws
    cbnz x0, .Ld8_seed_ready
    add  x21, x21, #1
    b    .Ld8_seed_scan
.Ld8_seed_ready:
    add  x9, x19, x25
    adrp x10, d8_seed_ptr
    add  x10, x10, :lo12:d8_seed_ptr
    str  x9, [x10]
    sub  x9, x21, x25
    adrp x10, d8_seed_len
    add  x10, x10, :lo12:d8_seed_len
    str  x9, [x10]
    mov  x22, #1
.Ld8_seed_done:
    b    .Ld8_parse_loop
.Ld8_do_start:
    mov  x9, x21               /* q = i */
.Ld8_start_skip:
    cmp  x9, x20
    b.hs .Ld8_start_read
    ldrb w10, [x19, x9]
    cmp  w10, #0x20
    b.eq .Ld8_start_adv
    cmp  w10, #0x0a
    b.ne .Ld8_start_read
.Ld8_start_adv:
    add  x9, x9, #1
    b    .Ld8_start_skip
.Ld8_start_read:
    add  x0, x19, x9
    mov  x1, x20
    sub  x1, x1, x9
    bl   .Ld8_parse_long
    adrp x10, d8_pstart
    add  x10, x10, :lo12:d8_pstart
    str  x0, [x10]
    mov  x23, #1
    b    .Ld8_parse_loop
.Ld8_do_length:
    mov  x9, x21
.Ld8_len_skip:
    cmp  x9, x20
    b.hs .Ld8_len_read
    ldrb w10, [x19, x9]
    cmp  w10, #0x20
    b.eq .Ld8_len_adv
    cmp  w10, #0x0a
    b.ne .Ld8_len_read
.Ld8_len_adv:
    add  x9, x9, #1
    b    .Ld8_len_skip
.Ld8_len_read:
    add  x0, x19, x9
    mov  x1, x20
    sub  x1, x1, x9
    bl   .Ld8_parse_long
    adrp x10, d8_plen
    add  x10, x10, :lo12:d8_plen
    str  x0, [x10]
    mov  x24, #1
    b    .Ld8_parse_loop
.Ld8_parse_done:
    cmp  x22, #0
    b.eq 1f
    cmp  x23, #0
    b.eq 1f
    cmp  x24, #0
    b.eq 1f
    mov  x0, #1
    b    2f
1:  mov  x0, #0
2:  ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #80
    ret

/* letter(seed ptr x0, seed len x1, position x2) -> x0 = byte.
   Iterative preimage tracing, no calls. */
.Ld8_letter:
    mov  x3, x2                /* p */
    mov  x4, x1                /* sl */
.Ld8_let_while:
    cmp  x3, x4
    b.le .Ld8_let_found
    mov  x5, #1                /* lo */
    movz x6, #0x100, lsl #16   /* hi = 16777216 */
.Ld8_let_bsearch:
    cmp  x5, x6
    b.hs .Ld8_let_bsearch_done
    add  x7, x5, x6
    lsr  x7, x7, #1            /* mid */
    add  x8, x7, #1
    mul  x9, x7, x8
    lsr  x9, x9, #1            /* mid*(mid+1)/2 */
    add  x10, x4, x9           /* total */
    cmp  x10, x3
    b.hs .Ld8_let_hi
    add  x5, x7, #1
    b    .Ld8_let_bsearch
.Ld8_let_hi:
    mov  x6, x7
    b    .Ld8_let_bsearch
.Ld8_let_bsearch_done:
    /* j = x5; prev_end = sl + (j-1)*j/2 */
    sub  x8, x5, #1
    mul  x9, x8, x5
    lsr  x9, x9, #1
    add  x9, x4, x9
    sub  x10, x3, x9
    sub  x10, x10, #1          /* r */
    add  x11, x5, x5           /* 2j */
    sub  x11, x11, #1          /* 2j-1 */
    sub  x3, x11, x10          /* p = 2j-1-r */
    b    .Ld8_let_while
.Ld8_let_found:
    sub  x3, x3, #1            /* 0-based */
    ldrb w0, [x0, x3]
    ret

.global solve_8_1
.type solve_8_1, %function
solve_8_1:
    stp  x29, x30, [sp, #-96]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    bl   .Ld8_parse
    cbnz x0, .Ld8_s1_ok
    adrp x0, .Ld8_msg_parse
    add  x0, x0, :lo12:.Ld8_msg_parse
    bl   rt_err_cstr
    mov  x0, #2
    mov  x8, #93
    svc  #0
.Ld8_s1_ok:
    adrp x9, d8_seed_ptr
    add  x9, x9, :lo12:d8_seed_ptr
    ldr  x19, [x9]             /* seed ptr */
    adrp x9, d8_seed_len
    add  x9, x9, :lo12:d8_seed_len
    ldr  x20, [x9]             /* seed len */
    adrp x9, d8_pstart
    add  x9, x9, :lo12:d8_pstart
    ldr  x21, [x9]             /* pstart */
    adrp x9, d8_plen
    add  x9, x9, :lo12:d8_plen
    ldr  x22, [x9]             /* plen */
    add  x23, x21, x22         /* need */
    /* allocate generous buffer: need*2 + seedlen + 4096 */
    add  x0, x23, x23
    add  x0, x0, x20
    add  x0, x0, #4096
    bl   rt_alloc
    mov  x24, x0               /* extension buffer */
    /* copy seed */
    mov  x9, #0
.Ld8_s1_copy:
    cmp  x9, x20
    b.hs .Ld8_s1_copied
    ldrb w10, [x19, x9]
    strb w10, [x24, x9]
    add  x9, x9, #1
    b    .Ld8_s1_copy
.Ld8_s1_copied:
    mov  x25, x20              /* current length */
    mov  x26, #1               /* n */
.Ld8_s1_extend:
    cmp  x25, x23
    b.hs .Ld8_s1_read
    /* lo0 = n-1 */
    sub  x27, x26, #1
    /* hi0 = 2n-2, clamp to cur-1 */
    add  x28, x26, x26
    sub  x28, x28, #2
    sub  x9, x25, #1
    cmp  x28, x9
    b.le 1f
    mov  x28, x9
1:  /* append s[hi0..lo0] reversed */
    mov  x9, x28
.Ld8_s1_rev:
    cmp  x9, x27
    b.lt .Ld8_s1_rev_done
    ldrb w10, [x24, x9]
    strb w10, [x24, x25]
    add  x25, x25, #1
    sub  x9, x9, #1
    b    .Ld8_s1_rev
.Ld8_s1_rev_done:
    add  x26, x26, #1
    b    .Ld8_s1_extend
.Ld8_s1_read:
    bl   rt_reset
    sub  x9, x21, #1           /* slice start 0-based */
    add  x0, x24, x9
    mov  x1, x22
    bl   rt_emit_mem
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldp  x27, x28, [sp, #80]
    ldp  x25, x26, [sp, #64]
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #96
    ret

/* solve_8_2: answer the password at an absolute position far beyond the
   materialised extension.  Each block is a symmetric triangular expansion,
   so the requested range is traced back through the block structure to
   seed characters instead of building the whole string.  x0=raw, x1=len;
   returns x0 -> rt_resbuf (the password characters). */
.global solve_8_2
.type solve_8_2, %function
solve_8_2:
    stp  x29, x30, [sp, #-96]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    stp  x25, x26, [sp, #64]
    stp  x27, x28, [sp, #80]
    bl   .Ld8_parse
    cbnz x0, .Ld8_s2_ok
    adrp x0, .Ld8_msg_parse
    add  x0, x0, :lo12:.Ld8_msg_parse
    bl   rt_err_cstr
    mov  x0, #2
    mov  x8, #93
    svc  #0
.Ld8_s2_ok:
    adrp x9, d8_seed_ptr
    add  x9, x9, :lo12:d8_seed_ptr
    ldr  x19, [x9]
    adrp x9, d8_seed_len
    add  x9, x9, :lo12:d8_seed_len
    ldr  x20, [x9]
    adrp x9, d8_pstart
    add  x9, x9, :lo12:d8_pstart
    ldr  x21, [x9]
    adrp x9, d8_plen
    add  x9, x9, :lo12:d8_plen
    ldr  x22, [x9]
    /* base = pstart + 100000000000000 */
    movz x9, #0x4000
    movk x9, #0x107A, lsl #16
    movk x9, #0x5AF3, lsl #32
    add  x21, x21, x9
    bl   rt_reset
    mov  x23, #0               /* k = 0 .. plen-1 */
.Ld8_s2_loop:
    cmp  x23, x22
    b.hs .Ld8_s2_done
    add  x2, x21, x23          /* pos = base + k */
    mov  x0, x19
    mov  x1, x20
    bl   .Ld8_letter
    bl   rt_emit_char
    add  x23, x23, #1
    b    .Ld8_s2_loop
.Ld8_s2_done:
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
