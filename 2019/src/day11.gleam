import gleam/io
import gleam/list
import gleam/int
import gleam/string
import gleam/dict.{type Dict}
import util
import intcode

fn facing_vector(f: Int) -> #(Int, Int) {
  case f {
    0 -> #(0, -1)
    1 -> #(1, 0)
    2 -> #(0, 1)
    _ -> #(-1, 0)
  }
}

fn turn_left(f: Int) -> Int {
  case f {
    0 -> 3
    1 -> 0
    2 -> 1
    _ -> 2
  }
}

fn turn_right(f: Int) -> Int {
  case f {
    0 -> 1
    1 -> 2
    2 -> 3
    _ -> 0
  }
}

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day11.in"
  }
  let text = util.read_text(path) |> string.trim
  let program =
    string.split(text, ",")
    |> list.filter_map(int.parse)

  let painted = drive(intcode.start(intcode.from_list(program)), [0, 0], 0, dict.new(), 0)
  io.println("part1: " <> int.to_string(dict.size(painted)))

  let painted2 = drive(intcode.start(intcode.from_list(program)), [0, 0], 0, dict.new(), 1)
  io.println("part2:")
  io.println(render(painted2))
}

fn drive(m: intcode.Machine, pos: List(Int), facing: Int, painted: Dict(String, Int), start_color: Int) -> Dict(String, Int) {
  let assert [x, y] = pos
  let key = int.to_string(x) <> "," <> int.to_string(y)
  let init = case dict.get(painted, key) {
    Ok(c) -> c
    Error(_) -> case pos {
      [0, 0] -> start_color
      _ -> 0
    }
  }
  case intcode.step(m) {
    intcode.StepInput(waiting) -> {
      let m2 = intcode.feed(waiting, init)
      case intcode.step(m2) {
        intcode.StepOutput(paint, rest1) -> {
          case intcode.step(rest1) {
            intcode.StepOutput(turn, rest2) -> {
              let painted2 = dict.insert(painted, key, paint)
              let facing2 = case turn {
                0 -> turn_left(facing)
                _ -> turn_right(facing)
              }
              let #(dx, dy) = facing_vector(facing2)
              drive(rest2, [x + dx, y + dy], facing2, painted2, start_color)
            }
            _ -> painted
          }
        }
        intcode.StepHalted(_) -> painted
        _ -> painted
      }
    }
    intcode.StepHalted(_) -> painted
    _ -> painted
  }
}

fn render(painted: Dict(String, Int)) -> String {
  let coords =
    dict.keys(painted)
    |> list.filter_map(fn(k) {
        case string.split(k, ",") |> list.filter_map(int.parse) {
          [x, y] -> Ok(#(x, y))
          _ -> Error(Nil)
        }
      })
  let xs = list.map(coords, fn(c) { c.0 })
  let ys = list.map(coords, fn(c) { c.1 })
  let assert [min_x, ..] = list.sort(xs, int.compare)
  let assert [min_y, ..] = list.sort(ys, int.compare)
  let assert [max_x, ..] = list.sort(xs, int.compare) |> list.reverse
  let assert [max_y, ..] = list.sort(ys, int.compare) |> list.reverse
  util.range(min_y, max_y)
  |> list.map(fn(y) {
      util.range(min_x, max_x)
      |> list.map(fn(x) {
          case dict.get(painted, int.to_string(x) <> "," <> int.to_string(y)) {
            Ok(1) -> "#"
            _ -> " "
          }
        })
      |> string.join("")
    })
  |> string.join("\n")
}
