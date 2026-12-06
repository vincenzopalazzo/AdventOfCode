app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

mod_val = 33554393.U64

parse_u64 : Str -> U64
parse_u64 = |s| {
    List.fold(s.to_utf8(), 0.U64, |acc, x| if x >= 48 and x <= 57 { acc * 10 + U8.to_u64(x - 48) } else { acc })
}

numbers_in : Str -> List(U64)
numbers_in = |s| {
    acc = List.fold(s.to_utf8(), { nums: [], cur: [] }, |st, b| {
        if b >= 48 and b <= 57 {
            { nums: st.nums, cur: List.append(st.cur, b) }
        } else {
            if List.len(st.cur) > 0 { { nums: List.append(st.nums, parse_bytes(st.cur)), cur: [] } } else { st }
        }
    })
    if List.len(acc.cur) > 0 { List.append(acc.nums, parse_bytes(acc.cur)) } else { acc.nums }
}

parse_bytes : List(U8) -> U64
parse_bytes = |bs| {
    List.fold(bs, 0.U64, |acc, x| acc * 10 + U8.to_u64(x - 48))
}

powmod : U64, U64, U64 -> U64
powmod = |base, exp, m| {
    go : U64, U64, U64 -> U64
    go = |result, b, e| {
        if e == 0.U64 { result } else if e % 2 == 1.U64 {
            go((result * b) % m, (b * b) % m, e // 2)
        } else {
            go(result, (b * b) % m, e // 2)
        }
    }
    go(1.U64, base % m, exp)
}

code_at_index : U64 -> U64
code_at_index = |idx| (20151125.U64 * powmod(252533.U64, idx, mod_val)) % mod_val

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    # collect every run of digits, in order: first is the row, second is the column
    nums = numbers_in(input)
    r = List.get(nums, 0) ?? 0
    c = List.get(nums, 1) ?? 0
    diagonal = r + c - 2.U64
    index = diagonal * (diagonal + 1.U64) // 2.U64 + c - 1.U64
    value = code_at_index(index)
    _ = Stdout.line!("part1 ${value.to_str()}")
    _ = Stdout.line!("part2 0")
    Ok({})
}
