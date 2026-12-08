app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

abs64 : I64 -> I64
abs64 = |x| if x < 0 { 0 - x } else { x }

parse_i64 : Str -> I64
parse_i64 = |s| {
    List.fold(Str.to_utf8(s), (0, 1), |(acc, sign), x| {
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

sort_pairs : List({l: I64, r: I64}) -> List({l: I64, r: I64})
sort_pairs = |list| {
    List.fold(list, [], |acc, iv| insert_sorted(acc, iv, []))
}

insert_sorted : List({l: I64, r: I64}), {l: I64, r: I64}, List({l: I64, r: I64}) -> List({l: I64, r: I64})
insert_sorted = |acc, iv, prefix| {
    if List.len(acc) == 0 {
        List.concat(prefix, [iv])
    } else {
        head = List.get(acc, 0) ?? iv
        tail = List.drop_first(acc, 1)
        if iv.l <= head.l {
            List.concat(List.concat(prefix, [iv]), acc)
        } else {
            insert_sorted(tail, iv, List.append(prefix, head))
        }
    }
}

union_cover : List({l: I64, r: I64}) -> List({l: I64, r: I64})
union_cover = |list| {
    merged = sort_pairs(list)
    List.fold(merged, [], |out, iv| {
        if List.len(out) == 0 {
            [iv]
        } else {
            last = List.get(out, List.len(out) - 1) ?? iv
            if iv.l <= last.r + 1 {
                new_last = { l: last.l, r: max64(last.r, iv.r) }
                List.concat(List.drop_last(out, 1), [new_last])
            } else {
                List.append(out, iv)
            }
        }
    })
}

max64 : I64, I64 -> I64
max64 = |a, b| if a > b { a } else { b }

cover_len : List({l: I64, r: I64}) -> I64
cover_len = |list| {
    List.fold(union_cover(list), 0, |acc, iv| acc + (iv.r - iv.l + 1))
}

unique_row_beacons : List({x: I64, y: I64}), I64 -> U64
unique_row_beacons = |beacons, row| {
    List.keep_if(beacons, |b| b.y == row)
        |> List.map(|b| b.x)
        |> sort_i64s
        |> dedup_count
}

sort_i64s : List(I64) -> List(I64)
sort_i64s = |list| {
    List.fold(list, [], |acc, v| ins_i64(acc, v))
}

ins_i64 : List(I64), I64 -> List(I64)
ins_i64 = |acc, v| {
    List.fold(acc, { out: [], done: False }, |st, e| {
        if st.done {
            { out: List.append(st.out, e), done: True }
        } else if v < e {
            { out: List.concat(List.append(st.out, v), List.concat([e], List.drop_first(acc, List.len(st.out)))), done: True }
        } else {
            { out: List.append(st.out, e), done: False }
        }
    }) |> (|st| if st.done { st.out } else { List.append(st.out, v) })
}

dedup_count : List(I64) -> U64
dedup_count = |list| {
    List.fold(list, { prev: -9999999999, count: 0.U64 }, |st, v| {
        if v == st.prev {
            st
        } else {
            { prev: v, count: st.count + 1 }
        }
    }).count
}

find_gap_in_row : List({l: I64, r: I64}), I64 -> I64
find_gap_in_row = |list, bound| {
    sorted = sort_pairs(list)
    List.fold(sorted, { prev: 0, gap: -1 }, |st, iv| {
        if st.gap >= 0 {
            st
        } else if iv.l > st.prev {
            { prev: st.prev, gap: st.prev }
        } else {
            { prev: max64(st.prev, iv.r + 1), gap: -1 }
        }
    }) |> (|st| {
        if st.gap >= 0 {
            st.gap
        } else if st.prev <= bound {
            st.prev
        } else {
            -1
        }
    })
}

solve_rows : List({ sx: I64, sy: I64, bx: I64, by: I64, d: I64 }), I64, I64 -> I64
solve_rows = |sensors, row, bound| {
    if row > bound {
        -1
    } else {
        ivs = List.map(sensors, |s| {
            dy = abs64(s.sy - row)
            if dy <= s.d {
                half = s.d - dy
                [{ l: s.sx - half, r: s.sx + half }]
            } else {
                []
            }
        }) |> List.join
        gap = find_gap_in_row(ivs, bound)
        if gap >= 0 {
            gap * 4000000 + row
        } else {
            solve_rows(sensors, row + 1, bound)
        }
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |args| {
    bytes = Stdin.read_to_end!() ?? []
    text = Str.from_utf8(bytes) ?? ""
    lines = Str.split_on(text, "\n") |> List.keep_if(|l| l != "")
    sensors = List.map(lines, |line| {
        ns = parse_numbers(line)
        sx = List.get(ns, 0) ?? 0
        sy = List.get(ns, 1) ?? 0
        bx = List.get(ns, 2) ?? 0
        by = List.get(ns, 3) ?? 0
        d = abs64(sx - bx) + abs64(sy - by)
        { sx, sy, bx, by, d }
    })
    row_s = List.get(args, 1) |> (|a| match a {
        Ok(x) => OsStr.display(x),
        Err(_) => "2000000",
    })
    row = parse_i64(row_s)
    bound_s = List.get(args, 2) |> (|a| match a {
        Ok(x) => OsStr.display(x),
        Err(_) => "4000000",
    })
    bound = parse_i64(bound_s)
    intervals = List.map(sensors, |s| {
        dy = abs64(s.sy - row)
        if dy <= s.d {
            l = s.sx - (s.d - dy)
            r = s.sx + (s.d - dy)
            [{ l, r }]
        } else {
            []
        }
    }) |> List.join
    covered = cover_len(intervals)
    beacons = List.map(sensors, |s| { x: s.bx, y: s.by })
    known_in_row = unique_row_beacons(beacons, row)
    _ = Stdout.line!("part1 ${I64.to_str(covered - (I64.from_str(U64.to_str(known_in_row)) ?? 0))}")
    tuning = solve_rows(sensors, 0, bound)
    _ = Stdout.line!("part2 ${I64.to_str(tuning)}")
    Ok({})
}
