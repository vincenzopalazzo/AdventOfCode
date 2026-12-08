// 2019 Day 17: Set and Forget

import gleam/io
import gleam/int
import gleam/list
import gleam/string
import gleam/dict
import util
import intcode

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day17.in"
  }
  let text = util.read_text(path) |> string.trim
  let mem_list =
    string.split(text, ",")
    |> list.filter_map(int.parse)

  let out = intcode.run(intcode.from_list(mem_list), [])
  let text_out = util.codes_to_string(out.output)
  let map = string.split(text_out, "\n") |> list.filter(fn(l) { l != "" })
  io.println(string.join(map, "\n"))
  io.println("part1: " <> int.to_string(part1(map)))
  io.println("part2: " <> int.to_string(part2(map, mem_list)))
}

fn part1(map: List(String)) -> Int {
  let grid = build_grid(map)
  let is_scaffold = scaffold_checker(grid)
  dict.fold(grid, 0, fn(acc, pos, c) {
    let #(x, y) = pos
    case
      c == "#"
      && is_scaffold(x - 1, y)
      && is_scaffold(x + 1, y)
      && is_scaffold(x, y - 1)
      && is_scaffold(x, y + 1)
    {
      True -> acc + x * y
      False -> acc
    }
  })
}

fn build_grid(map: List(String)) -> dict.Dict(#(Int, Int), String) {
  list.index_map(map, fn(row, y) {
    list.index_map(string.to_graphemes(row), fn(c, x) {
      #(#(x, y), c)
    })
  })
  |> list.flatten()
  |> dict.from_list
}

fn scaffold_checker(
  grid: dict.Dict(#(Int, Int), String),
) -> fn(Int, Int) -> Bool {
  fn(x, y) {
    case dict.get(grid, #(x, y)) {
      Ok(c) -> c == "#"
      Error(_) -> False
    }
  }
}

fn part2(map: List(String), mem_list: List(Int)) -> Int {
  let moves = walk(map)
  let actual = string.join(moves, ",")
  let main = "A,B,A,B,C,C,B,C,B,A"
  let fun_a = "R,12,L,8,R,12"
  let fun_b = "R,8,R,6,R,6,R,8"
  let fun_c = "R,8,L,8,R,8,R,4,R,4"
  let expected =
    [fun_a, fun_b, fun_a, fun_b, fun_c, fun_c, fun_b, fun_c, fun_b, fun_a]
    |> string.join(",")
  case actual == expected {
    True -> Nil
    False -> io.println("moves mismatch: " <> actual)
  }
  let input_string =
    main <> "\n" <> fun_a <> "\n" <> fun_b <> "\n" <> fun_c <> "\nn\n"
  let inputs = util.string_to_codes(input_string)
  let mem2 = [2, ..list.drop(mem_list, 1)] |> intcode.from_list
  let out = intcode.run(mem2, inputs)
  case list.last(out.output) {
    Ok(v) -> v
    Error(_) -> 0
  }
}

fn walk(map: List(String)) -> List(String) {
  let grid = build_grid(map)
  let is_scaffold = scaffold_checker(grid)
  let assert [#(x, y, start_char)] =
    dict.fold(grid, [], fn(acc, pos, c) {
      let #(px, py) = pos
      case list.contains(["^", "v", "<", ">"], c) {
        True -> [#(px, py, c)]
        False -> acc
      }
    })
  let dir = case start_char {
    "^" -> #(0, -1)
    "v" -> #(0, 1)
    "<" -> #(-1, 0)
    _ -> #(1, 0)
  }
  do_walk(grid, is_scaffold, x, y, dir, 0, [])
}

fn do_walk(
  grid: dict.Dict(#(Int, Int), String),
  scaffold: fn(Int, Int) -> Bool,
  x: Int,
  y: Int,
  dir: #(Int, Int),
  steps_forward: Int,
  tokens_rev: List(String),
) -> List(String) {
  let #(dx, dy) = dir
  case scaffold(x + dx, y + dy) {
    True ->
      do_walk(grid, scaffold, x + dx, y + dy, dir, steps_forward + 1, tokens_rev)
    False -> {
      let tokens = flush_steps(tokens_rev, steps_forward)
      let left_dir = #(dy, -dx)
      let right_dir = #(-dy, dx)
      case scaffold(x + left_dir.0, y + left_dir.1) {
        True ->
          do_walk(grid, scaffold, x, y, left_dir, 0, ["L", ..tokens])
        False ->
          case scaffold(x + right_dir.0, y + right_dir.1) {
            True ->
              do_walk(grid, scaffold, x, y, right_dir, 0, ["R", ..tokens])
            False -> list.reverse(tokens)
          }
      }
    }
  }
}

fn flush_steps(tokens_rev: List(String), steps: Int) -> List(String) {
  case steps > 0 {
    True -> [int.to_string(steps), ..tokens_rev]
    False -> tokens_rev
  }
}
