/* runtime.s — the small freestanding arm64 Linux runtime shared by every
   Advent of Code 2026 assembly solution.

   There is no libc and no dynamic loader.  Every operation is either a
   direct Linux syscall (svc #0) or a short loop written in AArch64
   assembly.  The routines below deliberately expose just enough surface
   for the puzzle ports:

     * result-buffer emitters (rt_reset / rt_emit_i64 / rt_emit_mem ...)
     * file reading and writing (rt_read_file / rt_try_read / rt_write_text_file)
     * integer parsing and formatting (rt_parse_i64 / rt_parse_i64_ws)
     * byte-string helpers (rt_strlen / rt_streq / rt_trim_len ...)
     * anonymous mmap allocation (rt_alloc) and memory loops

   AArch64 syscall ABI: number in x8, arguments x0..x5, result in x0.
   Linux syscall numbers used here:
     openat=56, close=57, read=63, write=64, exit=93, mmap=222. */

/* ------------------------------------------------------------------ */
/* Data                                                               */
/* ------------------------------------------------------------------ */

.section .bss
.align 16
.global rt_resbuf
rt_resbuf:
    .skip 4096                 /* result string built by a solver      */
rt_reslen:
    .skip 8                    /* bytes currently used in rt_resbuf    */

.section .rodata
rt_nl:
    .ascii "\n"
rt_msg_open:
    .ascii "cannot open "
rt_msg_write:
    .ascii "cannot write "
rt_msg_oom:
    .ascii "out of memory\n"

.section .text

/* ------------------------------------------------------------------ */
/* Result-buffer API: solvers append pieces to rt_resbuf.             */
/* ------------------------------------------------------------------ */

.global rt_reset
.type rt_reset, %function
rt_reset:
    adrp x1, rt_resbuf
    add  x1, x1, :lo12:rt_resbuf
    adrp x2, rt_reslen
    add  x2, x2, :lo12:rt_reslen
    str  xzr, [x2]
    strb wzr, [x1]
    ret

/* rt_emit_char(x0 = byte) */
.global rt_emit_char
.type rt_emit_char, %function
rt_emit_char:
    adrp x2, rt_resbuf
    add  x2, x2, :lo12:rt_resbuf
    adrp x3, rt_reslen
    add  x3, x3, :lo12:rt_reslen
    ldr  x1, [x3]
    strb w0, [x2, x1]
    add  x1, x1, #1
    str  x1, [x3]
    strb wzr, [x2, x1]
    ret

/* rt_emit_mem(x0 = ptr, x1 = len) */
.global rt_emit_mem
.type rt_emit_mem, %function
rt_emit_mem:
    adrp x2, rt_resbuf
    add  x2, x2, :lo12:rt_resbuf
    adrp x3, rt_reslen
    add  x3, x3, :lo12:rt_reslen
    ldr  x4, [x3]
    mov  x5, #0
1:  cmp  x5, x1
    b.hs 2f
    ldrb w6, [x0, x5]
    strb w6, [x2, x4]
    add  x4, x4, #1
    add  x5, x5, #1
    b    1b
2:  str  x4, [x3]
    strb wzr, [x2, x4]
    ret

/* rt_emit_cstr(x0 = NUL-terminated string) */
.global rt_emit_cstr
.type rt_emit_cstr, %function
rt_emit_cstr:
    adrp x2, rt_resbuf
    add  x2, x2, :lo12:rt_resbuf
    adrp x3, rt_reslen
    add  x3, x3, :lo12:rt_reslen
    ldr  x4, [x3]
1:  ldrb w5, [x0], #1
    cbz  w5, 2f
    strb w5, [x2, x4]
    add  x4, x4, #1
    b    1b
2:  str  x4, [x3]
    strb wzr, [x2, x4]
    ret

/* rt_emit_i64(x0 = signed value) — decimal, no leading zeroes. */
.global rt_emit_i64
.type rt_emit_i64, %function
rt_emit_i64:
    sub  sp, sp, #32
    mov  x2, #0                /* negative flag */
    cmp  x0, #0
    b.ge 1f
    mov  x2, #1
    neg  x0, x0
1:  mov  x9, #0                /* digit count in scratch buffer */
    mov  x10, #10
    cbnz x0, 2f
    mov  w11, #'0'
    strb w11, [sp]
    mov  x9, #1
    b    4f
2:  udiv x11, x0, x10
    msub x12, x11, x10, x0
    add  x12, x12, #'0'
    strb w12, [sp, x9]
    add  x9, x9, #1
    mov  x0, x11
    cbnz x0, 2b
4:  adrp x13, rt_resbuf
    add  x13, x13, :lo12:rt_resbuf
    adrp x14, rt_reslen
    add  x14, x14, :lo12:rt_reslen
    ldr  x15, [x14]
    cbz  x2, 5f
    mov  w12, #'-'
    strb w12, [x13, x15]
    add  x15, x15, #1
