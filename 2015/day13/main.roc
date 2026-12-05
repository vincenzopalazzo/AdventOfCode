app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

parse_i64 : Str -> I64
parse_i64 = |s| {
    I64.from_str(s) ?? 0
}

# format: "Alice would gain 54 happiness units by sitting next to Bob."
parse_line : Str -> { a : Str, b : Str, v : I64 }
parse_line = |l| {
    rest = Str.split_on(l, " next to ")
    y_tok = List.get(rest, 1) ?? ""
    y = Str.split_on(y_tok, ".")
    b = List.get(y, 0) ?? ""
    pre = List.get(rest, 0) ?? ""
    toks = Str.split_on(pre, " ")
    a = List.get(toks, 0) ?? ""
    sign = List.get(toks, 2) ?? "gain"
    n = parse_i64(List.get(toks, 3) ?? "0")
    v = if sign == "lose" { -n } else { n }
    { a, b, v }
}

key : Str, Str -> Str
key = |a, b| "${a}|${b}"

perms : List(U64) -> List(List(U64))
perms = |xs| {
    if List.len(xs) <= 1 {
        [xs]
    } else {
        List.fold(make_idx(List.len(xs)), [], |acc, i| {
            x = List.get(xs, i) ?? 0
            rest = remove_at(xs, i)
            sub = perms(rest)
            List.concat(acc, List.map(sub, |p| List.concat([x], p)))
        })
    }
}

remove_at : List(U64), U64 -> List(U64)
remove_at = |xs, i| {
    List.concat(List.take_first(xs, i), List.drop_first(xs, i + 1))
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

happy_total : Dict(Str, I64), List(Str), List(U64) -> I64
happy_total = |adj, people, route| {
    len = List.len(route)
    List.fold(make_idx(len), 0.I64, |acc, i| {
        ia = List.get(route, i) ?? 0
        ib = List.get(route, (i + 1) % len) ?? 0
        a = List.get(people, ia) ?? ""
        b = List.get(people, ib) ?? ""
        ha = Dict.get(adj, key(a, b)) ?? 0
        hb = Dict.get(adj, key(b, a)) ?? 0
        acc + ha + hb
    })
}

best_of : Dict(Str, I64), List(Str) -> I64
best_of = |adj, people| {
    idx = make_idx(List.len(people))
    List.fold(perms(idx), -999999999999.I64, |best, route| {
        t = happy_total(adj, people, route)
        if t > best { t } else { best }
    })
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    lines = List.keep_if(input.split_on("\n"), |l| !l.is_empty())

    adj = List.fold(lines, Dict.empty(), |d, l| {
        p = parse_line(l)
        Dict.insert(d, key(p.a, p.b), p.v)
    })

    people = List.fold(lines, [], |acc, l| {
        p = parse_line(l)
        add_p(add_p(acc, p.a), p.b)
    })

    p1 = best_of(adj, people)
    p2 = best_of(adj, List.concat(people, ["Me"]))

    _ = Stdout.line!("part1 ${p1.to_str()}")
    _ = Stdout.line!("part2 ${p2.to_str()}")
    Ok({})
}

add_p : List(Str), Str -> List(Str)
add_p = |acc, p| {
    if list_contains_str(acc, p) {
        acc
    } else {
        List.append(acc, p)
    }
}

list_contains_str : List(Str), Str -> Bool
list_contains_str = |xs, p| {
    List.fold(xs, False, |acc, x| acc or x == p)
}
