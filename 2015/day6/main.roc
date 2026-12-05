app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

# kinds: 0 = turn on, 1 = turn off, 2 = toggle

kind_of : List(U8) -> U64
kind_of = |b| {
    b1 = List.get(b, 1) ?? 117
    b6 = List.get(b, 6) ?? 110
    if b1 == 111 {
        2
    } else if b6 == 102 {
        1
    } else {
        0
    }
}

pnum_go : List(U8), U64, List(U64), U64, Bool -> List(U64)
pnum_go = |bytes, i, acc, cur, in_num| {
    if i >= List.len(bytes) {
        if in_num {
            List.append(acc, cur)
        } else {
            acc
        }
    } else {
        b = List.get(bytes, i) ?? 0
        if b >= 48 and b <= 57 {
            pnum_go(bytes, i + 1, acc, cur * 10 + U8.to_u64(b - 48), True)
        } else if in_num {
            pnum_go(bytes, i + 1, List.append(acc, cur), 0, False)
        } else {
            pnum_go(bytes, i + 1, acc, 0, False)
        }
    }
}

pnum : List(U8) -> List(U64)
pnum = |bytes| pnum_go(bytes, 0, [], 0, False)

apply_cell1 : U8, U64 -> U8
apply_cell1 = |b, k| {
    if k == 0 {
        1
    } else if k == 1 {
        0
    } else {
        1 - b
    }
}

apply_cell2 : I64, U64 -> I64
apply_cell2 = |b, k| {
    if k == 0 {
        b + 1
    } else if k == 1 {
        if b == 0 {
            0
        } else {
            b - 1
        }
    } else {
        b + 2
    }
}

build1 : List(U8), U64, U64, U64, List(U8) -> List(U8)
build1 = |row, i, x2, k, acc| {
    if i > x2 {
        acc
    } else {
        b = List.get(row, i) ?? 0
        build1(row, i + 1, x2, k, List.append(acc, apply_cell1(b, k)))
    }
}

set_range1 : List(U8), U64, U64, U64 -> List(U8)
set_range1 = |row, x1, x2, k| {
    pre = List.take_first(row, x1)
    post = List.drop_first(row, x2 + 1)
    mid = build1(row, x1, x2, k, [])
    List.concat(List.concat(pre, mid), post)
}

build2 : List(I64), U64, U64, U64, List(I64) -> List(I64)
build2 = |row, i, x2, k, acc| {
    if i > x2 {
        acc
    } else {
        b = List.get(row, i) ?? 0
        build2(row, i + 1, x2, k, List.append(acc, apply_cell2(b, k)))
    }
}

set_range2 : List(I64), U64, U64, U64 -> List(I64)
set_range2 = |row, x1, x2, k| {
    pre = List.take_first(row, x1)
    post = List.drop_first(row, x2 + 1)
    mid = build2(row, x1, x2, k, [])
    List.concat(List.concat(pre, mid), post)
}

apply_rows1 : List(List(U8)), U64, U64, U64, U64, U64 -> List(List(U8))
apply_rows1 = |rows, y, y2, x1, x2, k| {
    if y > y2 {
        rows
    } else {
        row = List.get(rows, y) ?? List.repeat(0, 1000)
        new_row = set_range1(row, x1, x2, k)
        rows2 = List.set(rows, y, new_row) ?? rows
        apply_rows1(rows2, y + 1, y2, x1, x2, k)
    }
}

apply_rows2 : List(List(I64)), U64, U64, U64, U64, U64 -> List(List(I64))
apply_rows2 = |rows, y, y2, x1, x2, k| {
    if y > y2 {
        rows
    } else {
        row = List.get(rows, y) ?? List.repeat(0, 1000)
        new_row = set_range2(row, x1, x2, k)
        rows2 = List.set(rows, y, new_row) ?? rows
        apply_rows2(rows2, y + 1, y2, x1, x2, k)
    }
}

instruction1 : List(List(U8)), Str -> List(List(U8))
instruction1 = |rows, line| {
    b = line.to_utf8()
    k = kind_of(b)
    nums = pnum(b)
    x1 = List.get(nums, 0) ?? 0
    y1 = List.get(nums, 1) ?? 0
    x2 = List.get(nums, 2) ?? 0
    y2 = List.get(nums, 3) ?? 0
    apply_rows1(rows, y1, y2, x1, x2, k)
}

instruction2 : List(List(I64)), Str -> List(List(I64))
instruction2 = |rows, line| {
    b = line.to_utf8()
    k = kind_of(b)
    nums = pnum(b)
    x1 = List.get(nums, 0) ?? 0
    y1 = List.get(nums, 1) ?? 0
    x2 = List.get(nums, 2) ?? 0
    y2 = List.get(nums, 3) ?? 0
    apply_rows2(rows, y1, y2, x1, x2, k)
}

count_lit : List(List(U8)) -> U64
count_lit = |rows| List.fold(rows, 0.U64, |acc, row| {
    List.fold(row, acc, |a, b| if b == 1 { a + 1 } else { a })
})

count_total2 : List(List(I64)) -> I64
count_total2 = |rows| List.fold(rows, 0.I64, |acc, row| {
    List.fold(row, acc, |a, b| a + b)
})

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    lines = List.keep_if(input.split_on("\n"), |l| !l.is_empty())

    grid1 = List.repeat(List.repeat(0.U8, 1000), 1000)
    done1 = List.fold(lines, grid1, instruction1)
    lit = count_lit(done1)

    grid2 = List.repeat(List.repeat(0.I64, 1000), 1000)
    done2 = List.fold(lines, grid2, instruction2)
    brightness = count_total2(done2)

    _ = Stdout.line!("part1 ${lit.to_str()}")
    _ = Stdout.line!("part2 ${brightness.to_str()}")
    Ok({})
}
