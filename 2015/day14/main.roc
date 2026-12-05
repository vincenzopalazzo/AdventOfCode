app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

parse_u64 : Str -> U64
parse_u64 = |s| {
    List.fold(s.to_utf8(), 0.U64, |acc, x| if x >= 48 and x <= 57 { acc * 10 + U8.to_u64(x - 48) } else { acc })
}

parse_line : Str -> { name : Str, speed : U64, fly : U64, rest : U64 }
parse_line = |l| {
    toks = Str.split_on(l, " ")
    name = List.get(toks, 0) ?? ""
    speed = parse_u64(List.get(toks, 3) ?? "0")
    fly = parse_u64(List.get(toks, 6) ?? "0")
    rest = parse_u64(List.get(toks, 13) ?? "0")
    { name, speed, fly, rest }
}

# distance gained during second t (1-based)
gain_at : { name : Str, speed : U64, fly : U64, rest : U64 }, U64 -> U64
gain_at = |r, t| {
    cyc = r.fly + r.rest
    pos = (t - 1) % cyc
    if pos < r.fly { r.speed } else { 0 }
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
    reindeer = List.map(lines, parse_line)
    n = List.len(reindeer)

    total_secs = 2503.U64
    idx = make_idx(n)

    # states: List({ d : U64, pts : U64 })
    init_ds = List.map(reindeer, |_| { d: 0.U64, pts: 0.U64 })
    final_ds = List.fold(make_idx(total_secs), init_ds, |ds, ti| {
        t = ti + 1
        # advance all reindeer
        ds1 = List.map(idx, |i| {
            r = List.get(reindeer, i) ?? { name: "", speed: 0.U64, fly: 0.U64, rest: 0.U64 }
            s = List.get(ds, i) ?? { d: 0.U64, pts: 0.U64 }
            { d: s.d + gain_at(r, t), pts: s.pts }
        })
        maxd = List.fold(ds1, 0.U64, |acc, s| if s.d > acc { s.d } else { acc })
        List.map(ds1, |s| if s.d == maxd { { d: s.d, pts: s.pts + 1 } } else { s })
    })

    max_dist = List.fold(final_ds, 0.U64, |acc, s| if s.d > acc { s.d } else { acc })
    max_pts = List.fold(final_ds, 0.U64, |acc, s| if s.pts > acc { s.pts } else { acc })

    _ = Stdout.line!("part1 ${max_dist.to_str()}")
    _ = Stdout.line!("part2 ${max_pts.to_str()}")
    Ok({})
}
