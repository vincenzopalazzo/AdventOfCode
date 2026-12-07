import gleam/io
import gleam/list
import gleam/int
import gleam/string
import gleam/dict.{type Dict}
import util

fn trace(path: List(String), x: Int, y: Int, steps: Int, acc: Dict(#(Int, Int), Int)) -> Dict(#(Int, Int), Int) {
  case path {
    [] -> acc
    [seg, ..rest] -> {
      let assert Ok(dir) = string.first(seg)
      let assert Ok(len) = int.parse(string.drop_start(seg, 1))
      walk(dir, len, x, y, steps, acc, rest)
    }
  }
}

fn walk(
  dir: String,
  left: Int,
  x: Int,
  y: Int,
  steps: Int,
  acc: Dict(#(Int, Int), Int),
  rest: List(String),
) -> Dict(#(Int, Int), Int) {
  case left {
    0 -> trace(rest, x, y, steps, acc)
    _ -> {
      let #(nx, ny) = case dir {
        "R" -> #(x + 1, y)
        "L" -> #(x - 1, y)
        "U" -> #(x, y + 1)
        _ -> #(x, y - 1)
      }
      let s1 = steps + 1
      let acc2 = case dict.get(acc, #(nx, ny)) {
        Ok(_) -> acc
        Error(_) -> dict.insert(acc, #(nx, ny), s1)
      }
      walk(dir, left - 1, nx, ny, s1, acc2, rest)
    }
  }
}

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day3.in"
  }
  let text = util.read_text(path)
  let assert [wire1, wire2, ..] = string.split(string.trim(text), "\n")
  let parse = fn(line: String) -> List(String) {
    string.split(line, ",")
  }
  let map1 = trace(parse(wire1), 0, 0, 0, dict.new())
  let map2 = trace(parse(wire2), 0, 0, 0, dict.new())
  let intersections =
    map1
    |> dict.keys
    |> list.filter(fn(k) { dict.has_key(map2, k) })
  let manhattan = fn(p: #(Int, Int)) -> Int {
    let #(x, y) = p
    int.absolute_value(x) + int.absolute_value(y)
  }
  let part1 = list.fold(intersections, 999999999, fn(best, k) {
    int.min(best, manhattan(k))
  })
  let part2 = list.fold(intersections, 999999999, fn(best, k) {
    let assert Ok(a) = dict.get(map1, k)
    let assert Ok(b) = dict.get(map2, k)
    int.min(best, a + b)
  })
  io.println("part1: " <> int.to_string(part1))
  io.println("part2: " <> int.to_string(part2))
}
