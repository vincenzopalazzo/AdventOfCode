app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

parse_i64 : Str -> I64
parse_i64 = |s| {
    bytes = Str.to_utf8(s)
    List.fold(bytes, (0, 1), |(acc, sign), x| {
        if x == 45 {
            (acc, 0 - 1)
        } else if x >= 48 and x <= 57 {
            (acc * 10 + (I64.from_str(U64.to_str(U8.to_u64(x - 48))) ?? 0), sign)
        } else {
            (acc, sign)
        }
    }) |> (|(acc, sign)| acc * sign)
}

parse_numbers : Str -> List(I64)
parse_numbers = |line| {
    bytes = Str.to_utf8(line)
    List.fold(bytes, { nums: [], cur: [], cur_sign: 1, in_num: False }, |st, x| {
        if x >= 48 and x <= 57 {
            { nums: st.nums, cur: List.append(st.cur, x), cur_sign: st.cur_sign, in_num: True }
        } else if x == 45 { # '-'
            { nums: st.nums, cur: st.cur, cur_sign: 0 - 1, in_num: True }
        } else {
            if st.in_num {
                done = bytes_to_i64(st.cur, st.cur_sign)
                { nums: List.append(st.nums, done), cur: [], cur_sign: 1, in_num: False }
            } else {
                { nums: st.nums, cur: [], cur_sign: 1, in_num: False }
            }
        }
    }) |> (|st| {
        if st.in_num {
            List.append(st.nums, bytes_to_i64(st.cur, st.cur_sign))
        } else {
            st.nums
        }
    })
}

bytes_to_i64 : List(U8), I64 -> I64
bytes_to_i64 = |digits, sign| {
    List.fold(digits, 0, |acc, x| acc * 10 + (I64.from_str(U64.to_str(U8.to_u64(x - 48))) ?? 0)) * sign
}

bytes_to_letters : List(U8) -> Str
bytes_to_letters = |bytes| {
    List.fold(List.keep_if(bytes, |b| b >= 65 and b <= 90), "", |acc, b| Str.concat(acc, Str.from_utf8([b]) ?? ""))
}

parse_name : Str -> Str
parse_name = |line| {
    after = Str.split_on(line, "Valve ") |> List.get(1) ?? ""
    Str.split_on(after, " ") |> List.get(0) ?? ""
}

parse_tunnels : Str -> List(Str)
parse_tunnels = |line| {
    after = if Str.contains(line, "valves ") {
        parts = Str.split_on(line, "valves ")
        List.get(parts, List.len(parts) - 1) ?? ""
    } else {
        parts = Str.split_on(line, "valve ")
        List.get(parts, List.len(parts) - 1) ?? ""
    }
    Str.split_on(after, ", ")
    |> List.map(|t| bytes_to_letters(Str.to_utf8(t)))
    |> List.keep_if(|t| t != "")
}

usize_range : U64 -> List(U64)
usize_range = |n| usize_range_go(0, n, [])

usize_range_go : U64, U64, List(U64) -> List(U64)
usize_range_go = |i, n, acc| if i >= n { acc } else { usize_range_go(i + 1, n, List.append(acc, i)) }

pow2 : U64 -> U64
pow2 = |i| if i == 0 { 1 } else { 2 * pow2(i - 1) }

dp : List(List(I64)), List({idx: U64, flow: I64, bit: U64}), Dict(Str, I64), I64, U64, U64 -> (Dict(Str, I64), I64)
dp = |full_dist, pos_nodes, dict, t_left, pos, mask| {
    pcount = List.len(pos_nodes)
    key = "dp_${I64.to_str(t_left)}_${U64.to_str(pos)}_${U64.to_str(mask)}"
    match dict.get(key) {
        Ok(v) => (dict, v)
        Err(_) => {
            result = List.fold(usize_range(pcount), { dict: dict, best: 0 }, |acc, i| {
                node = List.get(pos_nodes, i) ?? { idx: 0, flow: 0, bit: 0 }
                if U64.bitwise_and(mask, node.bit) == 0 {
                    drow = List.get(full_dist, node.idx) ?? []
                    d = List.get(drow, pos) ?? 1000000
                    rem = t_left - d - 1
                    if rem > 0 {
                        (d1, gain) = dp(full_dist, pos_nodes, acc.dict, rem, node.idx, U64.bitwise_or(mask, node.bit))
                        cand = gain + rem * node.flow
                        best = if cand > acc.best { cand } else { acc.best }
                        { dict: d1, best: best }
                    } else {
                        acc
                    }
                } else {
                    acc
                }
            })
            (Dict.insert(result.dict, key, result.best), result.best)
        }
    }
}

