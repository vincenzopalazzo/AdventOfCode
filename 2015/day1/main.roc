app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    (floor, pos) = List.fold_with_index(bytes, (0.I64, 0.U64), |step, byte, index| {
        (step_floor, step_pos) = step
        next_floor = if byte == 40 {
            step_floor + 1
        } else if byte == 41 {
            step_floor - 1
        } else {
            step_floor
        }
        next_pos = if step_pos == 0 and next_floor == -1 {
            index + 1
        } else {
            step_pos
        }
        (next_floor, next_pos)
    })
    _ = Stdout.line!("part1 ${floor.to_str()}")
    _ = Stdout.line!("part2 ${pos.to_str()}")
    Ok({})
}
