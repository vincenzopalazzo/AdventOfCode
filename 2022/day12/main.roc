app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

u64_to_i64 : U64 -> I64
u64_to_i64 = |x| I64.from_str(U64.to_str(x)) ?? 0

byte_to_elev : U8 -> I64
byte_to_elev = |c| {
    if c == 83 {
        0
    } else if c == 69 {
        25
    } else {
        u64_to_i64(U8.to_u64(c - 97))
    }
}

find_cell : List(List(U8)), U64, U64, U64, U8 -> U64
find_cell = |rows_bytes, r, c, cols, target| {
    if r >= List.len(rows_bytes) {
        999999999
    } else if c >= cols {
        find_cell(rows_bytes, r + 1, 0.U64, cols, target)
    } else {
        row = List.get(rows_bytes, r) ?? []
        b = List.get(row, c) ?? 0
        if b == target {
            r * cols + c
        } else {
            find_cell(rows_bytes, r, c + 1, cols, target)
        }
    }
}

neighbors_of : U64, U64, U64, U64 -> List(U64)
neighbors_of = |r, c, cols, rows| {
    up = if r > 0 { [(r - 1) * cols + c] } else { [] }
    down = if r + 1 < rows { [(r + 1) * cols + c] } else { [] }
    left = if c > 0 { [r * cols + c - 1] } else { [] }
    right = if c + 1 < cols { [r * cols + c + 1] } else { [] }
    List.concat(List.concat(up, down), List.concat(left, right))
}

bfs : List(I64), U64, U64, U64, List({idx: U64, dist: I64}), U64, Dict(Str, Bool) -> I64
bfs = |grid, cols, rows, goal, queue, head, visited| {
    if head >= List.len(queue) {
        -1
    } else {
        item = List.get(queue, head) ?? { idx: 0.U64, dist: -1 }
        idx = item.idx
        d = item.dist
        if idx == goal {
            d
        } else {
            cur = List.get(grid, idx) ?? 0
            r = idx / cols
            c = idx % cols
            idxs = neighbors_of(r, c, cols, rows)
            add = List.fold(idxs, { q: queue, v: visited }, |state, ni| {
                nb = List.get(grid, ni) ?? 0
                key = U64.to_str(ni)
                seen = Dict.get(state.v, key) ?? False
                if nb - cur <= 1 and seen == False {
                    { q: List.append(state.q, { idx: ni, dist: d + 1 }), v: Dict.insert(state.v, key, True) }
                } else {
                    state
                }
            })
            bfs(grid, cols, rows, goal, add.q, head + 1, add.v)
        }
    }
}


range_i : U64, U64, List(U64) -> List(U64)
range_i = |i, n, acc| {
    if i == n {
        acc
    } else {
        range_i(i + 1, n, List.append(acc, i))
    }
}

bfs_rev : List(I64), U64, U64, List({idx: U64, dist: I64}), U64, Dict(Str, I64) -> Dict(Str, I64)
bfs_rev = |grid, cols, rows, queue, head, dist| {
    if head >= List.len(queue) {
        dist
    } else {
        item = List.get(queue, head) ?? { idx: 0.U64, dist: -1 }
        idx = item.idx
        d = item.dist
        cur = List.get(grid, idx) ?? 0
        r = idx / cols
        c = idx % cols
        idxs = neighbors_of(r, c, cols, rows)
        add = List.fold(idxs, { q: queue, d: dist }, |state, ni| {
            nb = List.get(grid, ni) ?? 0
            key = U64.to_str(ni)
            if nb >= cur - 1 {
                seen = Dict.get(state.d, key) ?? -1
                if seen == -1 {
                    { q: List.append(state.q, { idx: ni, dist: d + 1 }), d: Dict.insert(state.d, key, d + 1) }
                } else {
                    state
                }
            } else {
                state
            }
        })
        bfs_rev(grid, cols, rows, add.q, head + 1, add.d)
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    text = Str.from_utf8(bytes) ?? ""
    lines = Str.split_on(text, "\n") |> List.keep_if(|l| l != "")
    rows_bytes = List.map(lines, Str.to_utf8)
    cols = List.len(List.get(rows_bytes, 0) ?? [])
    rows = List.len(rows_bytes)
    grid = List.fold(rows_bytes, [], |acc, row| List.concat(acc, List.map(row, byte_to_elev)))
    start = find_cell(rows_bytes, 0.U64, 0.U64, cols, 83)
    goal = find_cell(rows_bytes, 0.U64, 0.U64, cols, 69)
    answer = bfs(grid, cols, rows, goal, [{ idx: start, dist: 0 }], 0.U64, Dict.empty())
    _ = Stdout.line!("part1 ${I64.to_str(answer)}")
    rev = bfs_rev(grid, cols, rows, [{ idx: goal, dist: 0 }], 0.U64, Dict.insert(Dict.empty(), U64.to_str(goal), 0))
    all_idx = range_i(0.U64, List.len(grid), [])
    best = List.fold(all_idx, -1, |acc, i| {
        if List.get(grid, i) ?? -1 == 0 {
            di = Dict.get(rev, U64.to_str(i)) ?? -1
            if di == -1 {
                acc
            } else if acc == -1 or di < acc {
                di
            } else {
                acc
            }
        } else {
            acc
        }
    })
    _ = Stdout.line!("part2 ${I64.to_str(best)}")
    Ok({})
}

