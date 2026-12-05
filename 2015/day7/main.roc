app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

is_digit : U8 -> Bool
is_digit = |b| b >= 48 and b <= 57

parse_num : Str -> U64
parse_num = |s| {
    b = s.to_utf8()
    List.fold(b, 0.U64, |acc, x| if is_digit(x) { acc * 10 + U8.to_u64(x - 48) } else { acc })
}

is_digits : Str -> Bool
is_digits = |s| {
    b = s.to_utf8()
    if List.len(b) == 0 {
        False
    } else {
        List.all(b, is_digit)
    }
}

# evaluate everything; optional override (wire -> value) applied up front
solve : List(Str), Dict(Str, U64) -> Dict(Str, U64)
solve = |lines, overrides| {
    done = solve_go(lines, overrides, 0)
    done
}

solve_go : List(Str), Dict(Str, U64), U64 -> Dict(Str, U64)
solve_go = |lines, known, iter| {
    step = pass(lines, known)
    if Dict.len(step) == Dict.len(known) {
        known
    } else if iter > 5000 {
        known
    } else {
        solve_go(lines, step, iter + 1)
    }
}

# one relaxation pass
pass : List(Str), Dict(Str, U64) -> Dict(Str, U64)
pass = |lines, known| List.fold(lines, known, |acc, line| try_rule(line, acc))

try_rule : Str, Dict(Str, U64) -> Dict(Str, U64)
try_rule = |line, known| {
    parts = Str.split_on(line, " -> ")
    out = List.get(parts, 1) ?? "?"
    if Dict.contains(known, out) {
        known
    } else {
        lefts = Str.split_on(List.get(parts, 0) ?? "", " ")
        apply_rule(lefts, out, known)
    }
}

operand : Str, Dict(Str, U64) -> Try(U64, [KeyNotFound])
operand = |t, known| {
    if is_digits(t) {
        Ok(parse_num(t))
    } else {
        Dict.get(known, t)
    }
}

pow2 : U64 -> U64
pow2 = |n| List.fold(List.repeat(2.U64, n), 1.U64, |acc, x| acc * x)

apply_rule : List(Str), Str, Dict(Str, U64) -> Dict(Str, U64)
apply_rule = |lefts, out, known| {
    t0 = List.get(lefts, 0) ?? ""
    t1 = List.get(lefts, 1) ?? ""
    t2 = List.get(lefts, 2) ?? ""
    if List.len(lefts) == 1 {
        v = operand(t0, known) ?? 0
        if is_digits(t0) or Dict.contains(known, t0) {
            Dict.insert(known, out, v)
        } else {
            known
        }
    } else if t0 == "NOT" {
        v = operand(t1, known) ?? 0
        ok = is_digits(t1) or Dict.contains(known, t1)
        if ok {
            Dict.insert(known, out, v.bitwise_not().bitwise_and(65535))
        } else {
            known
        }
    } else {
        a = operand(t0, known) ?? 0
        b = operand(t2, known) ?? 0
        oka = is_digits(t0) or Dict.contains(known, t0)
        okb = is_digits(t2) or Dict.contains(known, t2)
        if !oka or !okb {
            known
        } else {
            v = if t1 == "AND" {
                a.bitwise_and(b)
            } else if t1 == "OR" {
                a.bitwise_or(b)
            } else if t1 == "LSHIFT" {
                (a * pow2(b)).bitwise_and(65535)
            } else if t1 == "RSHIFT" {
                a / pow2(b)
            } else if t1 == "XOR" {
                a.bitwise_xor(b)
            } else {
                0
            }
            Dict.insert(known, out, v)
        }
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    lines = List.keep_if(input.split_on("\n"), |l| !l.is_empty())

    solved1 = solve(lines, Dict.empty())
    a1 = Dict.get(solved1, "a") ?? 0

    overridden = Dict.insert(Dict.empty(), "b", a1)
    solved2 = solve(lines, overridden)
    a2 = Dict.get(solved2, "a") ?? 0

    _ = Stdout.line!("part1 ${a1.to_str()}")
    _ = Stdout.line!("part2 ${a2.to_str()}")
    Ok({})
}
