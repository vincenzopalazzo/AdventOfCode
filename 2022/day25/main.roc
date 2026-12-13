app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

i64_to_u8 : I64 -> U8
i64_to_u8 = |x| U8.from_str(I64.to_str(x)) ?? 0

u64_to_i64 : U64 -> I64
u64_to_i64 = |x| I64.from_str(U64.to_str(x)) ?? 0

mod_pos : I64, I64 -> I64
mod_pos = |a, m| {
    r = a % m
    if r < 0 { r + m } else { r }
}

snafu_to_dec : List(U8) -> I64
snafu_to_dec = |line| List.fold(line, 0, |acc, ch| {
    dv = if ch == 50 { 2 } else if ch == 49 { 1 } else if ch == 45 { -1 } else if ch == 61 { -2 } else { 0 }
    acc * 5 + dv
})

char_for : I64 -> U8
char_for = |d| {
    if d == 2 { 50 } else if d == 1 { 49 } else if d == 0 { 48 } else if d == -1 { 45 } else { 61 }
}

dec_helper : I64, List(U8) -> List(U8)
dec_helper = |m, acc| {
    if m == 0 {
        acc
    } else {
        r = mod_pos(m, 5)
        if r > 2 {
            digit = r - 5
            dec_helper((m - digit) / 5, List.prepend(acc, char_for(digit)))
        } else {
            dec_helper((m - r) / 5, List.prepend(acc, char_for(r)))
        }
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    text = Str.from_utf8(bytes) ?? ""
    all_lines = Str.split_on(text, "\n")
    total = List.fold(all_lines, 0, |acc, line| {
        trimmed = Str.trim(line)
        if trimmed == "" {
            acc
        } else {
            acc + snafu_to_dec(Str.to_utf8(trimmed))
        }
    })
    answer = dec_helper(total, [])
    _ = Stdout.line!("${Str.from_utf8(answer) ?? ""}")
    Ok({})
}
