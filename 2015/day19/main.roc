app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

range_incl : U64, U64 -> List(U64)
range_incl = |lo, hi| {
    if lo > hi {
        []
    } else {
        List.concat([lo], range_incl(lo + 1, hi))
    }
}

add_unique : List(Str), Str -> List(Str)
add_unique = |lst, s| {
    if List.any(lst, |x| x == s) {
        lst
    } else {
        List.concat(lst, [s])
    }
}

candidates : List(U8), List((List(U8), List(U8))) -> List(Str)
candidates = |mol, rules| {
    n = List.len(mol)
    List.fold(rules, [], |acc, rule| {
        src = rule.0
        rep = rule.1
        k = List.len(src)
        if k == 0 or k > n {
            acc
        } else {
            List.fold(range_incl(0.U64, n - k), acc, |acc2, i| {
                if List.take_first(List.drop_first(mol, i), k) == src {
                    cand_bytes = List.concat(
                        List.concat(List.take_first(mol, i), rep),
                        List.drop_first(mol, i + k),
                    )
                    s = Str.from_utf8(cand_bytes) ?? ""
                    add_unique(acc2, s)
                } else {
                    acc2
                }
            })
        }
    })
}

tokenize : List(U8) -> List(List(U8))
tokenize = |b| tok_go(b, 0, [], [])

tok_go : List(U8), U64, List(List(U8)), List(U8) -> List(List(U8))
tok_go = |b, i, out, cur| {
    n = List.len(b)
    if i >= n {
        if List.len(cur) == 0 {
            out
        } else {
            List.append(out, cur)
        }
    } else {
        c = List.get(b, i) ?? 0
        if c >= 65 and c <= 90 {          # 'A' .. 'Z' start a new atom token
            out2 = if List.len(cur) == 0 { out } else { List.append(out, cur) }
            tok_go(b, i + 1, out2, [c])
        } else {
            tok_go(b, i + 1, out, List.append(cur, c))
        }
    }
}

collect_matches : List(List(U8)), List((List(U8), List(List(U8)))) -> List((U64, U64, List(U8)))
collect_matches = |tokens, rules| List.fold(rules, [], |acc, rule| {
    lhs = rule.0
    rhs = rule.1
    k = List.len(rhs)
    n = List.len(tokens)
    if k == 0 or k > n {
        acc
    } else {
        List.fold(range_incl(0.U64, n - k), acc, |acc2, i| {
            slice = List.take_first(List.drop_first(tokens, i), k)
            if slice == rhs {
                List.append(acc2, (i, k, lhs))
            } else {
                acc2
            }
        })
    }
})

pick_best : List((U64, U64, List(U8))) -> (Bool, U64, U64, List(U8))
pick_best = |ms| List.fold(ms, (False, 0.U64, 0.U64, []), |acc, m| {
    a_has = acc.0
    a_l = acc.1
    a_i = acc.2
    m_i = m.0
    m_l = m.1
    if !a_has or m_l > a_l or (m_l == a_l and m_i > a_i) {
        (True, m_l, m_i, m.2)          # longest match wins; ties to the rightmost position
    } else {
        acc
    }
})

part2_steps : List(List(U8)), List((List(U8), List(List(U8)))), I64 -> I64
part2_steps = |tokens, rules, steps| {
    e = Str.to_utf8("e")
    if tokens == [e] {
        steps
    } else {
        ms = collect_matches(tokens, rules)
        best = pick_best(ms)
        if !best.0 {
            steps
        } else {
            l = best.1
            i = best.2
            lhs = best.3
            new_tokens = List.concat(
                List.concat(List.take_first(tokens, i), [lhs]),
                List.drop_first(tokens, i + l),
            )
            part2_steps(new_tokens, rules, steps + 1)
        }
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    lines = List.keep_if(input.split_on("\n"), |l| !Str.is_empty(Str.trim(l)))
    nlines = List.len(lines)
    rules_lines = List.take_first(lines, nlines - 1)
    mol_line = List.get(lines, nlines - 1) ?? ""
    mol = Str.to_utf8(Str.trim(mol_line))

    rules = List.map(rules_lines, |l| {
        parts = Str.split_on(l, " => ")
        src = List.get(parts, 0) ?? ""
        rep = List.get(parts, 1) ?? ""
        (Str.to_utf8(Str.trim(src)), Str.to_utf8(Str.trim(rep)))
    })
    p2_rules = List.map(rules, |r| (r.0, tokenize(r.1)))

    found = candidates(mol, rules)
    _ = Stdout.line!("part1 ${List.len(found).to_str()}")

    steps2 = part2_steps(tokenize(mol), p2_rules, 0)
    _ = Stdout.line!("part2 ${steps2.to_str()}")
    Ok({})
}
