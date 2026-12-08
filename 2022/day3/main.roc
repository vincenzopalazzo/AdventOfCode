app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

priority : U8 -> U64
priority = |c| {
    if c >= 97 and c <= 122 {
        1 + U8.to_u64(c - 97)
    } else if c >= 65 and c <= 90 {
        27 + U8.to_u64(c - 65)
    } else {
        0
    }
}

contains_byte : List(U8), U8 -> Bool
contains_byte = |xs, b| {
    List.any(xs, |x| x == b)
}

common_of : List(U8), List(U8) -> List(U8)
common_of = |xs, ys| {
    List.keep_if(xs, |x| contains_byte(ys, x))
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    str = Str.from_utf8(bytes) ?? ""
    lines = List.keep_if(Str.split_on(str, "\n"), |l| l != "")

    # part 1: find the one byte shared between the two compartments
    p1 = List.fold(lines, 0.U64, |acc, line| {
        b = Str.to_utf8(line)
        half = List.len(b) // 2
        left = List.take_first(b, half)
        right = List.drop_first(b, half)
        found = List.get(common_of(left, right), 0) ?? 0
        acc + priority(found)
    })

    # part 2: groups of three consecutive lines
    grouped = List.fold(lines, { sum: 0.U64, buf: [] }, |state, line| {
        buf = List.append(state.buf, line)
        if List.len(buf) == 3 {
            a = Str.to_utf8(List.get(buf, 0) ?? "")
            b = Str.to_utf8(List.get(buf, 1) ?? "")
            c = Str.to_utf8(List.get(buf, 2) ?? "")
            both = common_of(a, b)
            found = List.get(common_of(both, c), 0) ?? 0
            { sum: state.sum + priority(found), buf: [] }
        } else {
            { sum: state.sum, buf: buf }
        }
    })
    p2 = grouped.sum

    _ = Stdout.line!("part1 ${p1.to_str()}")
    _ = Stdout.line!("part2 ${p2.to_str()}")
    Ok({})
}
