app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

all_left : List(List(U8)), U64, U64, U8 -> Bool
all_left = |g, r, c, h| {
    if c == 0 {
        True
    } else if (List.get(List.get(g, r) ?? [], c - 1) ?? 255) < h {
        all_left(g, r, c - 1, h)
    } else {
        False
    }
}

all_right : List(List(U8)), U64, U64, U8, U64 -> Bool
all_right = |g, r, c, h, cols| {
    if c + 1 == cols {
        True
    } else if (List.get(List.get(g, r) ?? [], c + 1) ?? 255) < h {
        all_right(g, r, c + 1, h, cols)
    } else {
        False
    }
}

all_up : List(List(U8)), U64, U64, U8 -> Bool
all_up = |g, r, c, h| {
    if r == 0 {
        True
    } else if (List.get(List.get(g, r - 1) ?? [], c) ?? 255) < h {
        all_up(g, r - 1, c, h)
    } else {
        False
    }
}

all_down : List(List(U8)), U64, U64, U8, U64 -> Bool
all_down = |g, r, c, h, rows| {
    if r + 1 == rows {
        True
    } else if (List.get(List.get(g, r + 1) ?? [], c) ?? 255) < h {
        all_down(g, r + 1, c, h, rows)
    } else {
        False
    }
}

view_left : List(List(U8)), U64, U64, U8 -> U64
view_left = |g, r, c, h| {
    if c == 0 {
        0
    } else if (List.get(List.get(g, r) ?? [], c - 1) ?? 255) >= h {
        1
    } else {
        1 + view_left(g, r, c - 1, h)
    }
}

view_right : List(List(U8)), U64, U64, U8, U64 -> U64
view_right = |g, r, c, h, cols| {
    if c + 1 == cols {
        0
    } else if (List.get(List.get(g, r) ?? [], c + 1) ?? 255) >= h {
        1
    } else {
        1 + view_right(g, r, c + 1, h, cols)
    }
}

view_up : List(List(U8)), U64, U64, U8 -> U64
view_up = |g, r, c, h| {
    if r == 0 {
        0
    } else if (List.get(List.get(g, r - 1) ?? [], c) ?? 255) >= h {
        1
    } else {
        1 + view_up(g, r - 1, c, h)
    }
}

view_down : List(List(U8)), U64, U64, U8, U64 -> U64
view_down = |g, r, c, h, rows| {
    if r + 1 == rows {
        0
    } else if (List.get(List.get(g, r + 1) ?? [], c) ?? 255) >= h {
        1
    } else {
        1 + view_down(g, r + 1, c, h, rows)
    }
}

scan_row : List(List(U8)), U64, U64, U64, U64, U64, U64 -> {vis: U64, best: U64}
scan_row = |g, r, c, cols, rows, vis, best| {
    if c == cols {
        { vis: vis, best: best }
    } else {
        h = List.get(List.get(g, r) ?? [], c) ?? 0
        edge = r == 0 or r + 1 == rows or c == 0 or c + 1 == cols
        visible = edge or all_left(g, r, c, h) or all_right(g, r, c, h, cols) or all_up(g, r, c, h) or all_down(g, r, c, h, rows)
        vis2 = if visible { vis + 1 } else { vis }
        score = view_left(g, r, c, h) * view_right(g, r, c, h, cols) * view_up(g, r, c, h) * view_down(g, r, c, h, rows)
        best2 = if score > best { score } else { best }
        scan_row(g, r, c + 1, cols, rows, vis2, best2)
    }
}

scan_rows : List(List(U8)), U64, U64, U64, U64, U64 -> {vis: U64, best: U64}
scan_rows = |g, r, rows, cols, vis, best| {
    if r == rows {
        { vis: vis, best: best }
    } else {
        res = scan_row(g, r, 0, cols, rows, vis, best)
        scan_rows(g, r + 1, rows, cols, res.vis, res.best)
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    lines = Str.split_on(Str.from_utf8(bytes) ?? "", "\n") |> List.keep_if(|l| l != "")
    grid = List.map(lines, |l| List.map(Str.to_utf8(l), |x| x - 48))
    rows = List.len(grid)
    cols = List.len(List.get(grid, 0) ?? [])
    res = scan_rows(grid, 0, rows, cols, 0, 0)
    _ = Stdout.line!("part1 ${U64.to_str(res.vis)}")
    _ = Stdout.line!("part2 ${U64.to_str(res.best)}")
    Ok({})
}
