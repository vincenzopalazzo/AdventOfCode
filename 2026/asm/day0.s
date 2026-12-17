/* day0.s — harness smoke test: sum one integer per line.
   Teaching focus: walking a byte buffer, detecting '\n', and calling
   rt_parse_i64 without ever touching libc.

   Calling convention used by every solve_N_M entry point:
     x0 = raw input pointer, x1 = raw input byte length
     returns x0 = pointer to the NUL-terminated result in rt_resbuf.
   Callee-saved registers x19..x28 and the frame record (x29/x30) are
   saved in the prologue and restored before `ret`. */

.text
.global solve_0_1
.type solve_0_1, %function
solve_0_1:
    /* 48-byte frame: x29/x30 at sp+0, saved x19/x20 at sp+16, x21/x22 at sp+32. */
    stp  x29, x30, [sp, #-48]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    mov  x19, x0               /* raw input pointer */
    mov  x20, x1               /* raw input length */
    mov  x21, #0               /* running total */
    mov  x22, #0               /* cursor */

    /* Loop invariant: x22 is the start of the next unread line. */
.Ld0_loop:
    cmp  x22, x20
    b.hs .Ld0_done
    mov  x9, x22               /* remember line start */
.Ld0_find_nl:
    cmp  x22, x20
    b.hs .Ld0_found            /* tolerate a final line without '\n' */
    ldrb w10, [x19, x22]       /* byte load: only the low 8 bits matter */
    cmp  w10, #0x0a
    b.eq .Ld0_found
    add  x22, x22, #1
    b    .Ld0_find_nl
.Ld0_found:
    sub  x1, x22, x9           /* length = end - start */
    cbz  x1, .Ld0_next         /* skip blank lines */
    add  x0, x19, x9           /* pointer into the raw buffer */
    bl   rt_parse_i64          /* x0 = parsed signed 64-bit value */
    add  x21, x21, x0
.Ld0_next:
    add  x22, x22, #1          /* step over the newline */
    b    .Ld0_loop
.Ld0_done:
    /* Result protocol: reset the shared result buffer, append the decimal
       answer, then return the buffer start in x0. */
    bl   rt_reset
    mov  x0, x21
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #48
    ret

.section .note.GNU-stack,"",%progbits
