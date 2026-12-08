app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

check_window : List(U8), U64, U64, U64 -> Bool
check_window = |b, start, i, n| {
    if i >= n {
        True
    } else {
        x = List.get(b, start + i) ?? 0
        if check_inner(b, start, start + i + 1, start + n, x) {
            check_window(b, start, i + 1, n)
        } else {
            False
        }
    }
}

check_inner : List(U8), U64, U64, U64, U8 -> Bool
check_inner = |b, start, j, end, x| {
    if j >= end {
        True
    } else if (List.get(b, j) ?? 1) == x {
        False
    } else {
        check_inner(b, start, j + 1, end, x)
    }
}

find_marker : List(U8), U64, U64 -> U64
find_marker = |b, i, n| {
    len = List.len(b)
    if i + n > len {
        0
    } else if check_window(b, i, 0, n) {
        i + n
    } else {
        find_marker(b, i + 1, n)
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    b = List.keep_if(Str.to_utf8(Str.from_utf8(bytes) ?? ""), |x| x != 10)
    _ = Stdout.line!("part1 ${U64.to_str(find_marker(b, 0, 4))}")
    _ = Stdout.line!("part2 ${U64.to_str(find_marker(b, 0, 14))}")
    Ok({})
}
