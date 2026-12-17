/* main.s — command-line harness for the assembly solutions.

   Mirrors 2026/main.a68:
       aoc --day N --problem P [--example] [--input dir] [--output dir]
   It reads   <in>/aoc2026_dayN[eg]_esP.in
   writes     <out>/aoc2026_dayN[eg]_esP.result
   prints the answer on stdout, and if <out>/...out exists compares the
   trimmed answer with it, printing "ok" or "mismatch" on stderr.

   _start receives the Linux initial stack: [sp] = argc, [sp+8] = argv[0].
   No libc startup runs, so we read those two slots ourselves. */

.section .bss
.align 8
main_name:   .skip 256
main_path:   .skip 1024
main_msgbuf: .skip 512
g_indir:     .skip 8
g_outdir:    .skip 8
g_rawptr:    .skip 8
g_rawlen:    .skip 8

.section .rodata
.align 3
usage1:
    .asciz "usage: aoc --day N --problem N [--example] [--input dir] [--output dir]"
usage2:
    .asciz "  reads  input/aoc2026_dayN[eg]_esP.in"
usage3:
    .asciz "  checks output/aoc2026_dayN[eg]_esP.out when that file exists"
usage4:
    .asciz "  writes output/aoc2026_dayN[eg]_esP.result"
s_help:      .asciz "--help"
s_h:         .asciz "-h"
s_example:   .asciz "--example"
s_e:         .asciz "-e"
s_day:       .asciz "--day"
s_d:         .asciz "-d"
s_problem:   .asciz "--problem"
s_b:         .asciz "-b"
s_input:     .asciz "--input"
s_i:         .asciz "-i"
s_output:    .asciz "--output"
s_o:         .asciz "-o"
s_default_in:  .asciz "input"
s_default_out: .asciz "output"
s_slash:       .asciz "/"
s_dot_in:      .asciz ".in"
s_dot_out:     .asciz ".out"
s_dot_result:  .asciz ".result"
s_name_prefix: .asciz "aoc2026_day"
s_name_eg:     .asciz "eg"
s_name_es:     .asciz "_es"
s_missing_val: .asciz "missing value for "
s_unknown_arg: .asciz "unknown argument "
s_nosol1:      .asciz "no solution for day "
s_nosol2:      .asciz " problem "
s_ok:          .asciz "ok"
s_mismatch:    .asciz "mismatch"
s_got:         .asciz "got      "
s_expected:    .asciz "expected "
s_noexp:       .asciz "no expected output, wrote "
s_nl:          .ascii "\n"

/* Dispatch table: { day (word), problem (word), function (quad) }. */
.align 3
dispatch_tab:
    .word 0, 1
    .quad solve_0_1
    .word 1, 1
    .quad solve_1_1
    .word 1, 2
    .quad solve_1_2
    .word 2, 1
    .quad solve_2_1
    .word 2, 2
    .quad solve_2_2
    .word 3, 1
    .quad solve_3_1
    .word 3, 2
    .quad solve_3_2
    .word 4, 1
    .quad solve_4_1
    .word 4, 2
    .quad solve_4_2
    .word 5, 1
    .quad solve_5_1
    .word 5, 2
    .quad solve_5_2
    .word 6, 1
    .quad solve_6_1
    .word 6, 2
    .quad solve_6_2
    .word 7, 1
    .quad solve_7_1
    .word 7, 2
    .quad solve_7_2
    .word 8, 1
    .quad solve_8_1
    .word 8, 2
    .quad solve_8_2
    .word 9, 1
    .quad solve_9_1
    .word 9, 2
    .quad solve_9_2
    .word 10, 1
    .quad solve_10_1
    .word 10, 2
    .quad solve_10_2
    .word 11, 1
    .quad solve_11_1
    .word 11, 2
    .quad solve_11_2
    .word 12, 1
    .quad solve_12_1
    .word -1, -1
    .quad 0

.section .text
.global _start
.type _start, %function
_start:
    ldr  x19, [sp]             /* argc */
    add  x20, sp, #8           /* argv pointer */
    mov  x21, #1               /* argv index (argv[0] is the program) */
    mov  x22, #0               /* day */
    mov  x23, #0               /* problem */
    mov  x24, #0               /* example flag */
    mov  x25, #0               /* got_day */
    mov  x26, #0               /* got_problem */
    adrp x27, s_default_in
    add  x27, x27, :lo12:s_default_in
    adrp x28, s_default_out
    add  x28, x28, :lo12:s_default_out

    cmp  x19, #2
    b.lt .Lusage2

