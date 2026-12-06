app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

parse_u64 : Str -> U64
parse_u64 = |s| {
    List.fold(s.to_utf8(), 0.U64, |acc, x| if x >= 48 and x <= 57 { acc * 10 + U8.to_u64(x - 48) } else { acc })
}

insort_insert : List(U64), U64 -> List(U64)
insort_insert = |sorted, w| {
    prefix = List.keep_if(sorted, |x| x >= w)
    suffix = List.keep_if(sorted, |x| x < w)
    List.concat(List.concat(prefix, [w]), suffix)
}

sort_desc : List(U64) -> List(U64)
sort_desc = |ws| List.fold(ws, [], |acc, w| insort_insert(acc, w))

list_sum : List(U64) -> U64
list_sum = |xs| List.fold(xs, 0.U64, |acc, x| acc + x)

contains_subset_sum : List(U64), U64 -> Bool
contains_subset_sum = |items, target| {
    go : U64, U64 -> Bool
    go = |i, t| {
        if t == 0 { True } else if i >= List.len(items) { False } else {
            x = List.get(items, i) ?? 0
            (x <= t and go(i + 1, t - x)) or go(i + 1, t)
        }
    }
    go(0, target)
}

remove_vals : List(U64), List(U64) -> List(U64)
remove_vals = |items, vals| List.keep_if(items, |x| !List.contains(vals, x))

exists_partition : List(U64), U64, U64 -> Bool
exists_partition = |items, target, parts| {
    if parts == 0 { List.len(items) == 0 } else if parts == 1 {
        list_sum(items) == target
    } else if parts == 2 {
        contains_subset_sum(items, target)
    } else {
        go : U64, U64, List(U64) -> Bool
        go = |i, acc, taken| {
            if acc == target {
                rem = remove_vals(items, taken)
                exists_partition(rem, target, parts - 1)
            } else if i >= List.len(items) { False } else {
                x = List.get(items, i) ?? 0
                if x <= target - acc and go(i + 1, acc + x, List.append(taken, x)) { True } else { go(i + 1, acc, taken) }
            }
        }
        go(0, 0.U64, [])
    }
}

# best = { count: smallest package count found, qe: min quantum entanglement }
dfs : U64, U64, U64, U64, List(U64), { count: U64, qe: U64 }, List(U64), U64, U64 -> { count: U64, qe: U64 }
dfs = |i, count, qe, acc, taken, best, ws, target, parts| {
    if count > best.count { best } else if acc > target { best } else if acc == target {
        rem = remove_vals(ws, taken)
        if exists_partition(rem, target, parts - 1) {
            if count < best.count or (count == best.count and qe < best.qe) { { count, qe } } else { best }
        } else {
            best
        }
    } else if i >= List.len(ws) { best } else {
        x = List.get(ws, i) ?? 0
        b1 = if x <= target - acc {
            dfs(i + 1, count + 1, qe * x, acc + x, List.append(taken, x), best, ws, target, parts)
        } else { best }
        dfs(i + 1, count, qe, acc, taken, b1, ws, target, parts)
    }
}

best_for : List(U64), U64, U64 -> { count: U64, qe: U64 }
best_for = |ws, target, parts| {
    big = 1000000000000.U64
    dfs(0.U64, 0.U64, 1.U64, 0.U64, [], { count: big, qe: big }, ws, target, parts)
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    ws = List.keep_if(input.split_on("\n"), |l| !Str.trim(l).is_empty())
    |> List.map(|l| parse_u64(Str.trim(l)))
    |> sort_desc
    total = list_sum(ws)
    p1 = best_for(ws, total // 3, 3.U64)
    p2 = best_for(ws, total // 4, 4.U64)
    _ = Stdout.line!("part1 ${p1.qe.to_str()}")
    _ = Stdout.line!("part2 ${p2.qe.to_str()}")
    Ok({})
}
