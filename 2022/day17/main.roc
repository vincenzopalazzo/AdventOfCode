app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

shapes : List(List({ dx: U64, dy: U64 }))
shapes = [
    [{ dx: 0, dy: 0 }, { dx: 1, dy: 0 }, { dx: 2, dy: 0 }, { dx: 3, dy: 0 }],
    [{ dx: 1, dy: 0 }, { dx: 0, dy: 1 }, { dx: 1, dy: 1 }, { dx: 2, dy: 1 }, { dx: 1, dy: 2 }],
    [{ dx: 0, dy: 0 }, { dx: 1, dy: 0 }, { dx: 2, dy: 0 }, { dx: 2, dy: 1 }, { dx: 2, dy: 2 }],
    [{ dx: 0, dy: 0 }, { dx: 0, dy: 1 }, { dx: 0, dy: 2 }, { dx: 0, dy: 3 }],
    [{ dx: 0, dy: 0 }, { dx: 1, dy: 0 }, { dx: 0, dy: 1 }, { dx: 1, dy: 1 }],
]

pow2 : U64 -> U64
pow2 = |i| if i == 0 { 1 } else { 2 * pow2(i - 1) }

cell_blocked : List(U64), U64, U64 -> Bool
cell_blocked = |tower, x, y| {
    if y >= List.len(tower) {
        False
    } else {
        row = List.get(tower, y) ?? 0
        U64.bitwise_and(row, pow2(x)) != 0
    }
}

trim_zeros : List(U64) -> List(U64)
trim_zeros = |tower| {
    n = List.len(tower)
    if n == 0 {
        tower
    } else if (List.get(tower, n - 1) ?? 0) == 0 {
        trim_zeros(List.drop_last(tower, 1))
    } else {
        tower
    }
}

cell_set : List(U64), U64, U64 -> List(U64)
cell_set = |tower, y, x| {
    row = List.get(tower, y) ?? 0
    List.set(tower, y, U64.bitwise_or(row, pow2(x))) ?? tower
}

pad_tower : List(U64), U64 -> List(U64)
pad_tower = |tower, needed| {
    if List.len(tower) >= needed {
        tower
    } else {
        pad_tower(List.append(tower, 0), needed)
    }
}

try_jet : List(U64), List({dx: U64, dy: U64}), U64, U64, Bool -> U64
try_jet = |tower, cells, x, y, is_left| {
    cand = if is_left {
        if x == 0 {
            7
        } else {
            x - 1
        }
    } else {
        x + 1
    }
    if cand == 7 {
        x
    } else {
        ok = List.fold(cells, True, |acc, cell| {
            if !acc {
                False
            } else {
                cx = cand + cell.dx
                if cx >= 7 {
                    False
                } else if cell_blocked(tower, cx, y + cell.dy) {
                    False
                } else {
                    True
                }
            }
        })
        if ok { cand } else { x }
    }
}

freeze : List(U64), List({dx: U64, dy: U64}), U64, U64 -> List(U64)
freeze = |tower, cells, x, y| {
    max_dy = List.fold(cells, 0, |m, cell| if cell.dy > m { cell.dy } else { m })
    padded = pad_tower(tower, y + max_dy + 1)
    need = List.fold(cells, padded, |acc, cell| cell_set(acc, y + cell.dy, x + cell.dx))
    trim_zeros(need)
}

usize_range_from : U64, U64 -> List(U64)
usize_range_from = |i, n| usize_range_go(i, n, [])

usize_range_go : U64, U64, List(U64) -> List(U64)
usize_range_go = |i, n, acc| if i >= n { acc } else { usize_range_go(i + 1, n, List.append(acc, i)) }

skyline_str : List(U64) -> Str
skyline_str = |tower| {
    n = List.len(tower)
    start = if n > 64 { n - 64 } else { 0 }
    rows = List.map(usize_range_from(start, n), |i| List.get(tower, i) ?? 0)
    List.fold(rows, "", |acc, row| Str.concat(Str.concat(acc, U64.to_str(row)), ","))
}

