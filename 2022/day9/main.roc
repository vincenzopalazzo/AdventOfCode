app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

abs64 : I64 -> I64
abs64 = |x| {
    if x < 0 { 0 - x } else { x }
}

sign64 : I64 -> I64
sign64 = |x| {
    if x > 0 {
        1
    } else if x < 0 {
        -1
    } else {
        0
    }
}

parse_u64 : Str -> U64
parse_u64 = |s| {
    List.fold(Str.to_utf8(s), 0.U64, |acc, x| {
        if x >= 48 and x <= 57 {
            acc * 10 + U8.to_u64(x - 48)
        } else {
            acc
        }
    })
}

key_of : I64, I64 -> Str
key_of = |x, y| "${I64.to_str(x)},${I64.to_str(y)}"

new_knots : U64 -> List({x: I64, y: I64})
new_knots = |n| {
    range_(n) |> List.map(|_| { x: 0, y: 0 })
}

range_go : U64, List(U64) -> List(U64)
range_go = |i, acc| {
    if i == 0 {
        acc
    } else {
        range_go(i - 1, List.concat([i - 1], acc))
    }
}

range_ : U64 -> List(U64)
range_ = |n| range_go(n, [])

move_one : {knots: List({x: I64, y: I64}), visited: Dict(Str, Bool)}, {dx: I64, dy: I64} -> {knots: List({x: I64, y: I64}), visited: Dict(Str, Bool)}
move_one = |state, dir| {
    head = List.get(state.knots, 0) ?? { x: 0, y: 0 }
    new_head = { x: head.x + dir.dx, y: head.y + dir.dy }
    knots1 = List.set(state.knots, 0, new_head) ?? state.knots
    final = fold_knots(knots1, 1, List.len(knots1))
    last = List.get(final, List.len(final) - 1) ?? new_head
    _ = dir
    { knots: final, visited: Dict.insert(state.visited, key_of(last.x, last.y), True) }
}

fold_knots : List({x: I64, y: I64}), U64, U64 -> List({x: I64, y: I64})
fold_knots = |knots, i, n| {
    if i >= n {
        knots
    } else {
        prev = List.get(knots, i - 1) ?? { x: 0, y: 0 }
        cur = List.get(knots, i) ?? { x: 0, y: 0 }
        dx = prev.x - cur.x
        dy = prev.y - cur.y
        new_cur = if abs64(dx) > 1 or abs64(dy) > 1 {
            { x: cur.x + sign64(dx), y: cur.y + sign64(dy) }
        } else {
            cur
        }
        knots2 = List.set(knots, i, new_cur) ?? knots
        fold_knots(knots2, i + 1, n)
    }
}

step_repeat : {knots: List({x: I64, y: I64}), visited: Dict(Str, Bool)}, {dx: I64, dy: I64}, U64 -> {knots: List({x: I64, y: I64}), visited: Dict(Str, Bool)}
step_repeat = |state, dir, n| {
    if n == 0 {
        state
    } else {
        step_repeat(move_one(state, dir), dir, n - 1)
    }
}

simulate : List({dx: I64, dy: I64, n: U64}), U64 -> U64
simulate = |moves, knot_count| {
    start = { knots: new_knots(knot_count), visited: Dict.empty() }
    final = List.fold(moves, start, |state, m| step_repeat(state, { dx: m.dx, dy: m.dy }, m.n))
    Dict.len(final.visited)
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    lines = Str.split_on(Str.from_utf8(bytes) ?? "", "\n") |> List.keep_if(|l| l != "")
    moves = List.map(lines, |line| {
        toks = Str.split_on(line, " ")
        d = List.get(toks, 0) ?? "R"
        n = parse_u64(List.get(toks, 1) ?? "0")
        p = if d == "R" { { dx: 1, dy: 0 } } else if d == "L" { { dx: -1, dy: 0 } } else if d == "U" { { dx: 0, dy: 1 } } else if d == "D" { { dx: 0, dy: -1 } } else { { dx: 0, dy: 0 } }
        { dx: p.dx, dy: p.dy, n: n }
    })
    p1 = simulate(moves, 2)
    p2 = simulate(moves, 10)
    _ = Stdout.line!("part1 ${U64.to_str(p1)}")
    _ = Stdout.line!("part2 ${U64.to_str(p2)}")
    Ok({})
}
