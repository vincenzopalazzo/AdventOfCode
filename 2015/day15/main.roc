app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

parse_i64 : Str -> I64
parse_i64 = |s| {
    I64.from_str(List.get(Str.split_on(s, ","), 0) ?? "0") ?? 0
}

parse_line : Str -> { cap : I64, dur : I64, fla : I64, tex : I64, cal : I64 }
parse_line = |l| {
    toks = Str.split_on(l, " ")
    cap = parse_i64(List.get(toks, 2) ?? "0")
    dur = parse_i64(List.get(toks, 4) ?? "0")
    fla = parse_i64(List.get(toks, 6) ?? "0")
    tex = parse_i64(List.get(toks, 8) ?? "0")
    cal = parse_i64(List.get(toks, 10) ?? "0")
    { cap, dur, fla, tex, cal }
}

clamp0 : I64 -> I64
clamp0 = |x| {
    if x < 0 { 0.I64 } else { x }
}

range_i64 : I64 -> List(I64)
range_i64 = |n| build_range(n, [])

build_range : I64, List(I64) -> List(I64)
build_range = |i, acc| {
    if i < 0 {
        acc
    } else {
        build_range(i - 1, List.concat([i], acc))
    }
}

# all lists of k non-negative amounts summing to rem
compositions : U64, I64 -> List(List(I64))
compositions = |k, rem| {
    if rem < 0 {
        []
    } else if (k == 1) {
        [[rem]]
    } else {
        List.fold(range_i64(rem), [], |acc, f| {
            sub = compositions(k - 1, rem - f)
            List.concat(acc, List.map(sub, |s| List.concat([f], s)))
        })
    }
}

totals : List({ cap : I64, dur : I64, fla : I64, tex : I64, cal : I64 }), List(I64) -> { cap : I64, dur : I64, fla : I64, tex : I64, cal : I64 }
totals = |ing, amounts| {
    List.fold(make_idx(List.len(ing)), { cap: 0.I64, dur: 0.I64, fla: 0.I64, tex: 0.I64, cal: 0.I64 }, |acc, i| {
        ig = List.get(ing, i) ?? { cap: 0.I64, dur: 0.I64, fla: 0.I64, tex: 0.I64, cal: 0.I64 }
        amount = List.get(amounts, i) ?? 0.I64
        { cap: acc.cap + ig.cap * amount, dur: acc.dur + ig.dur * amount, fla: acc.fla + ig.fla * amount, tex: acc.tex + ig.tex * amount, cal: acc.cal + ig.cal * amount }
    })
}

score : { cap : I64, dur : I64, fla : I64, tex : I64, cal : I64 } -> I64
score = |t| {
    clamp0(t.cap) * clamp0(t.dur) * clamp0(t.fla) * clamp0(t.tex)
}

make_idx : U64 -> List(U64)
make_idx = |n| build_idx(n, [])

build_idx : U64, List(U64) -> List(U64)
build_idx = |i, acc| {
    if i == 0 {
        acc
    } else {
        build_idx(i - 1, List.concat([i - 1], acc))
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    lines = List.keep_if(input.split_on("\n"), |l| !l.is_empty())
    ing = List.map(lines, parse_line)

    all = compositions(List.len(ing), 100.I64)

    best1 = List.fold(all, 0.I64, |acc, amounts| {
        s = score(totals(ing, amounts))
        if s > acc { s } else { acc }
    })
    best2 = List.fold(all, 0.I64, |acc, amounts| {
        t = totals(ing, amounts)
        if t.cal == 500 {
            s = score(t)
            if s > acc { s } else { acc }
        } else { acc }
    })

    _ = Stdout.line!("part1 ${best1.to_str()}")
    _ = Stdout.line!("part2 ${best2.to_str()}")
    Ok({})
}
