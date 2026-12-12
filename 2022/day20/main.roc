app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

Item : { v: I64, id: U64 }

u64_to_i64 : U64 -> I64
u64_to_i64 = |x| I64.from_str(U64.to_str(x)) ?? 0

i64_to_u64 : I64 -> U64
i64_to_u64 = |x| U64.from_str(I64.to_str(x)) ?? 0

i64_mod : I64, I64 -> I64
i64_mod = |a, m| {
    r = a % m
    if r < 0 { r + m } else { r }
}

range_ : U64, U64, List(U64) -> List(U64)
range_ = |i, n, acc| if i >= n { acc } else { range_(i + 1, n, List.append(acc, i)) }

parse_i64s : Str -> List(I64)
parse_i64s = |text| {
    lines = Str.split_on(text, "\n") |> List.keep_if(|l| l != "")
    List.map(lines, |l| I64.from_str(Str.trim(l)) ?? 0)
}

build : List(I64) -> List(Item)
build = |nums| List.map(range_(0, List.len(nums), []), |i| { v: List.get(nums, i) ?? 0, id: i })

remove_at : List(Item), U64 -> List(Item)
remove_at = |items, idx| {
    before = List.take_first(items, idx)
    after = List.drop_first(items, idx + 1)
    List.concat(before, after)
}

insert_at : List(Item), U64, Item -> List(Item)
insert_at = |items, idx, item| {
    before = List.take_first(items, idx)
    after = List.drop_first(items, idx)
    List.concat(List.concat(before, [item]), after)
}

find_pos : List(Item), U64 -> U64
find_pos = |items, id| {
    List.fold(range_(0, List.len(items), []), 0.U64, |acc, i| {
        if (List.get(items, i) ?? { v: 0, id: 999999999 }).id == id { i } else { acc }
    })
}

mix : List(Item), U64 -> List(Item)
mix = |items, count| {
    List.fold(range_(0, count, []), items, |acc, i| {
        pos = find_pos(acc, i)
        item = List.get(acc, pos) ?? { v: 0, id: 0 }
        rest = remove_at(acc, pos)
        m = List.len(rest)
        new_pos = i64_mod(u64_to_i64(pos) + item.v, u64_to_i64(m))
        insert_at(rest, i64_to_u64(new_pos), item)
    })
}

find_zero : List(Item) -> U64
find_zero = |items| {
    List.fold(range_(0, List.len(items), []), 0.U64, |acc, i| {
        if (List.get(items, i) ?? { v: 1, id: 0 }).v == 0 { i } else { acc }
    })
}

zero_sum : List(Item) -> I64
zero_sum = |items| {
    n = List.len(items)
    m = u64_to_i64(n)
    z = u64_to_i64(find_zero(items))
    List.fold([1000, 2000, 3000], 0, |acc, off| {
        idx = i64_mod(z + u64_to_i64(off), m)
        acc + (List.get(items, i64_to_u64(idx)) ?? { v: 0, id: 0 }).v
    })
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    text = Str.from_utf8(bytes) ?? ""
    nums = parse_i64s(text)
    n = List.len(nums)

    part1 = zero_sum(mix(build(nums), n))

    keyed = List.map(nums, |v| v * 811589153)
    p2 = List.fold(range_(0, 10, []), build(keyed), |acc, _round| mix(acc, n))
    part2 = zero_sum(p2)

    _ = Stdout.line!("part1 ${I64.to_str(part1)}")
    _ = Stdout.line!("part2 ${I64.to_str(part2)}")
    Ok({})
}
