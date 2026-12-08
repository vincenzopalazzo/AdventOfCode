app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

parse_i64 : Str -> I64
parse_i64 = |s| {
    List.fold(Str.to_utf8(s), 0, |acc, x| {
        if x >= 48 and x <= 57 {
            acc * 10 + (I64.from_str(U64.to_str(U8.to_u64(x - 48))) ?? 0)
        } else {
            acc
        }
    })
}

key_of : I64, I64 -> Str
key_of = |x, y| "${I64.to_str(x)},${I64.to_str(y)}"

min64 : I64, I64 -> I64
min64 = |a, b| if a < b { a } else { b }

max64 : I64, I64 -> I64
max64 = |a, b| if a > b { a } else { b }

add_line : Dict(Str, Bool), {x: I64, y: I64}, {x: I64, y: I64} -> Dict(Str, Bool)
add_line = |dict, a, b| {
    if a.x == b.x {
        add_col(dict, a.x, min64(a.y, b.y), max64(a.y, b.y))
    } else {
        add_row(dict, a.y, min64(a.x, b.x), max64(a.x, b.x))
    }
}

add_col : Dict(Str, Bool), I64, I64, I64 -> Dict(Str, Bool)
add_col = |dict, x, y0, y1| {
    if y0 > y1 {
        dict
    } else {
        add_col(Dict.insert(dict, key_of(x, y0), True), x, y0 + 1, y1)
    }
}

add_row : Dict(Str, Bool), I64, I64, I64 -> Dict(Str, Bool)
add_row = |dict, y, x0, x1| {
    if x0 > x1 {
        dict
    } else {
        add_row(Dict.insert(dict, key_of(x0, y), True), y, x0 + 1, x1)
    }
}

parse_point : Str -> {x: I64, y: I64}
parse_point = |s| {
    parts = Str.split_on(s, ",")
    x = List.get(parts, 0) ?? "0"
    y = List.get(parts, 1) ?? "0"
    { x: parse_i64(x), y: parse_i64(y) }
}

range_ : U64, U64, List(U64) -> List(U64)
range_ = |i, n, acc| {
    if i >= n {
        acc
    } else {
        range_(i + 1, n, List.append(acc, i))
    }
}

add_segments : Dict(Str, Bool), List(Str) -> Dict(Str, Bool)
add_segments = |dict, pts| {
    List.fold(range_(0, List.len(pts) - 1, []), dict, |d, i| {
        a = List.get(pts, i) ?? "0,0"
        b = List.get(pts, i + 1) ?? "0,0"
        add_line(d, parse_point(a), parse_point(b))
    })
}

blocked : Dict(Str, Bool), I64, I64 -> Bool
blocked = |dict, x, y| Dict.get(dict, key_of(x, y)) ?? False

# part1 fall: void below max rock row
fall : Dict(Str, Bool), I64, I64, I64 -> (I64, I64, Bool)
fall = |dict, x, y, max_y| {
    if y + 1 > max_y {
        (x, y, True)
    } else if !blocked(dict, x, y + 1) {
        fall(dict, x, y + 1, max_y)
    } else if !blocked(dict, x - 1, y + 1) {
        fall(dict, x - 1, y + 1, max_y)
    } else if !blocked(dict, x + 1, y + 1) {
        fall(dict, x + 1, y + 1, max_y)
    } else {
        (x, y, False)
    }
}

simulate_void : Dict(Str, Bool), I64, U64 -> U64
simulate_void = |dict, max_y, count| {
    (nx, ny, void) = fall(dict, 500, 0, max_y)
    if void {
        count
    } else {
        simulate_void(Dict.insert(dict, key_of(nx, ny), True), max_y, count + 1)
    }
}

# part2 fall: solid virtual floor row at floor_y
fall_floor : Dict(Str, Bool), I64, I64, I64 -> (I64, I64)
fall_floor = |dict, x, y, floor_y| {
    move = can_move(dict, x, y, floor_y)
    if move == 1 {
        fall_floor(dict, x, y + 1, floor_y)
    } else if move == 2 {
        fall_floor(dict, x - 1, y + 1, floor_y)
    } else if move == 3 {
        fall_floor(dict, x + 1, y + 1, floor_y)
    } else {
        (x, y)
    }
}

can_move : Dict(Str, Bool), I64, I64, I64 -> I64
can_move = |dict, x, y, floor_y| {
    down_blocked = (y + 1 == floor_y) or blocked(dict, x, y + 1)
    left_blocked = (y + 1 == floor_y) or blocked(dict, x - 1, y + 1)
    right_blocked = (y + 1 == floor_y) or blocked(dict, x + 1, y + 1)
    if !down_blocked {
        1
    } else if !left_blocked {
        2
    } else if !right_blocked {
        3
    } else {
        0
    }
}

simulate_floor : Dict(Str, Bool), I64, U64 -> U64
simulate_floor = |dict, floor_y, count| {
    if blocked(dict, 500, 0) {
        count
    } else {
        (nx, ny) = fall_floor(dict, 500, 0, floor_y)
        simulate_floor(Dict.insert(dict, key_of(nx, ny), True), floor_y, count + 1)
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    text = Str.from_utf8(bytes) ?? ""
    lines = Str.split_on(text, "\n") |> List.keep_if(|l| l != "")
    dict = List.fold(lines, Dict.empty(), |d, line| {
        pts = Str.split_on(line, " -> ")
        add_segments(d, pts)
    })
    max_y = List.fold(lines, 0, |m, line| {
        pts = Str.split_on(line, " -> ") |> List.map(parse_point)
        List.fold(pts, m, |mm, p| if p.y > mm { p.y } else { mm })
    })
    part1 = simulate_void(dict, max_y, 0.U64)
    _ = Stdout.line!("part1 ${U64.to_str(part1)}")
    part2 = simulate_floor(dict, max_y + 2, 0.U64)
    _ = Stdout.line!("part2 ${U64.to_str(part2)}")
    Ok({})
}