bfs_row : List(List(U64)), U64 -> List(I64)
bfs_row = |adj, src| {
    n64 = List.len(adj)
    d0 = List.repeat(1000000, n64)
    d1 = List.set(d0, src, 0) ?? d0
    bfs_fill(adj, d1, [src])
}

bfs_fill : List(List(U64)), List(I64), List(U64) -> List(I64)
bfs_fill = |adj, dist_row, frontier| {
    if List.is_empty(frontier) {
        dist_row
    } else {
        acc = List.fold(frontier, { dist_row: dist_row, next: [] }, |st, cur| {
            dv = List.get(st.dist_row, cur) ?? 1000000
            neighbors = List.get(adj, cur) ?? []
            List.fold(neighbors, st, |st2, ni| {
                if (List.get(st2.dist_row, ni) ?? 1000000) == 1000000 {
                    d2 = List.set(st2.dist_row, ni, dv + 1) ?? st2.dist_row
                    { dist_row: d2, next: List.append(st2.next, ni) }
                } else {
                    st2
                }
            })
        })
        bfs_fill(adj, acc.dist_row, acc.next)
    }
}

build_dist : List(List(U64)) -> List(List(I64))
build_dist = |adj| {
    n = List.len(adj)
    List.map(usize_range(n), |src| bfs_row(adj, src))
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    text = Str.from_utf8(bytes) ?? ""
    lines = Str.split_on(text, "\n") |> List.keep_if(|l| l != "")

    valves = List.map(lines, |line| {
        {
            name: parse_name(line),
            flow: List.get(parse_numbers(line), 0) ?? 0,
            tunnels: parse_tunnels(line),
        }
    })

    name_idx = List.fold(usize_range(List.len(valves)), Dict.empty(), |d, i| {
        v = List.get(valves, i) ?? { name: "", flow: 0, tunnels: [] }
        Dict.insert(d, v.name, i)
    })
    items = List.map(usize_range(List.len(valves)), |i| {
        v = List.get(valves, i) ?? { name: "", flow: 0, tunnels: [] }
        { idx: i, name: v.name, flow: v.flow, tunnels: v.tunnels }
    })

    adj = List.map(items, |v| List.map(v.tunnels, |t| Dict.get(name_idx, t) ?? 0))
    full_dist = build_dist(adj)

    pos_nodes = List.fold(items, { out: [], k: 0 }, |st, v| {
        if v.flow > 0 {
            bit = pow2(st.k)
            { out: List.append(st.out, { idx: v.idx, flow: v.flow, bit: bit }), k: st.k + 1 }
        } else {
            st
        }
    }).out
    pcount = List.len(pos_nodes)
    full = List.fold(pos_nodes, 0, |acc, pn| U64.bitwise_or(acc, pn.bit))

    aa_idx = Dict.get(name_idx, "AA") ?? 0

    (_, best1) = dp(full_dist, pos_nodes, Dict.empty(), 30, aa_idx, 0)

    mask_count = pow2(pcount)
    part2 = List.fold(usize_range(mask_count), { dict: Dict.empty(), best: 0 }, |st, a| {
        other = U64.bitwise_xor(full, a)
        (d1, p1) = dp(full_dist, pos_nodes, st.dict, 26, aa_idx, other)
        (d2, p2) = dp(full_dist, pos_nodes, d1, 26, aa_idx, a)
        cand = p1 + p2
        best = if cand > st.best { cand } else { st.best }
        { dict: d2, best: best }
    })

    _ = Stdout.line!("part1 ${I64.to_str(best1)}")
    _ = Stdout.line!("part2 ${I64.to_str(part2.best)}")
    Ok({})
}