loop_rock : List({ dx: U64, dy: U64 }), List(U64), U64, U64, List(U64), U64 -> { tower: List(U64), jet_idx: U64 }
loop_rock = |cells, tower, x, y, pattern, jet_idx| {
    plen = List.len(pattern)
    jet = List.get(pattern, jet_idx % plen) ?? 60
    jet_idx2 = jet_idx + 1
    x2 = try_jet(tower, cells, x, y, jet == 60)
    if y == 0 {
        { tower: freeze(tower, cells, x2, y), jet_idx: jet_idx2 }
    } else {
        blocked = List.fold(cells, False, |b, cell| {
            if b {
                True
            } else {
                cell_blocked(tower, x2 + cell.dx, y - 1 + cell.dy)
            }
        })
        if blocked {
            { tower: freeze(tower, cells, x2, y), jet_idx: jet_idx2 }
        } else {
            loop_rock(cells, tower, x2, y - 1, pattern, jet_idx2)
        }
    }
}

run_rock : List(U64), List(U64), List({dx: U64, dy: U64}), U64 -> { tower: List(U64), jet_idx: U64 }
run_rock = |tower, pattern, cells, jet_idx| {
    y0 = List.len(tower) + 3
    loop_rock(cells, tower, 2, y0, pattern, jet_idx)
}

run_to : List(U64), List(U64), U64, U64, U64, Dict(Str, {count: U64, height: U64}), Bool -> U64
run_to = |pattern, tower, jet_idx, rocks, target, seen, applied| {
    if rocks == target {
        List.len(tower)
    } else {
        idx = rocks % 5
        shape_idx = usize_from_small(idx)
        cells = List.get(shapes, shape_idx) ?? []
        state = run_rock(tower, pattern, cells, jet_idx)
        rocks2 = rocks + 1
        t2 = state.tower
        j2 = state.jet_idx
        h2 = List.len(t2)
        if applied {
            run_to(pattern, t2, j2, rocks2, target, seen, True)
        } else {
            sig = "${U64.to_str(j2 % List.len(pattern))}_${U64.to_str(rocks2 % 5)}_${skyline_str(t2)}"
            match Dict.get(seen, sig) {
                Ok(prev) => {
                    cyc_len = rocks2 - prev.count
                    if cyc_len > 0 {
                        cyc_gain = if h2 >= prev.height { h2 - prev.height } else { 0 }
                        remaining = target - rocks2
                        cycles = remaining / cyc_len
                        extra = cycles * cyc_gain
                        run_to_with_extra(pattern, t2, j2, rocks2 + cycles * cyc_len, target, h2, extra, True)
                    } else {
                        run_to(pattern, t2, j2, rocks2, target, seen, True)
                    }
                }
                Err(_) => {
                    seen2 = Dict.insert(seen, sig, { count: rocks2, height: h2 })
                    run_to(pattern, t2, j2, rocks2, target, seen2, False)
                }
            }
        }
    }
}

run_to_with_extra : List(U64), List(U64), U64, U64, U64, U64, U64, Bool -> U64
run_to_with_extra = |pattern, tower, jet_idx, rocks, target, _base_height, extra, _applied| {
    if rocks >= target {
        List.len(tower) + extra
    } else {
        remaining = target - rocks
        apply_remaining(pattern, tower, jet_idx, rocks, remaining, extra)
    }
}

apply_remaining : List(U64), List(U64), U64, U64, U64, U64 -> U64
apply_remaining = |pattern, tower, jet_idx, rocks, remaining, extra| {
    if remaining == 0 {
        List.len(tower) + extra
    } else {
        idx = remaining % 5
        _ = idx
        cells = List.get(shapes, rocks % 5) ?? []
        state = run_rock(tower, pattern, cells, jet_idx)
        apply_remaining(pattern, state.tower, state.jet_idx, rocks + 1, remaining - 1, extra)
    }
}

usize_from_small : U64 -> U64
usize_from_small = |u| u

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    text = Str.from_utf8(bytes) ?? ""
    lines = Str.split_on(text, "\n") |> List.keep_if(|l| l != "")
    line = List.get(lines, 0) ?? ""
    pattern_bytes = Str.to_utf8(line)
    pattern = List.keep_if(pattern_bytes, |b| b == 60 or b == 62) |> List.map(U8.to_u64)

    h1 = run_to(pattern, [], 0, 0, 2022, Dict.empty(), False)
    h2 = run_to(pattern, [], 0, 0, 1000000000000, Dict.empty(), False)

    _ = Stdout.line!("part1 ${I64.to_str(I64.from_str(U64.to_str(h1)) ?? 0)}")
    _ = Stdout.line!("part2 ${I64.to_str(I64.from_str(U64.to_str(h2)) ?? 0)}")
    Ok({})
}
