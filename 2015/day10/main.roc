app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

step : List(U8) -> List(U8)
step = |s| {
    go(s, 0, [])
}

go : List(U8), U64, List(U8) -> List(U8)
go = |s, i, acc| {
    if i >= List.len(s) {
        acc
    } else {
        d = List.get(s, i) ?? 0
        j = count_run(s, i + 1, d, 1.U8)
        len = i + U8.to_u64(j)
        acc2 = List.concat(acc, [j + 48, d])
        go(s, len, acc2)
    }
}

count_run : List(U8), U64, U8, U8 -> U8
count_run = |s, i, d, n| {
    if i < List.len(s) and List.get(s, i) ?? 0 == d {
        count_run(s, i + 1, d, n + 1)
    } else {
        n
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    seed = List.keep_if(input.split_on("\n"), |l| !l.is_empty())
    start = List.get(seed, 0) ?? ""
    current = start.to_utf8()
    after40 = List.fold(List.repeat(0, 40), current, |acc, _| step(acc))
    after50 = List.fold(List.repeat(0, 10), after40, |acc, _| step(acc))

    _ = Stdout.line!("part1 ${(List.len(after40)).to_str()}")
    _ = Stdout.line!("part2 ${(List.len(after50)).to_str()}")
    Ok({})
}
