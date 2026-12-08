app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

parse_i64 : Str -> I64
parse_i64 = |s| I64.from_str(s) ?? 0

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

Monkey : { items: List(I64), op_kind: Str, op_value: I64, divisor: I64, t_true: U64, t_false: U64, inspected: I64 }

empty_monkey : Monkey
empty_monkey = { items: [], op_kind: "add", op_value: 0, divisor: 1, t_true: 0, t_false: 0, inspected: 0 }

parse_block : Str -> Monkey
parse_block = |block| {
    lines = Str.split_on(block, "\n") |> List.keep_if(|l| l != "")
    items_line = List.get(lines, 1) ?? ""
    items_str = Str.split_on(items_line, ": ") |> List.get(1) ?? ""
    items = List.map(Str.split_on(items_str, ", "), parse_i64)
    op_line = List.get(lines, 2) ?? ""
    op_tokens = Str.split_on(op_line, " ")
    op_sym = List.get(op_tokens, List.len(op_tokens) - 2) ?? ""
    op_arg = List.get(op_tokens, List.len(op_tokens) - 1) ?? ""
    op_kind = if op_arg == "old" { "square" } else if op_sym == "*" { "mul" } else { "add" }
    op_value = parse_i64(op_arg)
    test_line = List.get(lines, 3) ?? ""
    test_tokens = Str.split_on(test_line, " ")
    divisor = parse_i64(List.get(test_tokens, List.len(test_tokens) - 1) ?? "1")
    true_line = List.get(lines, 4) ?? ""
    true_tokens = Str.split_on(true_line, " ")
    t_true = parse_u64(List.get(true_tokens, List.len(true_tokens) - 1) ?? "0")
    false_line = List.get(lines, 5) ?? ""
    false_tokens = Str.split_on(false_line, " ")
    t_false = parse_u64(List.get(false_tokens, List.len(false_tokens) - 1) ?? "0")
    { items: items, op_kind: op_kind, op_value: op_value, divisor: divisor, t_true: t_true, t_false: t_false, inspected: 0 }
}

apply_op : I64, Str, I64 -> I64
apply_op = |w, kind, value| {
    if kind == "add" {
        w + value
    } else if kind == "mul" {
        w * value
    } else {
        w * w
    }
}

inspect_items : List(Monkey), U64, List(I64), I64, I64 -> List(Monkey)
inspect_items = |monkeys, idx, items, mode, modprod| {
    List.fold(items, monkeys, |acc, w| {
        mi = List.get(acc, idx) ?? empty_monkey
        nw = apply_op(w, mi.op_kind, mi.op_value)
        nw2 = if mode == 1 {
            nw / 3
        } else {
            nw % modprod
        }
        tgt = if nw2 % mi.divisor == 0 { mi.t_true } else { mi.t_false }
        tgt_m = List.get(acc, tgt) ?? empty_monkey
        tgt2 = { items: List.append(tgt_m.items, nw2), op_kind: tgt_m.op_kind, op_value: tgt_m.op_value, divisor: tgt_m.divisor, t_true: tgt_m.t_true, t_false: tgt_m.t_false, inspected: tgt_m.inspected }
        acc2 = List.set(acc, tgt, tgt2) ?? acc
        mi2 = List.get(acc2, idx) ?? empty_monkey
        mi3 = { items: [], op_kind: mi2.op_kind, op_value: mi2.op_value, divisor: mi2.divisor, t_true: mi2.t_true, t_false: mi2.t_false, inspected: mi2.inspected + 1 }
        List.set(acc2, idx, mi3) ?? acc2
    })
}

do_round : List(Monkey), U64, I64, I64 -> List(Monkey)
do_round = |monkeys, i, mode, modprod| {
    if List.len(monkeys) <= i {
        monkeys
    } else {
        m = List.get(monkeys, i) ?? empty_monkey
        items = m.items
        cleaned = List.set(monkeys, i, { items: [], op_kind: m.op_kind, op_value: m.op_value, divisor: m.divisor, t_true: m.t_true, t_false: m.t_false, inspected: m.inspected }) ?? monkeys
        after = inspect_items(cleaned, i, items, mode, modprod)
        do_round(after, i + 1.U64, mode, modprod)
    }
}

simulate : List(Monkey), U64, I64, I64 -> List(Monkey)
simulate = |monkeys, rounds, mode, modprod| {
    if rounds == 0 {
        monkeys
    } else {
        after = do_round(monkeys, 0.U64, mode, modprod)
        simulate(after, rounds - 1, mode, modprod)
    }
}

modulus : List(Monkey), I64 -> I64
modulus = |monkeys, acc| {
    List.fold(monkeys, acc, |p, m| p * m.divisor)
}

top_two : List(I64) -> { a: I64, b: I64 }
top_two = |counts| {
    List.fold(counts, { a: 0, b: 0 }, |best, x| {
        if x >= best.a {
            { a: x, b: best.a }
        } else if x > best.b {
            { a: best.a, b: x }
        } else {
            best
        }
    })
}

counts : List(Monkey) -> List(I64)
counts = |monkeys| List.map(monkeys, |m| m.inspected)

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(bytes) ?? ""
    blocks = Str.split_on(input, "\n\n") |> List.keep_if(|b| b != "")
    monkeys = List.map(blocks, parse_block)
    modprod = modulus(monkeys, 1)
    part1_monkeys = simulate(monkeys, 20.U64, 1, modprod)
    part1 = top_two(counts(part1_monkeys))
    _ = Stdout.line!("part1 ${I64.to_str(part1.a * part1.b)}")
    part2_monkeys = simulate(monkeys, 10000.U64, 2, modprod)
    part2 = top_two(counts(part2_monkeys))
    _ = Stdout.line!("part2 ${I64.to_str(part2.a * part2.b)}")
    Ok({})
}
