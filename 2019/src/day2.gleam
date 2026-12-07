import gleam/io
import gleam/list
import gleam/int
import gleam/string
import util
import intcode

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day2.in"
  }
  let text = util.read_text(path)
  let program =
    text
    |> string.trim
    |> string.split(",")
    |> list.filter_map(int.parse)
  let run_with = fn(noun: Int, verb: Int) -> Int {
    let mem =
      program
      |> list.index_map(fn(x, i) {
        case i {
          1 -> noun
          2 -> verb
          _ -> x
        }
      })
      |> intcode.from_list
    let result = intcode.run(mem, [])
    intcode.get(result.mem, 0)
  }
  let part1 = run_with(12, 2)
  io.println("part1: " <> int.to_string(part1))
  let pairs =
    util.range(0, 99)
    |> list.flat_map(fn(noun) {
      util.range(0, 99) |> list.map(fn(verb) { #(noun, verb) })
    })
  let found = list.find(pairs, fn(pair) {
    let #(noun, verb) = pair
    run_with(noun, verb) == 19690720
  })
  case found {
    Ok(#(noun, verb)) ->
      io.println("part2: " <> int.to_string(100 * noun + verb))
    Error(_) -> io.println("part2: not found")
  }
}
