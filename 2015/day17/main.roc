app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

target : I64
target = 150

count_ways : List(I64), U64, I64 -> I64
count_ways = |items, i, remaining| {
    if i == List.len(items) {
        if remaining == 0 {
            1
        } else {
            0
        }
    } else {
        size = List.get(items, i) ?? 0
        skip = count_ways(items, i + 1, remaining)
        take = count_ways(items, i + 1, remaining - size)
        skip + take
    }
}

count_exact : List(I64), U64, I64, U64 -> I64
count_exact = |items, i, remaining, picks_left| {
    if picks_left == 0 {
        if remaining == 0 {
            1
        } else {
            0
        }
    } else if i == List.len(items) {
        0
    } else {
        size = List.get(items, i) ?? 0
        skip = count_exact(items, i + 1, remaining, picks_left)
        take = count_exact(items, i + 1, remaining - size, picks_left - 1)
        skip + take
    }
}

find_min_answer : List(I64), U64 -> I64
find_min_answer = |items, s| {
    n = List.len(items)
    if s > n {
        -1
    } else {
        c = count_exact(items, 0, target, s)
        if c > 0 {
            c
        } else {
            find_min_answer(items, s + 1)
        }
    }
}

parse_i64 : Str -> I64
parse_i64 = |s| {
    I64.from_str(Str.trim(s)) ?? 0
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    lines = List.keep_if(input.split_on("\n"), |l| !l.is_empty())
    items = List.map(lines, parse_i64)

    answer = count_ways(items, 0, target)
    _ = Stdout.line!("part1 ${answer.to_str()}")
    _ = Stdout.line!("part2 ${find_min_answer(items, 1).to_str()}")
    Ok({})
}
