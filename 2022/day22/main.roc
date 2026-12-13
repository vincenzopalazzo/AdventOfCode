app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

# directions: 0=E 1=S 2=W 3=N (match AoC facing values)
di : List(I64)
di = [1, 0, -1, 0]

dj : List(I64)
dj = [0, 1, 0, -1]

key : I64, I64 -> Str
key = |x, y| "${I64.to_str(x)},${I64.to_str(y)}"

range_ : U64, U64, List(U64) -> List(U64)
range_ = |i, n, acc| if i >= n { acc } else { range_(i + 1, n, List.append(acc, i)) }

u64_to_i64 : U64 -> I64
u64_to_i64 = |x| I64.from_str(U64.to_str(x)) ?? 0

i64_to_u64 : I64 -> U64
i64_to_u64 = |x| U64.from_str(I64.to_str(x)) ?? 0

u8_to_i64 : U8 -> I64
u8_to_i64 = |x| I64.from_str(U64.to_str(U8.to_u64(x))) ?? 0

parse_input : Str -> (List(Str), Str)
parse_input = |text| {
    parts = Str.split_on(text, "\n")
    split_at = List.fold(range_(0, List.len(parts), []), List.len(parts), |acc, i| {
        if (List.get(parts, i) ?? "x") == "" and acc == List.len(parts) { i } else { acc }
    })
    (List.take_first(parts, split_at), Str.trim(List.get(parts, split_at + 1) ?? ""))
}

collect_cells : List(Str) -> Dict(Str, U8)
collect_cells = |rows| {
    List.fold(range_(0, List.len(rows), []), Dict.empty(), |acc, y| {
        row = List.get(rows, y) ?? ""
        bytes = Str.to_utf8(row)
        List.fold(range_(0, List.len(bytes), []), acc, |facc, x| {
            b = List.get(bytes, x) ?? 32
            if b == 32 {
                facc
            } else {
                Dict.insert(facc, key(u64_to_i64(x), u64_to_i64(y)), b)
            }
        })
    })
}

find_start : List(Str) -> (I64, I64)
find_start = |rows| {
    List.fold(range_(0, List.len(rows), []), (9999, 9999), |acc, y| {
        row = List.get(rows, y) ?? ""
        bytes = Str.to_utf8(row)
        List.fold(range_(0, List.len(bytes), []), acc, |facc, x| {
            b = List.get(bytes, x) ?? 32
            if b == 46 {
                xi = u64_to_i64(x)
                yi = u64_to_i64(y)
                if yi < facc.1 or (yi == facc.1 and xi < facc.0) {
                    (xi, yi)
                } else {
                    facc
                }
            } else {
                facc
            }
        })
    })
}

parse_path : Str -> List((U64, U8))
parse_path = |path| {
    bytes = Str.to_utf8(path)
    final = List.fold(bytes, { cmds: [], cur: 0.U64 }, |st, b| {
        if b >= 48 and b <= 57 {
            { cmds: st.cmds, cur: st.cur * 10 + U8.to_u64(b - 48) }
        } else if b == 82 {
            { cmds: List.append(st.cmds, (st.cur, 1.U8)), cur: 0 }
        } else if b == 76 {
            { cmds: List.append(st.cmds, (st.cur, 3.U8)), cur: 0 }
        } else {
            st
        }
    })
    if final.cur != 0 { List.append(final.cmds, (final.cur, 0.U8)) } else { final.cmds }
}

turn : U8, U8 -> U8
turn = |d, t| {
    if t == 1 {
        if d == 3 { 0 } else { d + 1 }
    } else {
        if d == 0 { 3 } else { d - 1 }
    }
}

tile_at : Dict(Str, U8), I64, I64 -> U8
tile_at = |tiles, x, y| Dict.get(tiles, key(x, y)) ?? 32

# --- cube helpers (part 2) ---
# an orientation is ((normal), (axis of local "right" face dir, dd==0), (axis of local "down" face dir, dd==1))
# axisv maps a facing direction dd onto the world axis the walker's "forward" vector lines up with,
# so folding a neighbor face is a rotation of the whole triple. dd==0 -> o.1, dd==1 -> o.2,
# dd==2 -> -o.1, dd==3 -> -o.2.
negv : (I64, I64, I64) -> (I64, I64, I64)
negv = |v| (-v.0, -v.1, -v.2)

cross : (I64, I64, I64), (I64, I64, I64) -> (I64, I64, I64)
cross = |a, b| (a.1 * b.2 - a.2 * b.1, a.2 * b.0 - a.0 * b.2, a.0 * b.1 - a.1 * b.0)

