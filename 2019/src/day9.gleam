import gleam/io
import gleam/list
import gleam/int
import gleam/string
import util
import intcode

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day9.in"
  }
  let text = util.read_text(path) |> string.trim
  let program =
    string.split(text, ",")
    |> list.filter_map(int.parse)

  let part1 = run_single(program, 1)
  let part2 = run_single(program, 2)

  io.println("part1: " <> int.to_string(part1))
  io.println("part2: " <> int.to_string(part2))
}

fn run_single(program: List(Int), input: Int) -> Int {
  let out = intcode.run(intcode.from_list(program), [input]).output
  case out {
    [x] -> x
    [..] -> list.last(out) |> fn(r) { case r { Ok(v) -> v Error(_) -> 0 } }
    [] -> 0
  }
}
