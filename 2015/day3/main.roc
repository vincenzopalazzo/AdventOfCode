app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

move : U8, I64, I64 -> (I64, I64)
move = |byte, x, y| {
    if byte == 94 {
        (x, y + 1)
    } else if byte == 118 {
        (x, y - 1)
    } else if byte == 62 {
        (x + 1, y)
    } else if byte == 60 {
        (x - 1, y)
    } else {
        (x, y)
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []

    solo = List.fold(bytes, (Set.single((0.I64, 0.I64)), 0.I64, 0.I64), |acc, byte| {
        (set, x, y) = acc
        (nx, ny) = move(byte, x, y)
        (Set.insert(set, (nx, ny)), nx, ny)
    })

    pair = List.fold_with_index(bytes, (Set.single((0.I64, 0.I64)), 0.I64, 0.I64, 0.I64, 0.I64), |acc, byte, i| {
        (set, santa_x, santa_y, robo_x, robo_y) = acc
        if i % 2 == 0 {
            (nx, ny) = move(byte, santa_x, santa_y)
            (Set.insert(set, (nx, ny)), nx, ny, robo_x, robo_y)
        } else {
            (nx, ny) = move(byte, robo_x, robo_y)
            (Set.insert(set, (nx, ny)), santa_x, santa_y, nx, ny)
        }
    })

    houses_solo = solo.0
    houses_pair = pair.0

    _ = Stdout.line!("part1 ${Set.len(houses_solo).to_str()}")
    _ = Stdout.line!("part2 ${Set.len(houses_pair).to_str()}")
    Ok({})
}
