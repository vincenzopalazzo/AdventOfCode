app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

parse_i64 : Str -> I64
parse_i64 = |s| {
    I64.from_str(Str.trim(s)) ?? 0
}

known : Dict(Str, I64)
known = Dict.from_list([
    ("children", 3),
    ("cats", 7),
    ("samoyeds", 2),
    ("pomeranians", 3),
    ("akitas", 0),
    ("vizslas", 0),
    ("goldfish", 5),
    ("trees", 3),
    ("cars", 2),
    ("perfumes", 1),
])

sue_number : Str -> I64
sue_number = |l| {
    head = Str.split_on(Str.trim(l), ":")
    head0 = List.get(head, 0) ?? ""
    parse_i64(Str.split_on(head0, " ") |> List.get(1) ?? "0")
}

facts_of : Str -> List((Str, I64))
facts_of = |l| {
    rest = Str.join_with(List.drop_first(Str.split_on(l, ": "), 1), ": ")
    parts = Str.split_on(rest, ", ")
    List.keep_if(List.map(parts, parse_fact), |f| !(f.0 == ""))
}

parse_fact : Str -> (Str, I64)
parse_fact = |s| {
    kv = Str.split_on(Str.trim(s), ": ")
    k = Str.trim(List.get(kv, 0) ?? "")
    v = parse_i64(List.get(kv, 1) ?? "0")
    (k, v)
}

part1_ok : Str, I64 -> Bool
part1_ok = |name, v| {
    k = Dict.get(known, name) ?? -1
    v == k
}

part2_ok : Str, I64 -> Bool
part2_ok = |name, v| {
    if name == "cats" {
        v > 7
    } else if name == "trees" {
        v > 3
    } else if name == "pomeranians" {
        v < 3
    } else if name == "goldfish" {
        v < 5
    } else {
        k = Dict.get(known, name) ?? -1
        v == k
    }
}

find_sue : List(Str), (Str, I64 -> Bool) -> I64
find_sue = |lines, ok| {
    List.fold(lines, -1, |found, l| {
        if found != -1 {
            found
        } else {
            facts = facts_of(l)
            if List.all(facts, |f| ok(f.0, f.1)) {
                sue_number(l)
            } else {
                -1
            }
        }
    })
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    lines = List.keep_if(input.split_on("\n"), |l| !l.is_empty())

    _ = Stdout.line!("part1 ${find_sue(lines, part1_ok).to_str()}")
    _ = Stdout.line!("part2 ${find_sue(lines, part2_ok).to_str()}")
    Ok({})
}
