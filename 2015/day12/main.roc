app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

JsonVal := [Arr(List(JsonVal)), Obj(List((Str, JsonVal))), Num(I64), Str(Str), Bool(Bool), Null]

is_ws : U8 -> Bool
is_ws = |b| b == 32 or b == 9 or b == 10 or b == 13

skip_ws : List(U8), U64 -> U64
skip_ws = |b, i| {
    if i < List.len(b) and is_ws(List.get(b, i) ?? 0) {
        skip_ws(b, i + 1)
    } else {
        i
    }
}


parse_string : List(U8), U64 -> (Str, U64)
parse_string = |b, i| {
    # i is index of the opening quote
    go_str(b, i + 1, [])
}

go_str : List(U8), U64, List(U8) -> (Str, U64)
go_str = |b, i, acc| {
    c = List.get(b, i) ?? 0
    if c == 34 {
        (Str.from_utf8(acc) ?? "", i + 1)
    } else if c == 92 {
        n = List.get(b, i + 1) ?? 0
        if n == 117 {
            # \uXXXX — skip 4 hex digits, keep a placeholder byte
            go_str(b, i + 6, List.append(acc, 63))
        } else {
            unescaped = match n {
                34 => 34
                92 => 92
                47 => 47
                98 => 8
                102 => 12
                110 => 10
                114 => 13
                116 => 9
                _ => 63
            }
            go_str(b, i + 2, List.append(acc, unescaped))
        }
    } else {
        go_str(b, i + 1, List.append(acc, c))
    }
}

parse_number : List(U8), U64 -> (I64, U64)
parse_number = |b, i| {
    negative = List.get(b, i) ?? 0 == 45
    start = if negative { i + 1 } else { i }
    (end, _toks) = scan_num_end(b, start)
    token = List.drop_first(List.take_first(b, end), if negative { i } else { start })
    (I64.from_str(Str.from_utf8(token) ?? "0") ?? 0, end)
}

scan_num_end : List(U8), U64 -> (U64, List(U8))
scan_num_end = |b, i| {
    if i < List.len(b) and is_digit(List.get(b, i) ?? 0) {
        scan_num_end(b, i + 1)
    } else {
        (i, [])
    }
}

is_digit : U8 -> Bool
is_digit = |b| b >= 48 and b <= 57

parse_value : List(U8), U64 -> (JsonVal, U64)
parse_value = |b, i0| {
    i = skip_ws(b, i0)
    c = List.get(b, i) ?? 0
    if c == 123 {
        parse_object(b, i)
    } else if c == 91 {
        parse_array(b, i)
    } else if c == 34 {
        (s, e) = parse_string(b, i)
        (Str(s), e)
    } else if c == 45 or is_digit(c) {
        (n, e) = parse_number(b, i)
        (Num(n), e)
    } else if c == 116 {
        (Bool(True), i + 4)
    } else if c == 102 {
        (Bool(False), i + 5)
    } else {
        (Null, i + 4)
    }
}

parse_array : List(U8), U64 -> (JsonVal, U64)
parse_array = |b, i| {
    go_array(b, i + 1, [])
}

go_array : List(U8), U64, List(JsonVal) -> (JsonVal, U64)
go_array = |b, i0, acc| {
    i = skip_ws(b, i0)
    c = List.get(b, i) ?? 0
    if c == 93 {
        (Arr(acc), i + 1)
    } else {
        (v, e) = parse_value(b, i)
        i2 = skip_ws(b, e)
        c2 = List.get(b, i2) ?? 0
        if c2 == 44 {
            go_array(b, i2 + 1, List.append(acc, v))
        } else {
            # c2 == ']'
            (Arr(List.append(acc, v)), i2 + 1)
        }
    }
}

parse_object : List(U8), U64 -> (JsonVal, U64)
parse_object = |b, i| {
    go_object(b, i + 1, [])
}

go_object : List(U8), U64, List((Str, JsonVal)) -> (JsonVal, U64)
go_object = |b, i0, acc| {
    i = skip_ws(b, i0)
    c = List.get(b, i) ?? 0
    if c == 125 {
        (Obj(acc), i + 1)
    } else {
        (k, e1) = parse_string(b, i)
        i2 = skip_ws(b, e1)
        # skip ':'
        i3 = skip_ws(b, i2 + 1)
        (v, e2) = parse_value(b, i3)
        i4 = skip_ws(b, e2)
        c4 = List.get(b, i4) ?? 0
        if c4 == 44 {
            go_object(b, i4 + 1, List.append(acc, (k, v)))
        } else {
            # '}'
            (Obj(List.append(acc, (k, v))), i4 + 1)
        }
    }
}

sum_val : JsonVal -> I64
sum_val = |v| {
    match v {
        Num(n) => n
        Arr(xs) => List.fold(xs, 0.I64, |acc, x| acc + sum_val(x))
        Obj(pairs) => {
            if List.fold(pairs, False, |acc, (_, vv)| acc or is_red(vv)) {
                0.I64
            } else {
                List.fold(pairs, 0.I64, |acc, (_, vv)| acc + sum_val(vv))
            }
        }
        _ => 0.I64
    }
}

is_red : JsonVal -> Bool
is_red = |v| {
    match v {
        Str(s) => s == "red"
        _ => False
    }
}

sum_all : JsonVal -> I64
sum_all = |v| {
    match v {
        Num(n) => n
        Arr(xs) => List.fold(xs, 0.I64, |acc, x| acc + sum_all(x))
        Obj(pairs) => List.fold(pairs, 0.I64, |acc, (_, vv)| acc + sum_all(vv))
        _ => 0.I64
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    (doc, _) = parse_value(raw, 0)
    p1 = sum_all(doc)
    p2 = sum_val(doc)
    _ = Stdout.line!("part1 ${p1.to_str()}")
    _ = Stdout.line!("part2 ${p2.to_str()}")
    Ok({})
}
