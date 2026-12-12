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
        fwd = List.fold(range_(0, List.len(bytes), []), 0.I64, |a, xx| {
            b = List.get(bytes, xx) ?? 32
            if b != 32 and u64_to_i64(xx) < x { if u64_to_i64(xx) > a { u64_to_i64(xx) } else { a } } else { a }
        })
        back = List.fold(range_(0, List.len(bytes), []), 0.I64, |a, xx| {
            b = List.get(bytes, xx) ?? 32
            if b != 32 { if u64_to_i64(xx) > a { u64_to_i64(xx) } else { a } } else { a }
        })
        (if fwd == 0 { back } else { fwd }, y)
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
        fwd = List.fold(range_(0, List.len(rows), []), 0.I64, |a, yy| {
            row = List.get(rows, yy) ?? ""
            bytes = Str.to_utf8(row)
            b = List.get(bytes, i64_to_u64(x)) ?? 32
            if b != 32 and u64_to_i64(yy) < y { if u64_to_i64(yy) > a { u64_to_i64(yy) } else { a } } else { a }
        })
        back = List.fold(range_(0, List.len(rows), []), 0.I64, |a, yy| {
            row = List.get(rows, yy) ?? ""
            bytes = Str.to_utf8(row)
            b = List.get(bytes, i64_to_u64(x)) ?? 32
            if b != 32 { if u64_to_i64(yy) > a { u64_to_i64(yy) } else { a } } else { a }
        })
        (x, (if fwd == 0 { back } else { fwd }))
    }
}

walk : Dict(Str, U8), List(Str), (I64, I64), U8, List((U64, U8)), Bool, I64 -> (I64, I64, U8)
walk = |tiles, rows, pos, d, cmds, cube, s| {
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
                fx = (p.0 / s) * s
                fy = (p.1 / s) * s
                li = p.0 - fx
                lj = p.1 - fy
                tfx = fx + dxi * s
                tfy = fy + dyi * s
                ti = if dxi == 1 { 0 } else if dxi == -1 { s - 1 } else { li }
                tj = if dyi == 1 { 0 } else if dyi == -1 { s - 1 } else { lj }
                tx = tfx + ti
                ty = tfy + tj
                b = tile_at(tiles, tx, ty)
                if b == 35 { inner } else { ((tx, ty), dd) }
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

    (p1x, p1y, p1d) = walk(tiles, rows, start, 0, cmds, False, s)
    (p2x, p2y, p2d) = walk(tiles, rows, start, 0, cmds, True, s)

    pw1 = (p1y + 1) * 1000 + (p1x + 1) * 4 + u8_to_i64(p1d)
    pw2 = (p2y + 1) * 1000 + (p2x + 1) * 4 + u8_to_i64(p2d)

    _ = Stdout.line!("part1 ${I64.to_str(pw1)}")
    _ = Stdout.line!("part2 ${I64.to_str(pw2)}")
    Ok({})
}

gcd : U64, U64 -> U64
gcd = |a, b| if b == 0 { a } else { gcd(b, a % b) }
