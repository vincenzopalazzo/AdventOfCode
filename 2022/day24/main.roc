app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

Bliz : { a: I64, d: U8 }

range_ : U64, U64, List(U64) -> List(U64)
range_ = |i, n, acc| if i >= n { acc } else { range_(i + 1, n, List.append(acc, i)) }

u64_to_i64 : U64 -> I64
u64_to_i64 = |x| I64.from_str(U64.to_str(x)) ?? 0

i64_to_u64 : I64 -> U64
i64_to_u64 = |x| U64.from_str(I64.to_str(x)) ?? 0

i64_to_u8 : I64 -> U8
i64_to_u8 = |x| U8.from_str(I64.to_str(x)) ?? 0

gcd_u : U64, U64 -> U64
gcd_u = |a, b| if b == 0 { a } else { gcd_u(b, a % b) }

mod_pos : I64, I64 -> I64
mod_pos = |a, m| {
    r = a % m
    if r < 0 { r + m } else { r }
}

parse : Str -> (List(List(U8)), I64, I64, I64, I64, List(List(Bliz)), List(List(Bliz)))
parse = |text| {
    all_lines = Str.split_on(text, "\n")
    lines = List.keep_if(all_lines, |l| Str.trim(l) != "")
    nrows = List.len(lines)
    grid = List.fold(range_(0, nrows, []), [], |rows, y| {
        row = List.get(lines, y) ?? ""
        List.append(rows, Str.to_utf8(row))
    })
    ncols = List.len(Str.to_utf8(List.get(lines, 0) ?? ""))
    first_row = List.get(grid, 0) ?? []
    last_row = List.get(grid, nrows - 1) ?? []
    entrance = List.fold(range_(0, ncols, []), -1, |acc, x| {
        if acc >= 0 { acc } else if (List.get(first_row, x) ?? 35) != 35 { u64_to_i64(x) } else { -1 }
    })
    exitcol = List.fold(range_(0, ncols, []), -1, |acc, x| {
        if acc >= 0 { acc } else if (List.get(last_row, x) ?? 35) != 35 { u64_to_i64(x) } else { -1 }
    })
    hbliz = List.fold(range_(0, nrows, []), [], |facc, y| {
        row = List.get(grid, y) ?? []
        bliz = List.fold(range_(0, ncols, []), [], |bacc, x| {
            b = List.get(row, x) ?? 46
            if b == 62 or b == 60 {
                List.append(bacc, { a: u64_to_i64(x), d: b })
            } else { bacc }
        })
        List.append(facc, bliz)
    })
    vbliz = List.fold(range_(0, ncols, []), [], |facc, x| {
        bliz = List.fold(range_(0, nrows, []), [], |bacc, y| {
            b = List.get(List.get(grid, y) ?? [], x) ?? 46
            if b == 94 or b == 118 {
                List.append(bacc, { a: u64_to_i64(y), d: b })
            } else { bacc }
        })
        List.append(facc, bliz)
    })
    (grid, u64_to_i64(nrows), u64_to_i64(ncols), entrance, exitcol, hbliz, vbliz)
}

cell_wall : List(List(U8)), I64, I64 -> Bool
cell_wall = |grid, x, y| {
    nrows = u64_to_i64(List.len(grid))
    ncols = u64_to_i64(List.len(List.get(grid, 0) ?? []))
    if x < 0 or y < 0 or x >= ncols or y >= nrows {
        True
    } else {
        (List.get(List.get(grid, i64_to_u64(y)) ?? [], i64_to_u64(x)) ?? 35) == 35
    }
}

cell_blocked : List(List(U8)), List(List(Bliz)), List(List(Bliz)), I64, I64, I64 -> Bool
cell_blocked = |grid, hbliz, vbliz, x, y, nt| {
    if cell_wall(grid, x, y) {
        True
    } else {
        w = u64_to_i64(List.len(List.get(grid, 0) ?? [])) - 2
        h = u64_to_i64(List.len(grid)) - 2
        row_b = List.get(hbliz, i64_to_u64(y)) ?? []
        blocked_h = List.fold(row_b, False, |acc, b| {
            if acc {
                acc
            } else {
                c0 = b.a
                dir = b.d
                if dir == 62 {
                    1 + mod_pos(c0 - 1 + nt, w) == x
                } else {
                    1 + mod_pos(c0 - 1 - nt, w) == x
                }
            }
        })
        if blocked_h {
            True
        } else {
            col_b = List.get(vbliz, i64_to_u64(x)) ?? []
            List.fold(col_b, False, |acc, b| {
                if acc {
                    acc
                } else {
                    r0 = b.a
                    dir = b.d
                    if dir == 118 {
                        1 + mod_pos(r0 - 1 + nt, h) == y
                    } else {
                        1 + mod_pos(r0 - 1 - nt, h) == y
                    }
                }
            })
        }
    }
}

