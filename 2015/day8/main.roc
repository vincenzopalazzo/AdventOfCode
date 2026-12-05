app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

# in-memory length of the value of a quoted literal (bytes of the raw source line)
mem_count : List(U8) -> U64
mem_count = |b| {
    # walk from 1 to len-2 (skip outer quotes)
    inner_go(b, 1, List.len(b) - 1, 0)
}

inner_go : List(U8), U64, U64, U64 -> U64
inner_go = |b, i, end, acc| {
    if i >= end {
        acc
    } else {
        c = List.get(b, i) ?? 0
        if c == 92 {  # backslash
            n = List.get(b, i + 1) ?? 0
            if n == 120 {  # x
                inner_go(b, i + 4, end, acc + 1)
            } else {        # \\ or \"
                inner_go(b, i + 2, end, acc + 1)
            }
        } else {
            inner_go(b, i + 1, end, acc + 1)
        }
    }
}

raw_diff1 : List(U8) -> U64
raw_diff1 = |b| List.len(b) - mem_count(b)

line_diff2 : List(U8) -> U64
line_diff2 = |b| {
    quotes = List.count_if(b, |x| x == 34)
    backslashes = List.count_if(b, |x| x == 92)
    2 + quotes + backslashes
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    lines = List.keep_if(input.split_on("\n"), |l| !l.is_empty())

    p1 = List.fold(lines, 0.U64, |acc, l| acc + raw_diff1(l.to_utf8()))
    p2 = List.fold(lines, 0.U64, |acc, l| acc + line_diff2(l.to_utf8()))

    _ = Stdout.line!("part1 ${p1.to_str()}")
    _ = Stdout.line!("part2 ${p2.to_str()}")
    Ok({})
}