axisv : ((I64, I64, I64), (I64, I64, I64), (I64, I64, I64)), U8 -> (I64, I64, I64)
axisv = |o, dd| {
    if dd == 0 { o.1 } else if dd == 1 { o.2 } else if dd == 2 { negv(o.1) } else { negv(o.2) }
}

vec_key : (I64, I64, I64) -> Str
vec_key = |v| "${I64.to_str(v.0)}|${I64.to_str(v.1)}|${I64.to_str(v.2)}"

face_key : I64, I64 -> Str
face_key = |fi, fj| "${I64.to_str(fi)},${I64.to_str(fj)}"

dir_offset : U8 -> (I64, I64)
dir_offset = |dd| {
    if dd == 0 { (1, 0) } else if dd == 1 { (0, 1) } else if dd == 2 { (-1, 0) } else { (0, -1) }
}

contains_str : List(Str), Str -> Bool
contains_str = |xs, target| List.fold(xs, False, |acc, x| if x == target { True } else { acc })

pick_root : List((I64, I64, I64, I64)) -> (I64, I64, I64, I64)
pick_root = |faces| {
    List.fold(faces, List.get(faces, 0) ?? (0, 0, 0, 0), |acc, f| {
        if f.3 < acc.3 or (f.3 == acc.3 and f.2 < acc.2) { f } else { acc }
    })
}

fold_orientation : (I64, I64, I64), (I64, I64, I64), (I64, I64, I64), U8 -> ((I64, I64, I64), (I64, I64, I64), (I64, I64, I64))
fold_orientation = |n, r, d, dd| {
    if dd == 0 { (r, negv(n), d) } else if dd == 2 { (negv(r), n, d) } else if dd == 1 { (d, r, negv(n)) } else { (negv(d), r, n) }
}

cell_has_tiles : List(Str), I64, I64, I64 -> Bool
cell_has_tiles = |rows, x0, y0, s| {
    List.fold(range_(0, i64_to_u64(s), []), False, |acc, dy| {
        row = List.get(rows, i64_to_u64(y0 + u64_to_i64(dy))) ?? ""
        bytes = Str.to_utf8(row)
        List.fold(range_(0, i64_to_u64(s), []), acc, |ainner, dx| {
            b = List.get(bytes, i64_to_u64(x0 + u64_to_i64(dx))) ?? 32
            if b != 32 { True } else { ainner }
        })
    })
}

collect_faces : List(Str), I64, I64 -> List((I64, I64, I64, I64))
collect_faces = |rows, cols, s| {
    nx = cols / s
    ny = u64_to_i64(List.len(rows)) / s
    List.fold(range_(0, i64_to_u64(ny), []), [], |acc_y, cy| {
        List.fold(range_(0, i64_to_u64(nx), []), acc_y, |acc_x, cx| {
            x0 = u64_to_i64(cx) * s
            y0 = u64_to_i64(cy) * s
            if cell_has_tiles(rows, x0, y0, s) {
                List.append(acc_x, (x0, y0, u64_to_i64(cx), u64_to_i64(cy)))
            } else {
                acc_x
            }
        })
    })
}

find_face : List((I64, I64, I64, I64)), Str -> (I64, I64, I64, I64)
find_face = |faces, target| {
    List.fold(faces, (0, 0, 0, 0), |acc, f| if face_key(f.2, f.3) == target { f } else { acc })
}

assign_orientations : List((I64, I64, I64, I64)) -> Dict(Str, ((I64, I64, I64), (I64, I64, I64), (I64, I64, I64)))
assign_orientations = |faces| {
    root = pick_root(faces)
    rkey = face_key(root.2, root.3)
    init = { ori: Dict.insert(Dict.empty(), rkey, ((0, -1, 0), (1, 0, 0), (0, 0, 1))), assigned: [rkey] }
    state = List.fold(range_(0, List.len(faces), []), init, |st, _| {
        List.fold(faces, st, |fst, f| {
            fkey = face_key(f.2, f.3)
            if !(contains_str(fst.assigned, fkey)) {
                fst
            } else {
                o = Dict.get(fst.ori, fkey) ?? ((0, 0, 0), (0, 0, 0), (0, 0, 0))
                List.fold(range_(0, 4, []), fst, |dst, draw| {
                    dd = U8.from_str(U64.to_str(draw)) ?? 0
                    (dx, dy) = dir_offset(dd)
                    nkey = face_key(f.2 + dx, f.3 + dy)
                    if contains_str(dst.assigned, nkey) {
                        dst
                    } else {
                        nf = find_face(faces, nkey)
                        if face_key(nf.2, nf.3) == nkey {
                            no = fold_orientation(o.0, o.1, o.2, dd)
                            { ori: Dict.insert(dst.ori, nkey, no), assigned: List.append(dst.assigned, nkey) }
                        } else {
                            dst
                        }
                    }
                })
            }
        })
    })
    state.ori
}

