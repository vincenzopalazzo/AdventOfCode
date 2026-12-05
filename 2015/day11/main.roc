app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.OsStr

scan_straight : List(U8), U64 -> Bool
scan_straight = |b, i| {
    if i + 2 >= List.len(b) {
        False
    } else {
        x = List.get(b, i) ?? 0
        y = List.get(b, i + 1) ?? 0
        z = List.get(b, i + 2) ?? 0
        if x + 1 == y and y + 1 == z {
            True
        } else {
            scan_straight(b, i + 1)
        }
    }
}

contains_straight : List(U8) -> Bool
contains_straight = |b| scan_straight(b, 0)

has_forbidden : List(U8) -> Bool
has_forbidden = |b| {
    List.fold(b, False, |acc, x| acc or x == 105 or x == 111 or x == 108)
}

list_u8_contains : List(U8), U8 -> Bool
list_u8_contains = |xs, x| List.fold(xs, False, |acc, v| acc or v == x)

scan_pairs : List(U8), U64, List(U8) -> Bool
scan_pairs = |b, i, pairs| {
    if List.len(pairs) >= 2 {
        True
    } else if i + 1 >= List.len(b) {
        False
    } else {
        x = List.get(b, i) ?? 0
        y = List.get(b, i + 1) ?? 0
        if x == y {
            pairs2 = if list_u8_contains(pairs, x) { pairs } else { List.append(pairs, x) }
            scan_pairs(b, i + 2, pairs2)
        } else {
            scan_pairs(b, i + 1, pairs)
        }
    }
}

two_pairs : List(U8) -> Bool
two_pairs = |b| scan_pairs(b, 0, [])

is_valid : List(U8) -> Bool
is_valid = |b| {
    contains_straight(b) and !has_forbidden(b) and two_pairs(b)
}

increment : List(U8) -> List(U8)
increment = |b| {
    go_inc(b, List.len(b) - 1)
}

go_inc : List(U8), U64 -> List(U8)
go_inc = |b, i| {
    x = List.get(b, i) ?? 0
    if x == 122 {
        if i == 0 {
            List.set(b, 0, 97) ?? b
        } else {
            go_inc(List.set(b, i, 97) ?? b, i - 1)
        }
    } else {
        List.set(b, i, x + 1) ?? b
    }
}

next_valid : List(U8) -> List(U8)
next_valid = |b| {
    c = increment(b)
    if is_valid(c) {
        c
    } else {
        next_valid(c)
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    start = "cqjxjnds".to_utf8()
    p1 = next_valid(start)
    p2 = next_valid(p1)
    _ = Stdout.line!("part1 ${Str.from_utf8(p1) ?? ""}")
    _ = Stdout.line!("part2 ${Str.from_utf8(p2) ?? ""}")
    Ok({})
}
