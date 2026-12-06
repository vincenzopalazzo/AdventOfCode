app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

parse_u64 : Str -> U64
parse_u64 = |s| {
    List.fold(s.to_utf8(), 0.U64, |acc, x| if x >= 48 and x <= 57 { acc * 10 + U8.to_u64(x - 48) } else { acc })
}

isqrt : U64 -> U64
isqrt = |n| {
    isqrt_go(n, 0, n + 1)
}

isqrt_go : U64, U64, U64 -> U64
isqrt_go = |n, lo, hi| {
    if hi <= lo {
        lo
    } else {
        mid = (lo + hi + 1) / 2
        if mid <= n / mid {
            isqrt_go(n, mid, hi)
        } else {
            isqrt_go(n, lo, mid - 1)
        }
    }
}

part1_presents_at : U64 -> U64
part1_presents_at = |n| {
    part1_go(n, 1, isqrt(n), 0)
}

part1_go : U64, U64, U64, U64 -> U64
part1_go = |n, d, root, total| {
    if d > root {
        total
    } else if n % d == 0 {
        other = n / d
        add_d = d * 10
        add_other = if other == d { 0 } else { other * 10 }
        part1_go(n, d + 1, root, total + add_d + add_other)
    } else {
        part1_go(n, d + 1, root, total)
    }
}

part2_presents_at : U64 -> U64
part2_presents_at = |n| {
    part2_go(n, 1, isqrt(n), 0)
}

part2_go : U64, U64, U64, U64 -> U64
part2_go = |n, d, root, total| {
    if d > root {
        total
    } else if n % d == 0 {
        other = n / d
        add_d = if n <= d * 50 { d * 11 } else { 0 }
        add_other = if other == d or n > other * 50 { 0 } else { other * 11 }
        part2_go(n, d + 1, root, total + add_d + add_other)
    } else {
        part2_go(n, d + 1, root, total)
    }
}

find_house1 : U64, U64 -> U64
find_house1 = |target, house| {
    if part1_presents_at(house) >= target {
        house
    } else {
        find_house1(target, house + 1)
    }
}

find_house2 : U64, U64 -> U64
find_house2 = |target, house| {
    if part2_presents_at(house) >= target {
        house
    } else {
        find_house2(target, house + 1)
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    target = parse_u64(Str.trim(input))
    answer1 = find_house1(target, 1)
    answer2 = find_house2(target, 1)
    _ = Stdout.line!("part1 ${answer1.to_str()}")
    _ = Stdout.line!("part2 ${answer2.to_str()}")
    Ok({})
}
