app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

Node : { kind: Str, value: I64, left: Str, op: Str, right: Str }

num_node : I64 -> Node
num_node = |n| { kind: "num", value: n, left: "", op: "", right: "" }

op_node : Str, Str, Str -> Node
op_node = |l, op, r| { kind: "op", value: 0, left: l, op: op, right: r }

parse_line : Str -> (Str, Node)
parse_line = |line| {
    parts = Str.split_on(line, ":")
    name = Str.trim(List.get(parts, 0) ?? "")
    rest = Str.trim(List.get(parts, 1) ?? "")
    tokens = Str.split_on(rest, " ") |> List.keep_if(|t| t != "")
    if List.len(tokens) == 3 {
        l = List.get(tokens, 0) ?? ""
        op = List.get(tokens, 1) ?? ""
        r = List.get(tokens, 2) ?? ""
        (name, op_node(l, op, r))
    } else {
        (name, num_node(I64.from_str(rest) ?? 0))
    }
}

apply_op : Str, I64, I64 -> I64
apply_op = |op, a, b| {
    if op == "+" {
        a + b
    } else if op == "-" {
        a - b
    } else if op == "*" {
        a * b
    } else {
        a / b
    }
}

contains_humn : Dict(Str, Node), Str -> Bool
contains_humn = |monkeys, name| {
    node = Dict.get(monkeys, name) ?? num_node(0)
    if node.kind == "num" {
        name == "humn"
    } else {
        if name == "humn" {
            True
        } else {
            contains_humn(monkeys, node.left) or contains_humn(monkeys, node.right)
        }
    }
}

evaluate : Dict(Str, Node), Str, I64 -> I64
evaluate = |monkeys, name, humn_value| {
    node = Dict.get(monkeys, name) ?? num_node(0)
    if name == "humn" {
        humn_value
    } else if node.kind == "num" {
        node.value
    } else {
        a = evaluate(monkeys, node.left, humn_value)
        b = evaluate(monkeys, node.right, humn_value)
        apply_op(node.op, a, b)
    }
}

solve : Dict(Str, Node), Str, I64 -> I64
solve = |monkeys, name, target| {
    if name == "humn" {
        target
    } else {
        node = Dict.get(monkeys, name) ?? num_node(0)
        if node.kind == "num" {
            target
        } else {
        l = node.left
        r = node.right
        op = node.op
        left_symbolic = contains_humn(monkeys, l)
        if left_symbolic {
            b = evaluate(monkeys, r, 0)
            new_target = if op == "+" {
                target - b
            } else if op == "-" {
                target + b
            } else if op == "*" {
                target / b
            } else {
                target * b
            }
            solve(monkeys, l, new_target)
        } else {
            a = evaluate(monkeys, l, 0)
            new_target = if op == "+" {
                target - a
            } else if op == "-" {
                a - target
            } else if op == "*" {
                target / a
            } else {
                a / target
            }
            solve(monkeys, r, new_target)
        }
        }
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    text = Str.from_utf8(bytes) ?? ""
    lines = Str.split_on(text, "\n") |> List.keep_if(|l| Str.trim(l) != "")
    monkeys = List.fold(lines, Dict.empty(), |d, l| {
        (name, node) = parse_line(l)
        Dict.insert(d, name, node)
    })

    humn_stored = (Dict.get(monkeys, "humn") ?? num_node(0)).value
    part1 = evaluate(monkeys, "root", humn_stored)

    root = Dict.get(monkeys, "root") ?? num_node(0)
    left_symbolic = contains_humn(monkeys, root.left)
    part2 = if left_symbolic {
        solve(monkeys, root.left, evaluate(monkeys, root.right, 0))
    } else {
        solve(monkeys, root.right, evaluate(monkeys, root.left, 0))
    }

    _ = Stdout.line!("part1 ${I64.to_str(part1)}")
    _ = Stdout.line!("part2 ${I64.to_str(part2)}")
    Ok({})
}