5:  subs x9, x9, #1
    b.lt 6f
    ldrb w12, [sp, x9]
    strb w12, [x13, x15]
    add  x15, x15, #1
    b    5b
6:  str  x15, [x14]
    strb wzr, [x13, x15]
    add  sp, sp, #32
    ret

/* ------------------------------------------------------------------ */
/* String helpers                                                     */
/* ------------------------------------------------------------------ */

/* rt_strlen(x0 = ptr) -> x0 = byte length */
.global rt_strlen
.type rt_strlen, %function
rt_strlen:
    mov  x1, #0
1:  ldrb w2, [x0, x1]
    cbz  w2, 2f
    add  x1, x1, #1
    b    1b
2:  mov  x0, x1
    ret

/* rt_cstr_eq(x0, x1) -> x0 = 1 if equal C strings, else 0 */
.global rt_cstr_eq
.type rt_cstr_eq, %function
rt_cstr_eq:
    mov  x2, #0
1:  ldrb w3, [x0, x2]
    ldrb w4, [x1, x2]
    cmp  w3, w4
    b.ne 2f
    cbz  w3, 3f
    add  x2, x2, #1
    b    1b
2:  mov  x0, #0
    ret
3:  mov  x0, #1
    ret

/* rt_streq(x0 ptr1, x1 len1, x2 ptr2, x3 len2) -> x0 bool */
.global rt_streq
.type rt_streq, %function
rt_streq:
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

/* rt_trim_len(x0 ptr, x1 len) -> x0 = len with trailing space/tab/CR/LF cut */
.global rt_trim_len
.type rt_trim_len, %function
rt_trim_len:
1:  cbz  x1, 3f
    sub  x2, x1, #1
    ldrb w3, [x0, x2]
    cmp  w3, #0x20             /* ' ' */
    b.eq 2f
    cmp  w3, #0x09             /* '\t' */
    b.eq 2f
    cmp  w3, #0x0a             /* '\n' */
    b.eq 2f
    cmp  w3, #0x0d             /* '\r' */
    b.eq 2f
    b    3f
2:  sub  x1, x1, #1
    b    1b
3:  mov  x0, x1
    ret

/* rt_append_cstr(x0 = dst cursor, x1 = src C string) -> x0 = new cursor
   (points at the terminating NUL). */
.global rt_append_cstr
.type rt_append_cstr, %function
rt_append_cstr:
1:  ldrb w2, [x1], #1
    cbz  w2, 2f
    strb w2, [x0], #1
    b    1b
2:  strb wzr, [x0]
    ret

/* rt_append_i64(x0 = dst cursor, x1 = signed value) -> x0 = new cursor */
.global rt_append_i64
.type rt_append_i64, %function
rt_append_i64:
    sub  sp, sp, #32
    mov  x2, #0
    cmp  x1, #0
    b.ge 1f
    mov  x2, #1
    neg  x1, x1
1:  mov  x9, #0
    mov  x10, #10
    cbnz x1, 2f
    mov  w11, #'0'
    strb w11, [x0], #1
    strb wzr, [x0]
    b    5f
2:  udiv x11, x1, x10
    msub x12, x11, x10, x1
    add  x12, x12, #'0'
    strb w12, [sp, x9]
    add  x9, x9, #1
    mov  x1, x11
    cbnz x1, 2b
    cbz  x2, 3f
    mov  w12, #'-'
    strb w12, [x0], #1
3:  subs x9, x9, #1
    b.lt 4f
    ldrb w12, [sp, x9]
    strb w12, [x0], #1
    b    3b
4:  strb wzr, [x0]
5:  add  sp, sp, #32
    ret

/* rt_parse_i64(x0 = ptr, x1 = len) -> x0 = signed leading decimal.
   Matches lib/aoc.a68 parse_int: skip spaces, optional +/-, digits. */
.global rt_parse_i64
.type rt_parse_i64, %function
rt_parse_i64:
    mov  x2, #0
1:  cmp  x2, x1
    b.hs 2f
    ldrb w3, [x0, x2]
    cmp  w3, #0x20
    b.ne 2f
    add  x2, x2, #1
    b    1b
2:  mov  x3, #1
    cmp  x2, x1
    b.hs 4f
    ldrb w3, [x0, x2]
    cmp  w3, #'-'
    b.ne 3f
    mov  x3, #-1
    add  x2, x2, #1
    b    4f
3:  cmp  w3, #'+'
    b.ne 4f
    add  x2, x2, #1
4:  mov  x4, #0
5:  cmp  x2, x1
    b.hs 6f
    ldrb w5, [x0, x2]
    sub  w6, w5, #'0'
    cmp  w6, #9
    b.hi 6f
    mov  x7, #10
    mul  x4, x4, x7
    add  x4, x4, x6
    add  x2, x2, #1
    b    5b
