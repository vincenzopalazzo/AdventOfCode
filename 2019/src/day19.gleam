// 2019 Day 19: Tractor Beam

import gleam/io
import gleam/int
import gleam/list
import gleam/string
import util
import intcode

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day19.in"
  }
  let text = util.read_text(path) |> string.trim
  let mem_list =
    string.split(text, ",")
    |> list.filter_map(int.parse)

  let prog = intcode.from_list(mem_list)
  let affected = fn(x: Int, y: Int) -> Bool {
    let out = intcode.run(prog, [x, y])
    case list.first(out.output) {
      Ok(1) -> True
      _ -> False
    }
  }

  let count =
    util.range(0, 49)
    |> list.map(fn(x) {
      util.range(0, 49)
      |> list.map(fn(y) {
        case affected(x, y) {
          True -> 1
          False -> 0
        }
      })
      |> list.fold(0, int.add)
    })
    |> list.fold(0, int.add)
  io.println("part1: " <> int.to_string(count))

  // Part 2: find the first (smallest Y) row where a 100x100 square fits
  // entirely in the beam. For a convex beam, top-left (x, y) fits iff
  // bottom-left (x, y + 99) and top-right (x + 99, y) are both affected.
  // Start at y = 100 so every row has a non-empty beam (rows near 0 can be empty).
  let answer = find_square(affected, 100, 0)
  io.println("part2: " <> int.to_string(answer))
}

fn row_first(affected: fn(Int, Int) -> Bool, x: Int, row: Int) -> Int {
  case affected(x, row) {
    True -> x
    False -> row_first(affected, x + 1, row)
  }
}

fn find_square(
  affected: fn(Int, Int) -> Bool,
  y: Int,
  left_cursor: Int,
) -> Int {
  let x_left = row_first(affected, left_cursor, y + 99)
  case affected(x_left + 99, y) {
    True -> x_left * 10000 + y
    False -> find_square(affected, y + 1, x_left)
  }
}