build_cube_data : List(Str), I64, I64 -> (Dict(Str, ((I64, I64, I64), (I64, I64, I64), (I64, I64, I64))), Dict(Str, Str), Dict(Str, (I64, I64)))
build_cube_data = |rows, cols, s| {
    faces = collect_faces(rows, cols, s)
    ori = assign_orientations(faces)
    by_normal = List.fold(faces, Dict.empty(), |acc, f| {
        fkey = face_key(f.2, f.3)
        o = Dict.get(ori, fkey) ?? ((0, 0, 0), (0, 0, 0), (0, 0, 0))
        Dict.insert(acc, vec_key(o.0), fkey)
    })
    origins = List.fold(faces, Dict.empty(), |acc, f| {
        Dict.insert(acc, face_key(f.2, f.3), (f.0, f.1))
    })
    (ori, by_normal, origins)
}

find_facing : ((I64, I64, I64), (I64, I64, I64), (I64, I64, I64)), (I64, I64, I64), U8 -> U8
find_facing = |bo, wp, fallback| {
    res = List.fold(range_(0, 4, []), 99.U8, |acc, draw| {
        d2 = U8.from_str(U64.to_str(draw)) ?? 0
        if acc == 99 and axisv(bo, d2) == wp { d2 } else { acc }
    })
    if res == 99 { fallback } else { res }
}

cube_entry : (I64, I64, I64), ((I64, I64, I64), (I64, I64, I64), (I64, I64, I64)), I64, I64, (I64, I64), U8 -> (I64, I64)
cube_entry = |a, bo, coord, s, borigin, newdd| {
    (bx, by) = borigin
    t = if bo.1 == a { coord } else if bo.1 == negv(a) { s - 1 - coord } else if bo.2 == a { coord } else if bo.2 == negv(a) { s - 1 - coord } else { coord }
    if newdd == 0 { (bx, by + t) } else if newdd == 2 { (bx + s - 1, by + t) } else if newdd == 1 { (bx + t, by) } else { (bx + t, by + s - 1) }
}

# part 1: nearest tile in this direction cycling within the same row/column
wrap_target : List(Str), I64, I64, U8 -> (I64, I64)
wrap_target = |rows, x, y, d| {
    if d == 0 {
        row = List.get(rows, i64_to_u64(y)) ?? ""
        bytes = Str.to_utf8(row)
        fwd = List.fold(range_(0, List.len(bytes), []), 9999.I64, |a, xx| {
            b = List.get(bytes, xx) ?? 32
            if b != 32 and u64_to_i64(xx) > x { if u64_to_i64(xx) < a { u64_to_i64(xx) } else { a } } else { a }
        })
        back = List.fold(range_(0, List.len(bytes), []), 9999.I64, |a, xx| {
            b = List.get(bytes, xx) ?? 32
            if b != 32 { if u64_to_i64(xx) < a { u64_to_i64(xx) } else { a } } else { a }
        })
        (if fwd == 9999 { back } else { fwd }, y)
    } else if d == 2 {
        row = List.get(rows, i64_to_u64(y)) ?? ""
        bytes = Str.to_utf8(row)
        fwd = List.fold(range_(0, List.len(bytes), []), -1.I64, |a, xx| {
            b = List.get(bytes, xx) ?? 32
            if b != 32 and u64_to_i64(xx) < x { if u64_to_i64(xx) > a { u64_to_i64(xx) } else { a } } else { a }
        })
        back = List.fold(range_(0, List.len(bytes), []), -1.I64, |a, xx| {
            b = List.get(bytes, xx) ?? 32
            if b != 32 { if u64_to_i64(xx) > a { u64_to_i64(xx) } else { a } } else { a }
        })
        (if fwd == -1 { back } else { fwd }, y)
    } else if d == 1 {
        fwd = List.fold(range_(0, List.len(rows), []), 9999.I64, |a, yy| {
            row = List.get(rows, yy) ?? ""
            bytes = Str.to_utf8(row)
            b = List.get(bytes, i64_to_u64(x)) ?? 32
            if b != 32 and u64_to_i64(yy) > y { if u64_to_i64(yy) < a { u64_to_i64(yy) } else { a } } else { a }
        })
        back = List.fold(range_(0, List.len(rows), []), 9999.I64, |a, yy| {
            row = List.get(rows, yy) ?? ""
            bytes = Str.to_utf8(row)
            b = List.get(bytes, i64_to_u64(x)) ?? 32
            if b != 32 { if u64_to_i64(yy) < a { u64_to_i64(yy) } else { a } } else { a }
        })
        (x, (if fwd == 9999 { back } else { fwd }))
    } else {
        fwd = List.fold(range_(0, List.len(rows), []), -1.I64, |a, yy| {
            row = List.get(rows, yy) ?? ""
            bytes = Str.to_utf8(row)
            b = List.get(bytes, i64_to_u64(x)) ?? 32
            if b != 32 and u64_to_i64(yy) < y { if u64_to_i64(yy) > a { u64_to_i64(yy) } else { a } } else { a }
        })
        back = List.fold(range_(0, List.len(rows), []), -1.I64, |a, yy| {
            row = List.get(rows, yy) ?? ""
            bytes = Str.to_utf8(row)
            b = List.get(bytes, i64_to_u64(x)) ?? 32
            if b != 32 { if u64_to_i64(yy) > a { u64_to_i64(yy) } else { a } } else { a }
        })
        (x, (if fwd == -1 { back } else { fwd }))
    }
}

