app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

parse_i64 : Str -> I64
parse_i64 = |s| I64.from_str(s) ?? 0

abs64 : I64 -> I64
abs64 = |x| {
    if x < 0 { 0 - x } else { x }
}

exec_cycles : {cycle: I64, x: I64, sum: I64, rows: List(Str), cur: Str}, I64, I64 -> {cycle: I64, x: I64, sum: I64, rows: List(Str), cur: Str}
exec_cycles = |state, n, delta| {
    if n == 0 {
        { cycle: state.cycle, x: state.x + delta, sum: state.sum, rows: state.rows, cur: state.cur }
    } else {
        cycle = state.cycle
        pos = (cycle - 1) % 40
        ch = if abs64(state.x - pos) <= 1 { "#" } else { "." }
        cur2 = Str.concat(state.cur, ch)
        row_done = pos == 39
        rows2 = if row_done { List.append(state.rows, cur2) } else { state.rows }
        cur3 = if row_done { "" } else { cur2 }
        add = if cycle % 40 == 20 { cycle * state.x } else { 0 }
        exec_cycles({ cycle: cycle + 1, x: state.x, sum: state.sum + add, rows: rows2, cur: cur3 }, n - 1, delta)
    }
}

print_rows! : List(Str), U64 => Try({}, [Exit(I32), Interrupted])
print_rows! = |rows, i| {
    if i >= List.len(rows) {
        Ok({})
    } else {
        _ = Stdout.line!(List.get(rows, i) ?? "")
        print_rows!(rows, i + 1)
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    lines = Str.split_on(Str.from_utf8(bytes) ?? "", "\n") |> List.keep_if(|l| l != "")
    start = { cycle: 1.I64, x: 1, sum: 0, rows: [], cur: "" }
    final = List.fold(lines, start, |state, line| {
        toks = Str.split_on(line, " ")
        op = List.get(toks, 0) ?? "noop"
        if op == "noop" {
            exec_cycles(state, 1, 0)
        } else {
            delta = parse_i64(List.get(toks, 1) ?? "0")
            exec_cycles(state, 2, delta)
        }
    })
    _ = Stdout.line!("part1 ${I64.to_str(final.sum)}")
    print_rows!(final.rows, 0)
}
