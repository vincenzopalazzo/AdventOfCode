app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

is_vowel : U8 -> Bool
is_vowel = |b| b == 'a' or b == 'e' or b == 'i' or b == 'o' or b == 'u'

count_vowels : List(U8) -> U64
count_vowels = |bytes| List.len(List.keep_if(bytes, is_vowel))

has_double : List(U8), U64 -> Bool
has_double = |bytes, i| {
    if i >= List.len(bytes) - 1 {
        False
    } else if List.get(bytes, i) == List.get(bytes, i + 1) {
        True
    } else {
        has_double(bytes, i + 1)
    }
}

nice_part1 : Str -> Bool
nice_part1 = |line| {
    bytes = line.to_utf8()
    count_vowels(bytes) >= 3 and has_double(bytes, 0)
        and !Str.contains(line, "ab")
        and !Str.contains(line, "cd")
        and !Str.contains(line, "pq")
        and !Str.contains(line, "xy")
}

pair_twice : List(U8), U64 -> Bool
pair_twice = |bytes, i| {
    if i >= List.len(bytes) - 1 {
        False
    } else {
        b0 = List.get(bytes, i) ?? 0
        b1 = List.get(bytes, i + 1) ?? 1
        found = find_pair(bytes, i + 2, b0, b1)
        if found {
            True
        } else {
            pair_twice(bytes, i + 1)
        }
    }
}

find_pair : List(U8), U64, U8, U8 -> Bool
find_pair = |bytes, i, b0, b1| {
    if i >= List.len(bytes) - 1 {
        False
    } else if (List.get(bytes, i) ?? 0) == b0 and (List.get(bytes, i + 1) ?? 1) == b1 {
        True
    } else {
        find_pair(bytes, i + 1, b0, b1)
    }
}

spaced_repeat : List(U8), U64 -> Bool
spaced_repeat = |bytes, i| {
    if i >= List.len(bytes) - 2 {
        False
    } else if List.get(bytes, i) == List.get(bytes, i + 2) {
        True
    } else {
        spaced_repeat(bytes, i + 1)
    }
}

nice_part2 : Str -> Bool
nice_part2 = |line| {
    bytes = line.to_utf8()
    pair_twice(bytes, 0) and spaced_repeat(bytes, 0)
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(bytes) ?? ""
    lines = input.split_on("\n")
    content = List.keep_if(lines, |l| !l.is_empty())
    p1 = List.len(List.keep_if(content, nice_part1))
    p2 = List.len(List.keep_if(content, nice_part2))
    _ = Stdout.line!("part1 ${p1.to_str()}")
    _ = Stdout.line!("part2 ${p2.to_str()}")
    Ok({})
}
