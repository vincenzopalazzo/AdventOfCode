app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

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

reverse_list : List(a) -> List(a)
reverse_list = |xs| {
    List.fold(xs, [], |acc, x| List.concat([x], acc))
}

# read the drawing, return one stack per column in bottom-to-top order
parse_stacks : Str -> List(List(U8))
parse_stacks = |drawing| {
    lines = Str.split_on(drawing, "\n")
    last = List.get(lines, List.len(lines) - 1) ?? ""
    initial = List.map(List.keep_if(Str.split_on(Str.trim(last), " "), |t| t != ""), |_| [])
    acc = List.fold(lines, initial, |stacks, line| {
        if !Str.contains(line, "[") {
            stacks
        } else {
            add_line(stacks, Str.to_utf8(line), 1.U64)
        }
    })
    List.map(acc, reverse_list)
}

add_line : List(List(U8)), List(U8), U64 -> List(List(U8))
add_line = |stacks, b, i| {
    if i >= List.len(b) {
        stacks
    } else {
        c = List.get(b, i) ?? 0
        ci = (i - 1) // 4
        updated = if (c >= 65 and c <= 90) or (c >= 97 and c <= 122) {
            st = List.get(stacks, ci) ?? []
            List.set(stacks, ci, List.append(st, c)) ?? stacks
        } else {
            stacks
        }
        add_line(updated, b, i + 4)
    }
}

apply_moves : List(List(U8)), List(Str), Bool -> List(List(U8))
apply_moves = |stacks, moves, block| {
    List.fold(moves, stacks, |acc, line| {
        if line == "" {
            acc
        } else {
            toks = Str.split_on(line, " ")
            n = parse_u64(List.get(toks, 1) ?? "0")
            from_i = parse_u64(List.get(toks, 3) ?? "1") - 1
            to_i = parse_u64(List.get(toks, 5) ?? "1") - 1
            src = List.get(acc, from_i) ?? []
            dst = List.get(acc, to_i) ?? []
            keep = List.len(src) - n
            rest = List.take_first(src, keep)
            moved = List.drop_first(src, keep)
            appended = if block {
                List.concat(dst, moved)
            } else {
                List.concat(dst, reverse_list(moved))
            }
            after_from = List.set(acc, from_i, rest) ?? acc
            List.set(after_from, to_i, appended) ?? after_from
        }
    })
}

top_letters : List(List(U8)) -> Str
top_letters = |stacks| {
    letters = List.map(stacks, |s| List.get(s, List.len(s) - 1) ?? 0)
    Str.from_utf8(letters) ?? ""
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    str = Str.from_utf8(bytes) ?? ""
    parts = Str.split_on(str, "\n\n")
    drawing = List.get(parts, 0) ?? ""
    move_text = List.get(parts, 1) ?? ""
    moves = Str.split_on(move_text, "\n")

    stacks = parse_stacks(drawing)
    p1 = apply_moves(stacks, moves, False)
    p2 = apply_moves(stacks, moves, True)

    _ = Stdout.line!("part1 ${top_letters(p1)}")
    _ = Stdout.line!("part2 ${top_letters(p2)}")
    Ok({})
}
