app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

parse_abs : Str -> U64
parse_abs = |s| {
    List.fold(s.to_utf8(), 0.U64, |acc, x| if x >= 48 and x <= 57 { acc * 10 + U8.to_u64(x - 48) } else { acc })
}

jump : U64, Str -> U64
jump = |idx, off| {
    if Str.starts_with(off, "-") {
        d = parse_abs(Str.split_on(off, "-") |> List.get(1) ?? "0")
        if idx >= d { idx - d } else { 100000000.U64 }
    } else {
        d = parse_abs(Str.split_on(off, "+") |> List.get(1) ?? "0")
        idx + d
    }
}

exec_lines : List(Str), U64, U64, U64 -> U64
exec_lines = |lines, idx, a, b| {
    if idx >= List.len(lines) {
        b
    } else {
        l = List.get(lines, idx) ?? ""
        instr = Str.split_on(Str.trim(l), " ")
        op = List.get(instr, 0) ?? ""

        arg1 = List.get(instr, 1) ?? ""
        reg1 = Str.split_on(arg1, ",") |> List.get(0) ?? "a"
        off_str = List.get(instr, List.len(instr) - 1) ?? "+0"

        if op == "hlf" {
            if reg1 == "a" { exec_lines(lines, idx + 1, a // 2, b) } else { exec_lines(lines, idx + 1, a, b // 2) }
        } else if op == "tpl" {
            if reg1 == "a" { exec_lines(lines, idx + 1, a * 3, b) } else { exec_lines(lines, idx + 1, a, b * 3) }
        } else if op == "inc" {
            if reg1 == "a" { exec_lines(lines, idx + 1, a + 1, b) } else { exec_lines(lines, idx + 1, a, b + 1) }
        } else if op == "jmp" {
            exec_lines(lines, jump(idx, off_str), a, b)
        } else if op == "jie" {
            target = if reg1 == "a" { a } else { b }
            if target % 2 == 0 { exec_lines(lines, jump(idx, off_str), a, b) } else { exec_lines(lines, idx + 1, a, b) }
        } else if op == "jio" {
            target = if reg1 == "a" { a } else { b }
            if target == 1 { exec_lines(lines, jump(idx, off_str), a, b) } else { exec_lines(lines, idx + 1, a, b) }
        } else {
            exec_lines(lines, idx + 1, a, b)
        }
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    lines = List.keep_if(input.split_on("\n"), |l| !Str.trim(l).is_empty())

    part1 = exec_lines(lines, 0.U64, 0.U64, 0.U64)
    part2 = exec_lines(lines, 0.U64, 1.U64, 0.U64)
    _ = Stdout.line!("part1 ${part1.to_str()}")
    _ = Stdout.line!("part2 ${part2.to_str()}")
    Ok({})
}
