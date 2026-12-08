app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

sort_desc : List(I64) -> List(I64)
sort_desc = |xs| {
    List.fold(xs, [], |sorted, w| {
        prefix = List.keep_if(sorted, |x| x >= w)
        suffix = List.keep_if(sorted, |x| x < w)
        List.concat(prefix, List.prepend(suffix, w))
    })
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    str = Str.from_utf8(bytes) ?? ""
    groups = Str.split_on(str, "\n\n")
    totals = List.map(groups, |group| {
        nums = List.keep_if(Str.split_on(group, "\n"), |line| line != "")
        List.sum(List.map(nums, |line| I64.from_str(line) ?? 0))
    })
    sorted = sort_desc(totals)
    first = List.get(sorted, 0) ?? 0
    top3 = List.sum(List.map(List.take_first(sorted, 3), |n| n))
    _ = Stdout.line!("part1 ${first.to_str()}")
    _ = Stdout.line!("part2 ${top3.to_str()}")
    Ok({})
}
