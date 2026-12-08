app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

parse_u64 : Str -> U64
parse_u64 = |s| {
    List.fold(Str.to_utf8(s), 0.U64, |acc, x| {
        if x >= 48 and x <= 57 {
            acc * 10 + U8.to_u64(x - 48)
        } else {
            acc
        }
    })
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    str = Str.from_utf8(bytes) ?? ""
    lines = List.keep_if(Str.split_on(str, "\n"), |l| l != "")
    (p1, p2) = List.fold(lines, (0.U64, 0.U64), |acc, line| {
        (a1, a2) = acc
        pair = Str.split_on(line, ",")
        range_a = List.get(pair, 0) ?? ""
        range_b = List.get(pair, 1) ?? ""
        ab = Str.split_on(range_a, "-")
        bb = Str.split_on(range_b, "-")
        a_lo = parse_u64(List.get(ab, 0) ?? "0")
        a_hi = parse_u64(List.get(ab, 1) ?? "0")
        b_lo = parse_u64(List.get(bb, 0) ?? "0")
        b_hi = parse_u64(List.get(bb, 1) ?? "0")
        full = (a_lo <= b_lo and a_hi >= b_hi) or (b_lo <= a_lo and b_hi >= a_hi)
        overlap = a_lo <= b_hi and b_lo <= a_hi
        (a1 + (if full { 1.U64 } else { 0.U64 }), a2 + (if overlap { 1.U64 } else { 0.U64 }))
    })
    _ = Stdout.line!("part1 ${p1.to_str()}")
    _ = Stdout.line!("part2 ${p2.to_str()}")
    Ok({})
}