6:  cmp  x3, #0
    b.ge 7f
    neg  x4, x4
7:  mov  x0, x4
    ret

/* rt_parse_i64_ws: same, but skips space/tab/CR/LF before the number. */
.global rt_parse_i64_ws
.type rt_parse_i64_ws, %function
rt_parse_i64_ws:
    mov  x2, #0
1:  cmp  x2, x1
    b.hs 2f
    ldrb w3, [x0, x2]
    cmp  w3, #0x20
    b.eq 11f
    cmp  w3, #0x09
    b.eq 11f
    cmp  w3, #0x0a
    b.eq 11f
    cmp  w3, #0x0d
    b.ne 2f
11: add  x2, x2, #1
    b    1b
2:  mov  x3, #1
    cmp  x2, x1
    b.hs 4f
    ldrb w3, [x0, x2]
    cmp  w3, #'-'
    b.ne 3f
    mov  x3, #-1
    add  x2, x2, #1
    b    4f
3:  cmp  w3, #'+'
    b.ne 4f
    add  x2, x2, #1
4:  mov  x4, #0
5:  cmp  x2, x1
    b.hs 6f
    ldrb w5, [x0, x2]
    sub  w6, w5, #'0'
    cmp  w6, #9
    b.hi 6f
    mov  x7, #10
    mul  x4, x4, x7
    add  x4, x4, x6
    add  x2, x2, #1
    b    5b
6:  cmp  x3, #0
    b.ge 7f
    neg  x4, x4
7:  mov  x0, x4
    ret

/* ------------------------------------------------------------------ */
/* Memory helpers                                                     */
/* ------------------------------------------------------------------ */

/* rt_alloc(x0 = bytes) -> x0 = zeroed anonymous mmap region. */
.global rt_alloc
.type rt_alloc, %function
rt_alloc:
    add  x1, x0, #4095
    lsr  x1, x1, #12
    lsl  x1, x1, #12
    mov  x0, #0
    mov  x2, #3                /* PROT_READ | PROT_WRITE */
    mov  x3, #0x22             /* MAP_PRIVATE | MAP_ANONYMOUS */
    mov  x4, #-1
    mov  x5, #0
    mov  x8, #222              /* mmap */
    svc  #0
    cmp  x0, #0
    b.lt 1f
    ret
1:  mov  x0, #3
    mov  x8, #93
    svc  #0

/* rt_memzero(x0 = ptr, x1 = len) */
.global rt_memzero
.type rt_memzero, %function
rt_memzero:
    mov  x2, #0
1:  cmp  x2, x1
    b.hs 2f
    strb wzr, [x0, x2]
    add  x2, x2, #1
    b    1b
2:  ret

/* rt_memcpy(x0 = dst, x1 = src, x2 = len) -> x0 = dst */
.global rt_memcpy
.type rt_memcpy, %function
rt_memcpy:
    mov  x3, #0
1:  cmp  x3, x2
    b.hs 2f
    ldrb w4, [x1, x3]
    strb w4, [x0, x3]
    add  x3, x3, #1
    b    1b
2:  ret

/* ------------------------------------------------------------------ */
/* Syscall wrappers                                                   */
/* ------------------------------------------------------------------ */

/* rt_write_fd(x0 = fd, x1 = ptr, x2 = len) */
.global rt_write_fd
.type rt_write_fd, %function
rt_write_fd:
    mov  x9, x0
1:  cbz  x2, 2f
    mov  x0, x9
    mov  x8, #64               /* write */
    svc  #0
    cmp  x0, #0
    b.le 2f
    add  x1, x1, x0
    sub  x2, x2, x0
    b    1b
2:  ret

