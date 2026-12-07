import gleam/io
import gleam/list
import gleam/int
import gleam/string
import util
import intcode

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day5.in"
  }
  let text = util.read_text(path) |> string.trim
  let program =
    text
    |> string.split(",")
    |> list.filter_map(int.parse)
  let run_with = fn(input: Int) -> List(Int) {
    intcode.run(intcode.from_list(program), [input]).output
  }
  let out1 = run_with(1)
  io.println("part1: " <> int.to_string(last(out1)))
  let out2 = run_with(5)
  io.println("part2: " <> int.to_string(last(out2)))
}

fn last(xs: List(Int)) -> Int {
  case xs {
    [] -> 0
    [x] -> x
    [_, ..rest] -> last(rest)
  }
}
