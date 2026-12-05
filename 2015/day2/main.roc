app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

box_paper : I64, I64, I64 -> I64
box_paper = |l, w, h| {
    lw = l * w
    wh = w * h
    hl = h * l
    slack = List.min([lw, wh, hl]) ?? 0
    2 * (lw + wh + hl) + slack
}

box_ribbon : I64, I64, I64 -> I64
box_ribbon = |l, w, h| {
    a = List.min([l, w, h]) ?? 0
    c = List.max([l, w, h]) ?? 0
    b = l + w + h - a - c
    2 * (a + b) + l * w * h
}

parse_dims : Str -> (I64, I64, I64)
parse_dims = |line| {
    parts = Str.split_on(line, "x")
    l = I64.from_str(List.get(parts, 0) ?? "0") ?? 0
    w = I64.from_str(List.get(parts, 1) ?? "0") ?? 0
    h = I64.from_str(List.get(parts, 2) ?? "0") ?? 0
    (l, w, h)
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    str = Str.from_utf8(bytes) ?? ""
    lines = Str.split_on(str, "\n")
    (paper, ribbon) = List.fold(lines, (0.I64, 0.I64), |acc, line| {
        (acc_paper, acc_ribbon) = acc
        if line == "" {
            acc
        } else {
            (l, w, h) = parse_dims(line)
            (acc_paper + box_paper(l, w, h), acc_ribbon + box_ribbon(l, w, h))
        }
    })
    _ = Stdout.line!("part1 ${paper.to_str()}")
    _ = Stdout.line!("part2 ${ribbon.to_str()}")
    Ok({})
}
