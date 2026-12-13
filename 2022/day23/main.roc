app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

key : I64, I64 -> Str
key = |x, y| "${I64.to_str(x)},${I64.to_str(y)}"

range_ : U64, U64, List(U64) -> List(U64)
range_ = |i, n, acc| if i >= n { acc } else { range_(i + 1, n, List.append(acc, i)) }

u64_to_i64 : U64 -> I64
u64_to_i64 = |x| I64.from_str(U64.to_str(x)) ?? 0

i64_to_u64 : I64 -> U64
i64_to_u64 = |x| U64.from_str(I64.to_str(x)) ?? 0

# dirs: 0=N 1=S 2=W 3=E
nbr_dx : List(I64)
nbr_dx = [0, 1, 1, 1, 0, -1, -1, -1]

nbr_dy : List(I64)
nbr_dy = [-1, -1, 0, 1, 1, 1, 0, -1]

dir_dx : List(I64)
dir_dx = [0, 0, -1, 1]

dir_dy : List(I64)
dir_dy = [-1, 1, 0, 0]

# three cells checked for proposing dir k (N: N NE NW, S: S SE SW, W: W NW SW, E: E NE SE)
prop_dx : List(List(I64))
prop_dx = [[0, 1, -1], [0, 1, -1], [-1, -1, -1], [1, 1, 1]]

prop_dy : List(List(I64))
prop_dy = [[-1, -1, -1], [1, 1, 1], [0, -1, 1], [0, -1, 1]]

parse_input : Str -> List((I64, I64))
parse_input = |text| {
    lines = Str.split_on(text, "\n") |> List.keep_if(|l| Str.trim(l) != "")
    List.fold(range_(0, List.len(lines), []), [], |acc, y| {
        row = List.get(lines, y) ?? ""
        bytes = Str.to_utf8(row)
        List.fold(range_(0, List.len(bytes), []), acc, |facc, x| {
            b = List.get(bytes, x) ?? 32
            if b == 35 {
                List.append(facc, (u64_to_i64(x), u64_to_i64(y)))
            } else {
                facc
            }
        })
    })
}

occ_map : List((I64, I64)) -> Dict(Str, U64)
occ_map = |elves| {
    List.fold(elves, Dict.empty(), |d, e| {
        Dict.insert(d, key(e.0, e.1), 0)
    })
}

has_any_neighbor : Dict(Str, U64), I64, I64 -> Bool
has_any_neighbor = |occ, x, y| {
    List.fold(range_(0, 8, []), False, |acc, k| {
        if acc {
            acc
        } else {
            dx = List.get(nbr_dx, k) ?? 0
            dy = List.get(nbr_dy, k) ?? 0
            Dict.contains(occ, key(x + dx, y + dy))
        }
    })
}

proposal : Dict(Str, U64), I64, I64, List(U8) -> (Bool, I64, I64)
proposal = |occ, x, y, order| {
    if !(has_any_neighbor(occ, x, y)) {
        (False, 0, 0)
    } else {
        List.fold(order, (False, 0, 0), |acc, d| {
            if acc.0 {
                acc
            } else {
                dxs = List.get(prop_dx, U8.to_u64(d)) ?? []
                dys = List.get(prop_dy, U8.to_u64(d)) ?? []
                ok = List.fold(range_(0, List.len(dxs), []), True, |a, k| {
                    if !a {
                        a
                    } else {
                        dx = List.get(dxs, k) ?? 0
                        dy = List.get(dys, k) ?? 0
                        !(Dict.contains(occ, key(x + dx, y + dy)))
                    }
                })
                if ok {
                    (True, List.get(dir_dx, U8.to_u64(d)) ?? 0, List.get(dir_dy, U8.to_u64(d)) ?? 0)
                } else {
                    (False, 0, 0)
                }
            }
        })
    }
}

propose_all : Dict(Str, U64), List((I64, I64)), List(U8) -> List((U64, (I64, I64)))
propose_all = |occ, elves, order| {
    List.fold(range_(0, List.len(elves), []), [], |acc, i| {
        e = List.get(elves, i) ?? (0, 0)
        found = proposal(occ, e.0, e.1, order)
        if found.0 {
            List.append(acc, (i, (e.0 + found.1, e.1 + found.2)))
        } else {
            acc
        }
    })
}

resolve_moves : List((I64, I64)), List((U64, (I64, I64))) -> (List((I64, I64)), U64)
resolve_moves = |elves, props| {
    counts = List.fold(props, Dict.empty(), |d, p| {
        k = key(p.1.0, p.1.1)
        Dict.insert(d, k, (Dict.get(d, k) ?? 0) + 1)
    })
    List.fold(props, (elves, 0), |st, p| {
        k = key(p.1.0, p.1.1)
        c = Dict.get(counts, k) ?? 0
        if c == 1 {
            (List.set(st.0, p.0, p.1) ?? st.0, st.1 + 1)
        } else {
            st
        }
    })
}

rotate : List(U8) -> List(U8)
rotate = |order| {
    first = List.get(order, 0) ?? 0
    List.append(List.drop_first(order, 1), first)
}

round_once : List((I64, I64)), List(U8) -> (List((I64, I64)), List(U8), U64)
round_once = |elves, order| {
    occ = occ_map(elves)
    props = propose_all(occ, elves, order)
    (new_elves, moved) = resolve_moves(elves, props)
    (new_elves, rotate(order), moved)
}

run_rounds : List((I64, I64)), List(U8), U64, U64 -> List((I64, I64))
run_rounds = |elves, order, target, done| {
    if done >= target {
        elves
    } else {
        (e, o, _) = round_once(elves, order)
        run_rounds(e, o, target, done + 1)
    }
}

run_until_stuck : List((I64, I64)), List(U8), U64 -> U64
run_until_stuck = |elves, order, seen| {
    (e, o, moved) = round_once(elves, order)
    if moved == 0 {
        seen + 1
    } else {
        run_until_stuck(e, o, seen + 1)
    }
}

bounds : List((I64, I64)) -> (I64, I64, I64, I64)
bounds = |elves| {
    List.fold(elves, (99999, 99999, -99999, -99999), |acc, e| {
        minx = if e.0 < acc.0 { e.0 } else { acc.0 }
        miny = if e.1 < acc.1 { e.1 } else { acc.1 }
        maxx = if e.0 > acc.2 { e.0 } else { acc.2 }
        maxy = if e.1 > acc.3 { e.1 } else { acc.3 }
        (minx, miny, maxx, maxy)
    })
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    text = Str.from_utf8(bytes) ?? ""
    elves = parse_input(text)
    initial_order : List(U8)
    initial_order = [0, 1, 2, 3]

    part1_elves = run_rounds(elves, initial_order, 10, 0)
    (minx, miny, maxx, maxy) = bounds(part1_elves)
    width = maxx - minx + 1
    height = maxy - miny + 1
    total = width * height
    part1 = total - u64_to_i64(List.len(part1_elves))

    part2 = run_until_stuck(elves, initial_order, 0)

    _ = Stdout.line!("part1 ${I64.to_str(part1)}")
    _ = Stdout.line!("part2 ${I64.to_str(u64_to_i64(part2))}")
    Ok({})
}
