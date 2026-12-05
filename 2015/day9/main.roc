app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

str_lt : Str, Str -> Bool
str_lt = |a, b| {
    ba = a.to_utf8()
    bb = b.to_utf8()
    bytes_lt(ba, bb, 0)
}

bytes_lt : List(U8), List(U8), U64 -> Bool
bytes_lt = |a, b, i| {
    if i >= List.len(a) {
        if i >= List.len(b) { False } else { True }
    } else if i >= List.len(b) {
        False
    } else {
        x = List.get(a, i) ?? 0
        y = List.get(b, i) ?? 0
        if x == y {
            bytes_lt(a, b, i + 1)
        } else {
            x < y
        }
    }
}

canonical : Str, Str -> Str
canonical = |a, b| {
    if str_lt(a, b) { "${a} to ${b}" } else { "${b} to ${a}" }
}

key_of : Str -> Str
key_of = |raw| {
    # "London to Dublin" -> canonical order
    left = Str.split_on(raw, " to ")
    a = List.get(left, 0) ?? ""
    b = List.get(left, 1) ?? ""
    canonical(a, b)
}

parse_num : Str -> U64
parse_num = |s| {
    List.fold(s.to_utf8(), 0.U64, |acc, x| if x >= 48 and x <= 57 { acc * 10 + U8.to_u64(x - 48) } else { acc })
}

# returns List(List(U64)) index permutations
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

dist_of : Dict(Str, U64), List(Str), List(U64) -> U64
dist_of = |adj, places, route| {
    sum_indices(adj, places, route, 0, 0.U64)
}

sum_indices : Dict(Str, U64), List(Str), List(U64), U64, U64 -> U64
sum_indices = |adj, places, route, i, acc| {
    if i + 1 >= List.len(route) {
        acc
    } else {
        a = List.get(places, List.get(route, i) ?? 0) ?? ""
        b = List.get(places, List.get(route, i + 1) ?? 0) ?? ""
        k = canonical(a, b)
        d = Dict.get(adj, k) ?? 0
        sum_indices(adj, places, route, i + 1, acc + d)
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    lines = List.keep_if(input.split_on("\n"), |l| !l.is_empty())

    adj = List.fold(lines, Dict.empty(), |d, l| {
        eq = Str.split_on(l, " = ")
        left = List.get(eq, 0) ?? ""
        right = List.get(eq, 1) ?? "0"
        Dict.insert(d, key_of(left), parse_num(right))
    })

    # unique places, preserving first-seen order (index order does not matter for permutations)
    seen = Dict.empty()
    places = List.fold(lines, [], |acc, l| {
        left = List.get(Str.split_on(l, " = "), 0) ?? ""
        ab = Str.split_on(left, " to ")
        a = List.get(ab, 0) ?? ""
        b = List.get(ab, 1) ?? ""
        add_place(add_place(acc, seen, a), seen, b)
    })

    idx = make_idx(List.len(places))
    dists = List.map(perms(idx), |r| dist_of(adj, places, r))
    p1 = List.fold(dists, List.get(dists, 0) ?? 0, |acc, d| if d < acc { d } else { acc })
    p2 = List.fold(dists, 0.U64, |acc, d| if d > acc { d } else { acc })

    _ = Stdout.line!("part1 ${p1.to_str()}")
    _ = Stdout.line!("part2 ${p2.to_str()}")
    Ok({})
}

add_place : List(Str), Dict(Str, {}), Str -> List(Str)
add_place = |acc, _seen, p| {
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