/* rt_err_line(x0 = ptr, x1 = len): write line to stderr */
.global rt_err_line
.type rt_err_line, %function
rt_err_line:
    stp  x29, x30, [sp, #-32]!
    stp  x19, x20, [sp, #16]
    mov  x19, x0
    mov  x20, x1
    mov  x0, #2
    mov  x1, x19
    mov  x2, x20
    bl   rt_write_fd
    mov  x0, #2
    adrp x1, rt_nl
    add  x1, x1, :lo12:rt_nl
    mov  x2, #1
    bl   rt_write_fd
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #32
    ret

/* rt_err_cstr(x0 = NUL-terminated string): write it plus newline to stderr */
.global rt_err_cstr
.type rt_err_cstr, %function
rt_err_cstr:
    stp  x29, x30, [sp, #-32]!
    stp  x19, x20, [sp, #16]
    mov  x19, x0
    bl   rt_strlen
    mov  x1, x0
    mov  x0, x19
    bl   rt_err_line
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #32
    ret

/* rt_die(x0 = ptr, x1 = len): stderr line + exit(1) */
.global rt_die
.type rt_die, %function
rt_die:
    stp  x29, x30, [sp, #-16]!
    bl   rt_err_line
    mov  x0, #1
    mov  x8, #93               /* exit */
    svc  #0

/* rt_read_file_opt(x0 = path) -> x0 = buffer (0 if absent), x1 = length */
.global rt_read_file_opt
.type rt_read_file_opt, %function
rt_read_file_opt:
    stp  x29, x30, [sp, #-80]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    mov  x19, x0
    mov  x0, #-100             /* AT_FDCWD */
    mov  x1, x19
    mov  x2, #0                /* O_RDONLY */
    mov  x3, #0
    mov  x8, #56               /* openat */
    svc  #0
    cmp  x0, #0
    b.lt .Lread_absent
    mov  x19, x0               /* fd */
    mov  x0, #1048576
    bl   rt_alloc
    mov  x20, x0               /* buffer */
    mov  x21, #0               /* total read */
.Lread_loop:
    mov  x0, x19
    add  x1, x20, x21
    mov  x2, #1048576
    sub  x2, x2, x21
    mov  x8, #63               /* read */
    svc  #0
    cmp  x0, #0
    b.le .Lread_done
    add  x21, x21, x0
    b    .Lread_loop
.Lread_done:
    mov  x0, x19
    mov  x8, #57               /* close */
    svc  #0
    mov  x0, x20
    mov  x1, x21
    b    .Lread_ret
.Lread_absent:
    mov  x0, #0
    mov  x1, #0
.Lread_ret:
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #80
    ret

/* rt_read_file(x0 = path) -> x0 = buf, x1 = len; exits on failure. */
.global rt_read_file
.type rt_read_file, %function
rt_read_file:
    stp  x29, x30, [sp, #-32]!
    stp  x19, x20, [sp, #16]
    mov  x19, x0
    bl   rt_read_file_opt
    cbnz x0, .Lrf_ok
    adrp x0, rt_msg_open
    add  x0, x0, :lo12:rt_msg_open
    mov  x1, #12
    mov  x2, #2
    mov  x9, x0
    mov  x0, #2
    mov  x1, x9
    mov  x2, #12
    bl   rt_write_fd
    mov  x0, x19
    bl   rt_strlen
    mov  x1, x0
    mov  x0, #2
    mov  x2, x1
    mov  x1, x19
    bl   rt_write_fd
    mov  x0, #2
    adrp x1, rt_nl
    add  x1, x1, :lo12:rt_nl
    mov  x2, #1
    bl   rt_write_fd
    mov  x0, #1
    mov  x8, #93
    svc  #0
.Lrf_ok:
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #32
    ret

/* rt_write_text_file(x0 = path, x1 = ptr, x2 = len):
   truncate/create path, write ptr bytes plus a trailing newline. */
.global rt_write_text_file
.type rt_write_text_file, %function
rt_write_text_file:
    stp  x29, x30, [sp, #-80]!
    stp  x19, x20, [sp, #16]
    stp  x21, x22, [sp, #32]
    stp  x23, x24, [sp, #48]
    mov  x19, x0               /* path */
    mov  x20, x1               /* ptr */
    mov  x21, x2               /* len */
    mov  x0, #-100
    mov  x1, x19
    mov  x2, #0x241            /* O_WRONLY|O_CREAT|O_TRUNC */
    mov  x3, #0x1a4            /* 0644 */
    mov  x8, #56
    svc  #0
    cmp  x0, #0
    b.ge .Lwf_fd
    adrp x0, rt_msg_write
    add  x0, x0, :lo12:rt_msg_write
    mov  x1, #13
    bl   rt_err_line
    mov  x0, x19
    bl   rt_strlen
    mov  x1, x0
    mov  x0, #2
    mov  x2, x1
    mov  x1, x19
    bl   rt_write_fd
    mov  x0, #2
    adrp x1, rt_nl
    add  x1, x1, :lo12:rt_nl
    mov  x2, #1
    bl   rt_write_fd
    mov  x0, #1
    mov  x8, #93
    svc  #0
.Lwf_fd:
    mov  x22, x0               /* fd */
    mov  x0, x22
    mov  x1, x20
    mov  x2, x21
    bl   rt_write_fd
    mov  x0, x22
    adrp x1, rt_nl
    add  x1, x1, :lo12:rt_nl
    mov  x2, #1
    bl   rt_write_fd
    mov  x0, x22
    mov  x8, #57
    svc  #0
    ldp  x23, x24, [sp, #48]
    ldp  x21, x22, [sp, #32]
    ldp  x19, x20, [sp, #16]
    ldp  x29, x30, [sp], #80
    ret

.section .note.GNU-stack,"",%progbits