node_key : I64, I64, U8, I64 -> Str
node_key = |x, y, leg, tt| "${I64.to_str(x)},${I64.to_str(y)},${U8.to_str(leg)},${I64.to_str(tt)}"

# one minute layer expansion.
# frontier members must all share tt; nt = tt+1 for all.
# returns: done, p2_time, p1_time, next_frontier, next_visited
bfs_step : List(List(U8)), List(List(Bliz)), List(List(Bliz)), I64, I64, I64, List((I64, I64, U8, I64)), Dict(Str, U64), I64 -> (Bool, I64, I64, List((I64, I64, U8, I64)), Dict(Str, U64))
bfs_step = |grid, hbliz, vbliz, entrance, exitcol, period, frontier, visited, p1_time| {
    nrows = u64_to_i64(List.len(grid))
    deltas = [(0, 1), (0, -1), (1, 0), (-1, 0), (0, 0)]
    last = nrows - 1
    goals = [(exitcol, last), (entrance, 0), (exitcol, last)]
    List.fold(frontier, (False, 0, p1_time, [], visited), |st, node| {
        if st.0 {
            st
        } else {
            x = node.0
            y = node.1
            leg = node.2
            nt = node.3 + 1
            List.fold(range_(0, List.len(deltas), []), st, |sst, di| {
                if sst.0 {
                    sst
                } else {
                    delta = List.get(deltas, di) ?? (0, 0)
                    nx = x + delta.0
                    ny = y + delta.1
                    blocked = cell_blocked(grid, hbliz, vbliz, nx, ny, nt)
                    valid = if ny < 0 or ny >= nrows or nx < 0 or nx >= u64_to_i64(List.len(List.get(grid, 0) ?? [])) {
                        False
                    } else {
                        True
                    }
                    if blocked or !valid {
                        sst
                    } else {
                        goal = List.get(goals, U8.to_u64(leg)) ?? (0, 0)
                        if nx == goal.0 and ny == goal.1 {
                            if leg == 2 {
                                (True, nt, sst.2, [], sst.4)
                            } else {
                                new_leg = leg + 1
                                rkey = node_key(nx, ny, new_leg, nt % period)
                                first_p1 = if leg == 0 and sst.2 < 0 {
                                    nt
                                } else {
                                    sst.2
                                }
                                (False, 0, first_p1, List.append(sst.3, (nx, ny, new_leg, nt)), Dict.insert(sst.4, rkey, 1))
                            }
                        } else {
                            rkey = node_key(nx, ny, leg, nt % period)
                            if Dict.contains(sst.4, rkey) {
                                sst
                            } else {
                                (False, 0, sst.2, List.append(sst.3, (nx, ny, leg, nt)), Dict.insert(sst.4, rkey, 1))
                            }
                        }
                    }
                }
            })
        }
    })
}

bfs_helper : List(List(U8)), List(List(Bliz)), List(List(Bliz)), I64, I64, I64, List((I64, I64, U8, I64)), Dict(Str, U64), I64 -> (I64, I64)
bfs_helper = |grid, hbliz, vbliz, entrance, exitcol, period, frontier, visited, p1| {
    if List.len(frontier) == 0 {
        (p1, -1)
    } else {
        res = bfs_step(grid, hbliz, vbliz, entrance, exitcol, period, frontier, visited, p1)
        if res.0 {
            (res.2, res.1)
        } else {
            bfs_helper(grid, hbliz, vbliz, entrance, exitcol, period, res.3, res.4, res.2)
        }
    }
}

bfs_run : List(List(U8)), List(List(Bliz)), List(List(Bliz)), I64, I64, I64 -> (I64, I64)
bfs_run = |grid, hbliz, vbliz, entrance, exitcol, period| {
    bfs_helper(grid, hbliz, vbliz, entrance, exitcol, period, [(entrance, 0, 0, 0)], Dict.empty(), -1)
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    text = Str.from_utf8(bytes) ?? ""
    parsed = parse(text)
    grid = parsed.0
    nrows = parsed.1
    ncols = parsed.2
    entrance = parsed.3
    exitcol = parsed.4
    hbliz = parsed.5
    vbliz = parsed.6
    w = ncols - 2
    h = nrows - 2
    g = u64_to_i64(gcd_u(i64_to_u64(w), i64_to_u64(h)))
    period = w * h / g
    res = bfs_run(grid, hbliz, vbliz, entrance, exitcol, period)
    _ = Stdout.line!("part1 ${I64.to_str(res.0)}")
    _ = Stdout.line!("part2 ${I64.to_str(res.1)}")
    Ok({})
}
