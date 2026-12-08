app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

score_move : Str -> I64
score_move = |m| {
    if m == "A" {
        1
    } else if m == "X" {
        1
    } else if m == "B" {
        2
    } else if m == "Y" {
        2
    } else {
        3
    }
}

# part 1: second column is the move to play
part1_round : I64, Str, Str -> I64
part1_round = |acc, opp, me| {
    o = score_move(opp)
    m = score_move(me)
    diff = m - o
    outcome = if diff == 0 {
        3
    } else if diff == 1 {
        6
    } else if diff == -2 {
        6
    } else {
        0
    }
    acc + m + outcome
}

# part 2: second column is the desired outcome: X lose, Y draw, Z win
part2_round : I64, Str, Str -> I64
part2_round = |acc, opp, me| {
    o = score_move(opp)
    if me == "X" {
        # lose: play the shape that loses to o
        m = if o == 1 { 3 } else if o == 2 { 1 } else { 2 }
        acc + m + 0
    } else if me == "Y" {
        acc + o + 3
    } else {
        # win: play the shape that beats o
        m = if o == 1 { 2 } else if o == 2 { 3 } else { 1 }
        acc + m + 6
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    str = Str.from_utf8(bytes) ?? ""
    lines = Str.split_on(str, "\n")
    (p1, p2) = List.fold(lines, (0.I64, 0.I64), |acc, line| {
        (a1, a2) = acc
        if line == "" {
            acc
        } else {
            parts = Str.split_on(line, " ")
            opp = List.get(parts, 0) ?? ""
            me = List.get(parts, 1) ?? ""
            (part1_round(a1, opp, me), part2_round(a2, opp, me))
        }
    })
    _ = Stdout.line!("part1 ${p1.to_str()}")
    _ = Stdout.line!("part2 ${p2.to_str()}")
    Ok({})
}
