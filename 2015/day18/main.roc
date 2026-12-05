app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

steps : I64
steps = 100

range_incl : U64, U64 -> List(U64)
range_incl = |lo, hi| {
    if lo > hi {
        []
    } else {
        List.concat([lo], range_incl(lo + 1, hi))
    }
}

cell : List(List(I64)), U64, U64 -> I64
cell = |grid, r, c| {
    rows = List.len(grid)
    if r >= rows {
        0
    } else {
        row = List.get(grid, r) ?? []
        if c >= List.len(row) {
            0
        } else {
            List.get(row, c) ?? 0
        }
    }
}

step : List(List(I64)) -> List(List(I64))
step = |grid| {
    rows = List.len(grid)
    List.map(range_incl(0.U64, rows - 1), |r| {
        row = List.get(grid, r) ?? []
        cols = List.len(row)
        ri_lo = if r > 0 { r - 1 } else { 0 }
        ri_hi = if r + 1 < rows { r + 1 } else { r }
        List.map(range_incl(0.U64, cols - 1), |c| {
            cj_lo = if c > 0 { c - 1 } else { 0 }
            cj_hi = if c + 1 < cols { c + 1 } else { c }
            n = List.fold(range_incl(ri_lo, ri_hi), 0, |acc1, rp| {
                List.fold(range_incl(cj_lo, cj_hi), acc1, |acc2, cp| {
                    if rp == r and cp == c {
                        acc2
                    } else {
                        acc2 + cell(grid, rp, cp)
                    }
                })
            })
            cur = cell(grid, r, c)
            if cur == 1 {
                if n == 2 or n == 3 { 1 } else { 0 }
            } else {
                if n == 3 { 1 } else { 0 }
            }
        })
    })
}

force_corners : List(List(I64)) -> List(List(I64))
force_corners = |grid| {
    rows = List.len(grid)
    cols = List.len(List.get(grid, 0) ?? [])
    List.map(range_incl(0.U64, rows - 1), |r| {
        row = List.get(grid, r) ?? []
        if r == 0 or r == rows - 1 {
            List.map(range_incl(0.U64, cols - 1), |c| {
                if c == 0 or c == cols - 1 {
                    1
                } else {
                    List.get(row, c) ?? 0
                }
            })
        } else {
            row
        }
    })
}

count_on : List(List(I64)) -> I64
count_on = |grid| {
    List.fold(grid, 0, |acc, row| {
        acc + List.fold(row, 0, |a, v| a + v)
    })
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    lines = List.keep_if(input.split_on("\n"), |l| !l.is_empty())
    grid = List.map(lines, |l| {
        List.map(Str.to_utf8(l), |b| if b == 35 { 1 } else { 0 })
    })

    final1 = List.fold(build_range(steps, []), grid, |g, _| step(g))
    gridc = force_corners(grid)
    final2 = List.fold(build_range(steps, []), gridc, |g, _| force_corners(step(g)))
    _ = Stdout.line!("part1 ${count_on(final1).to_str()}")
    _ = Stdout.line!("part2 ${count_on(final2).to_str()}")
    Ok({})
}

build_range : I64, List(I64) -> List(I64)
build_range = |i, acc| {
    if i <= 0 {
        acc
    } else {
        build_range(i - 1, List.concat([0], acc))
    }
}
