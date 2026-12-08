app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

Packet := [Int(I64), Arr(List(Packet))]

sign : I64 -> I64
sign = |x| {
    if x < 0 {
        -1
    } else if x > 0 {
        1
    } else {
        0
    }
}

parse_digits : List(U8), U64, I64 -> (I64, U64)
parse_digits = |bytes, i, acc| {
    b = List.get(bytes, i) ?? 0
    if b >= 48 and b <= 57 {
        d = I64.from_str(U64.to_str(U8.to_u64(b - 48))) ?? 0
        parse_digits(bytes, i + 1, acc * 10 + d)
    } else {
        (acc, i)
    }
}

parse_value : List(U8), U64 -> (Packet, U64)
parse_value = |bytes, i| {
    b = List.get(bytes, i) ?? 0
    if b == 91 { # '['
        parse_list(bytes, i + 1, [])
    } else {
        (n, ni) = parse_digits(bytes, i, 0)
        (Packet.Int(n), ni)
    }
}

parse_list : List(U8), U64, List(Packet) -> (Packet, U64)
parse_list = |bytes, i, acc| {
    b = List.get(bytes, i) ?? 0
    if b == 93 { # ']'
        (Packet.Arr(acc), i + 1)
    } else if b == 44 { # ','
        parse_list(bytes, i + 1, acc)
    } else {
        (val, ni) = parse_value(bytes, i)
        parse_list(bytes, ni, List.append(acc, val))
    }
}

parse_packet : Str -> Packet
parse_packet = |line| {
    bytes = Str.to_utf8(line)
    (val, _) = parse_value(bytes, 0)
    val
}

compare : Packet, Packet -> I64
compare = |a, b| {
    match a {
        Int(x) => match b {
            Int(y) => sign(x - y)
            Arr(_) => compare(Packet.Arr([Packet.Int(x)]), b)
        }
        Arr(xs) => match b {
            Int(y) => compare(a, Packet.Arr([Packet.Int(y)]))
            Arr(ys) => compare_lists(xs, ys, 0)
        }
    }
}

compare_lists : List(Packet), List(Packet), U64 -> I64
compare_lists = |xs, ys, i| {
    lx = List.len(xs)
    ly = List.len(ys)
    if i >= lx and i >= ly {
        0
    } else if i >= lx {
        -1
    } else if i >= ly {
        1
    } else {
        x = List.get(xs, i) ?? Packet.Int(0)
        y = List.get(ys, i) ?? Packet.Int(0)
        r = compare(x, y)
        if r != 0 {
            r
        } else {
            compare_lists(xs, ys, i + 1)
        }
    }
}

range_ : U64, U64, List(U64) -> List(U64)
range_ = |i, n, acc| {
    if i == n {
        acc
    } else {
        range_(i + 1, n, List.append(acc, i))
    }
}

insert_sorted : List(Packet), Packet -> List(Packet)
insert_sorted = |acc, x| {
    out = List.fold(acc, { before: [], after: [], done: False }, |st, e| {
        if st.done {
            { before: st.before, after: List.append(st.after, e), done: True }
        } else if compare(x, e) == -1 {
            { before: st.before, after: List.append(st.after, e), done: True }
        } else {
            { before: List.append(st.before, e), after: st.after, done: False }
        }
    })
    List.concat(List.concat(out.before, [x]), out.after)
}

insertion_sort : List(Packet) -> List(Packet)
insertion_sort = |list| {
    List.fold(list, [], |acc, x| insert_sorted(acc, x))
}

find_index : List(Packet), Packet, U64 -> U64
find_index = |list, needle, i| {
    if i >= List.len(list) {
        0
    } else {
        x = List.get(list, i) ?? Packet.Int(0)
        if compare(x, needle) == 0 {
            i
        } else {
            find_index(list, needle, i + 1)
        }
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    text = Str.from_utf8(bytes) ?? ""
    lines = Str.split_on(text, "\n") |> List.keep_if(|l| l != "")
    pair_count = List.len(lines) / 2
    indicies = range_(0.U64, pair_count, [])
    part1 = List.fold(indicies, 0.U64, |acc, pi| {
        a = List.get(lines, pi * 2) ?? ""
        b = List.get(lines, pi * 2 + 1) ?? ""
        r = compare(parse_packet(a), parse_packet(b))
        if r == -1 {
            acc + pi + 1
        } else {
            acc
        }
    })
    _ = Stdout.line!("part1 ${U64.to_str(part1)}")

    all_lines = List.concat(lines, ["[[2]]", "[[6]]"])
    all_packets = List.map(all_lines, parse_packet)
    sorted = insertion_sort(all_packets)
    pos2 = find_index(sorted, Packet.Arr([Packet.Arr([Packet.Int(2)])]), 0.U64)
    pos6 = find_index(sorted, Packet.Arr([Packet.Arr([Packet.Int(6)])]), 0.U64)
    _ = Stdout.line!("part2 ${U64.to_str((pos2 + 1) * (pos6 + 1))}")
    Ok({})
}