.Larg_loop:
    cmp  x21, x19
    b.ge .Largs_done
    ldr  x10, [x20, x21, lsl #3]   /* current argument */
    mov  x11, x10                  /* keep for messages */
    mov  x0, x10
    adrp x1, s_help
    add  x1, x1, :lo12:s_help
    bl   rt_cstr_eq
    cbnz x0, .Lusage0
    mov  x0, x11
    adrp x1, s_h
    add  x1, x1, :lo12:s_h
    bl   rt_cstr_eq
    cbnz x0, .Lusage0
    mov  x0, x11
    adrp x1, s_example
    add  x1, x1, :lo12:s_example
    bl   rt_cstr_eq
    cbnz x0, .Lset_example
    mov  x0, x11
    adrp x1, s_e
    add  x1, x1, :lo12:s_e
    bl   rt_cstr_eq
    cbnz x0, .Lset_example

    /* takes-value flags */
    mov  x12, #0
    mov  x0, x11
    adrp x1, s_day
    add  x1, x1, :lo12:s_day
    bl   rt_cstr_eq
    cbnz x0, .Lflag_day
    mov  x0, x11
    adrp x1, s_d
    add  x1, x1, :lo12:s_d
    bl   rt_cstr_eq
    cbnz x0, .Lflag_day
    mov  x0, x11
    adrp x1, s_problem
    add  x1, x1, :lo12:s_problem
    bl   rt_cstr_eq
    cbnz x0, .Lflag_prob
    mov  x0, x11
    adrp x1, s_b
    add  x1, x1, :lo12:s_b
    bl   rt_cstr_eq
    cbnz x0, .Lflag_prob
    mov  x0, x11
    adrp x1, s_input
    add  x1, x1, :lo12:s_input
    bl   rt_cstr_eq
    cbnz x0, .Lflag_in
    mov  x0, x11
    adrp x1, s_i
    add  x1, x1, :lo12:s_i
    bl   rt_cstr_eq
    cbnz x0, .Lflag_in
    mov  x0, x11
    adrp x1, s_output
    add  x1, x1, :lo12:s_output
    bl   rt_cstr_eq
    cbnz x0, .Lflag_out
    mov  x0, x11
    adrp x1, s_o
    add  x1, x1, :lo12:s_o
    bl   rt_cstr_eq
    cbnz x0, .Lflag_out

    /* unknown argument */
    mov  x0, #2
    adrp x1, s_unknown_arg
    add  x1, x1, :lo12:s_unknown_arg
    bl   rt_strlen
    mov  x2, x0
    mov  x0, #2
    adrp x1, s_unknown_arg
    add  x1, x1, :lo12:s_unknown_arg
    bl   rt_write_fd
    mov  x0, x11
    bl   rt_strlen
    mov  x2, x0
    mov  x0, #2
    mov  x1, x11
    bl   rt_write_fd
    mov  x0, #2
    adrp x1, s_nl
    add  x1, x1, :lo12:s_nl
    mov  x2, #1
    bl   rt_write_fd
    b    .Lusage2

.Lset_example:
    mov  x24, #1
    b    .Larg_next

.Lflag_day:
    mov  x12, #1
    b    .Lneed_value
.Lflag_prob:
    mov  x12, #2
    b    .Lneed_value
.Lflag_in:
    mov  x12, #3
    b    .Lneed_value
.Lflag_out:
    mov  x12, #4

.Lneed_value:
    add  x13, x21, #1
    cmp  x13, x19
    b.ge .Lmissing_value
    mov  x21, x13
    ldr  x14, [x20, x21, lsl #3]   /* value string */
    cmp  x12, #1
    b.ne .Lnv_prob
    mov  x0, x14
    bl   rt_strlen
    mov  x1, x0
    mov  x0, x14
    bl   rt_parse_i64
    mov  x22, x0
    mov  x25, #1
    b    .Larg_next
.Lnv_prob:
    cmp  x12, #2
    b.ne .Lnv_in
    mov  x0, x14
    bl   rt_strlen
    mov  x1, x0
    mov  x0, x14
    bl   rt_parse_i64
    mov  x23, x0
    mov  x26, #1
    b    .Larg_next
.Lnv_in:
    cmp  x12, #3
    b.ne .Lnv_out
    mov  x27, x14
    b    .Larg_next
.Lnv_out:
    mov  x28, x14

.Larg_next:
    add  x21, x21, #1
    b    .Larg_loop

.Lmissing_value:
    mov  x0, #2
    adrp x1, s_missing_val
    add  x1, x1, :lo12:s_missing_val
    bl   rt_strlen
    mov  x2, x0
    mov  x0, #2
    adrp x1, s_missing_val
    add  x1, x1, :lo12:s_missing_val
    bl   rt_write_fd
    mov  x0, x11
    bl   rt_strlen
    mov  x2, x0
    mov  x0, #2
    mov  x1, x11
    bl   rt_write_fd
    mov  x0, #2
    adrp x1, s_nl
    add  x1, x1, :lo12:s_nl
    mov  x2, #1
    bl   rt_write_fd
    b    .Lusage2

.Largs_done:
    cmp  x25, #0
    b.eq .Lusage2
    cmp  x26, #0
    b.eq .Lusage2
    adrp x0, g_indir
    add  x0, x0, :lo12:g_indir
    str  x27, [x0]
    adrp x0, g_outdir
    add  x0, x0, :lo12:g_outdir
    str  x28, [x0]

    /* build name: aoc2026_day<day>[eg]_es<problem> */
    adrp x19, main_name
    add  x19, x19, :lo12:main_name
    mov  x0, x19
    adrp x1, s_name_prefix
    add  x1, x1, :lo12:s_name_prefix
    bl   rt_append_cstr
    mov  x1, x22
    bl   rt_append_i64
    cbz  x24, .Lno_eg
    adrp x1, s_name_eg
    add  x1, x1, :lo12:s_name_eg
    bl   rt_append_cstr
.Lno_eg:
    adrp x1, s_name_es
    add  x1, x1, :lo12:s_name_es
    bl   rt_append_cstr
    mov  x1, x23
    bl   rt_append_i64

    /* build input path: indir / name .in */
    adrp x14, main_path
    add  x14, x14, :lo12:main_path
    mov  x0, x14
    adrp x1, g_indir
    add  x1, x1, :lo12:g_indir
    ldr  x1, [x1]
    bl   rt_append_cstr
    adrp x1, s_slash
    add  x1, x1, :lo12:s_slash
    bl   rt_append_cstr
    mov  x1, x19
    bl   rt_append_cstr
    adrp x1, s_dot_in
    add  x1, x1, :lo12:s_dot_in
    bl   rt_append_cstr
    adrp x0, main_path
    add  x0, x0, :lo12:main_path
    bl   rt_read_file
    adrp x2, g_rawptr
    add  x2, x2, :lo12:g_rawptr
    str  x0, [x2]
    adrp x2, g_rawlen
    add  x2, x2, :lo12:g_rawlen
    str  x1, [x2]

    /* dispatch */
    adrp x14, dispatch_tab
    add  x14, x14, :lo12:dispatch_tab
.Ldisp_loop:
    ldr  w15, [x14]
    cmn  w15, #1
    b.eq .Lno_solution
    ldr  w16, [x14, #4]
    cmp  w15, w22
    b.ne .Ldisp_next
    cmp  w16, w23
    b.ne .Ldisp_next
    ldr  x17, [x14, #8]
    adrp x0, g_rawptr
    add  x0, x0, :lo12:g_rawptr
    ldr  x0, [x0]
    adrp x1, g_rawlen
    add  x1, x1, :lo12:g_rawlen
    ldr  x1, [x1]
    blr  x17
    b    .Lhave_answer
.Ldisp_next:
    add  x14, x14, #16
    b    .Ldisp_loop

.Lno_solution:
    bl   rt_reset
    adrp x0, s_nosol1
    add  x0, x0, :lo12:s_nosol1
    bl   rt_emit_cstr
    mov  x0, x22
    bl   rt_emit_i64
    adrp x0, s_nosol2
    add  x0, x0, :lo12:s_nosol2
    bl   rt_emit_cstr
    mov  x0, x23
    bl   rt_emit_i64
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    bl   rt_strlen
    mov  x1, x0
    adrp x0, rt_resbuf
    add  x0, x0, :lo12:rt_resbuf
    bl   rt_err_line
    mov  x0, #2
    mov  x8, #93
    svc  #0

.Lhave_answer:
    mov  x19, x0                   /* got ptr */
    bl   rt_strlen
    mov  x20, x0                   /* got len */

    /* stdout: got + newline */
    mov  x0, #1
    mov  x1, x19
    mov  x2, x20
    bl   rt_write_fd
    mov  x0, #1
    adrp x1, s_nl
    add  x1, x1, :lo12:s_nl
    mov  x2, #1
    bl   rt_write_fd

    /* output path: outdir / name .result */
    adrp x21, main_path
    add  x21, x21, :lo12:main_path
    mov  x0, x21
    adrp x1, g_outdir
    add  x1, x1, :lo12:g_outdir
    ldr  x1, [x1]
    bl   rt_append_cstr
    adrp x1, s_slash
    add  x1, x1, :lo12:s_slash
    bl   rt_append_cstr
    adrp x1, main_name
    add  x1, x1, :lo12:main_name
    bl   rt_append_cstr
    adrp x1, s_dot_result
    add  x1, x1, :lo12:s_dot_result
    bl   rt_append_cstr
    adrp x0, main_path
    add  x0, x0, :lo12:main_path
    mov  x1, x19
    mov  x2, x20
    bl   rt_write_text_file

    /* expected path: outdir / name .out */
    adrp x21, main_path
    add  x21, x21, :lo12:main_path
    mov  x0, x21
    adrp x1, g_outdir
    add  x1, x1, :lo12:g_outdir
    ldr  x1, [x1]
    bl   rt_append_cstr
    adrp x1, s_slash
    add  x1, x1, :lo12:s_slash
    bl   rt_append_cstr
    adrp x1, main_name
    add  x1, x1, :lo12:main_name
    bl   rt_append_cstr
    adrp x1, s_dot_out
    add  x1, x1, :lo12:s_dot_out
    bl   rt_append_cstr
    adrp x0, main_path
    add  x0, x0, :lo12:main_path
    bl   rt_read_file_opt
    cbnz x0, .Lhave_expected

    /* no expected output file */
    adrp x21, main_msgbuf
    add  x21, x21, :lo12:main_msgbuf
    mov  x0, x21
    adrp x1, s_noexp
    add  x1, x1, :lo12:s_noexp
    bl   rt_append_cstr
    adrp x1, main_name
    add  x1, x1, :lo12:main_name
    bl   rt_append_cstr
    mov  x0, x21
    bl   rt_strlen
    mov  x1, x0
    mov  x0, x21
    bl   rt_err_line
    mov  x0, #0
    mov  x8, #93
    svc  #0

.Lhave_expected:
    mov  x21, x0
    mov  x22, x1
    mov  x0, x19
    mov  x1, x20
    bl   rt_trim_len
    mov  x20, x0
    mov  x0, x21
    mov  x1, x22
    bl   rt_trim_len
    mov  x22, x0
    mov  x0, x19
    mov  x1, x20
    mov  x2, x21
    mov  x3, x22
    bl   rt_streq
    cbnz x0, .Lok

    /* mismatch diagnostics */
    adrp x0, s_mismatch
    add  x0, x0, :lo12:s_mismatch
    bl   rt_err_cstr
    mov  x0, #2
    adrp x1, s_got
    add  x1, x1, :lo12:s_got
    mov  x2, #9
    bl   rt_write_fd
    mov  x0, #2
    mov  x1, x19
    mov  x2, x20
    bl   rt_write_fd
    mov  x0, #2
    adrp x1, s_nl
    add  x1, x1, :lo12:s_nl
    mov  x2, #1
    bl   rt_write_fd
    mov  x0, #2
    adrp x1, s_expected
    add  x1, x1, :lo12:s_expected
    mov  x2, #9
    bl   rt_write_fd
    mov  x0, #2
    mov  x1, x21
    mov  x2, x22
    bl   rt_write_fd
    mov  x0, #2
    adrp x1, s_nl
    add  x1, x1, :lo12:s_nl
    mov  x2, #1
    bl   rt_write_fd
    mov  x0, #1
    mov  x8, #93
    svc  #0

.Lok:
    adrp x0, s_ok
    add  x0, x0, :lo12:s_ok
    bl   rt_err_cstr
    mov  x0, #0
    mov  x8, #93
    svc  #0

.Lusage2:
    mov  x0, #2
    b    .Lusage_common
.Lusage0:
    mov  x0, #0
.Lusage_common:
    mov  x19, x0
    adrp x0, usage1
    add  x0, x0, :lo12:usage1
    bl   rt_err_cstr
    adrp x0, usage2
    add  x0, x0, :lo12:usage2
    bl   rt_err_cstr
    adrp x0, usage3
    add  x0, x0, :lo12:usage3
    bl   rt_err_cstr
    adrp x0, usage4
    add  x0, x0, :lo12:usage4
    bl   rt_err_cstr
    mov  x0, x19
    mov  x8, #93
    svc  #0

.section .note.GNU-stack,"",%progbits