walk : Dict(Str, U8), List(Str), (I64, I64), U8, List((U64, U8)), Bool, I64, (Dict(Str, ((I64, I64, I64), (I64, I64, I64), (I64, I64, I64))), Dict(Str, Str), Dict(Str, (I64, I64))) -> (I64, I64, U8)
walk = |tiles, rows, pos, d, cmds, cube, s, cube_data| {
    fin = List.fold(cmds, (pos, d), |acc, (count, t)| {
        after_steps = List.fold(range_(0, count, []), acc, |inner, _stp| {
            (p, dd) = inner
            diidx = U64.from_str(U64.to_str(U8.to_u64(dd))) ?? 0
            dxi = List.get(di, diidx) ?? 0
            dyi = List.get(dj, diidx) ?? 0
            nx = p.0 + dxi
            ny = p.1 + dyi
            nb = tile_at(tiles, nx, ny)
            if nb != 32 {
                if nb == 35 { inner } else { ((nx, ny), dd) }
            } else if cube {
                (ori, by_normal, origins) = cube_data
                fkey = face_key(p.0 / s, p.1 / s)
                (ox, oy) = Dict.get(origins, fkey) ?? (0, 0)
                li = p.0 - ox
                lj = p.1 - oy
                o = Dict.get(ori, fkey) ?? ((0, 0, 0), (0, 0, 0), (0, 0, 0))
                w = axisv(o, dd)
                bface = Dict.get(by_normal, vec_key(w)) ?? fkey
                bo = Dict.get(ori, bface) ?? o
                edge_axis = if dd == 0 or dd == 2 { o.2 } else { o.1 }
                wp = if cross(edge_axis, o.0) == bo.0 {
                    cross(edge_axis, w)
                } else if cross(o.0, edge_axis) == bo.0 {
                    cross(w, edge_axis)
                } else {
                    w
                }
                newdd = find_facing(bo, wp, dd)
                (bx, by) = Dict.get(origins, bface) ?? (ox, oy)
                coord = if dd == 0 or dd == 2 { lj } else { li }
                npos = cube_entry(edge_axis, bo, coord, s, (bx, by), newdd)
                b = tile_at(tiles, npos.0, npos.1)
                if b == 35 { inner } else { (npos, newdd) }
            } else {
                np = wrap_target(rows, p.0, p.1, dd)
                b = tile_at(tiles, np.0, np.1)
                if b == 35 { inner } else { (np, dd) }
            }
        })
        if t == 0 { after_steps } else { ((after_steps.0), turn(after_steps.1, t)) }
    })
    (fin.0.0, fin.0.1, fin.1)
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    text = Str.from_utf8(bytes) ?? ""
    (rows, path) = parse_input(text)
    tiles = collect_cells(rows)
    start = find_start(rows)
    cmds = parse_path(path)

    n_rows = List.len(rows)
    max_cols = List.fold(rows, 0.U64, |acc, r| if List.len(Str.to_utf8(r)) > acc { List.len(Str.to_utf8(r)) } else { acc })
    s = u64_to_i64(gcd(max_cols, n_rows))

    cols_i64 = u64_to_i64(max_cols)
    cube_data = build_cube_data(rows, cols_i64, s)
    (p1x, p1y, p1d) = walk(tiles, rows, start, 0, cmds, False, s, cube_data)
    (p2x, p2y, p2d) = walk(tiles, rows, start, 0, cmds, True, s, cube_data)

    pw1 = (p1y + 1) * 1000 + (p1x + 1) * 4 + u8_to_i64(p1d)
    pw2 = (p2y + 1) * 1000 + (p2x + 1) * 4 + u8_to_i64(p2d)

    _ = Stdout.line!("part1 ${I64.to_str(pw1)}")
    _ = Stdout.line!("part2 ${I64.to_str(pw2)}")
    Ok({})
}

gcd : U64, U64 -> U64
gcd = |a, b| if b == 0 { a } else { gcd(b, a % b) }
