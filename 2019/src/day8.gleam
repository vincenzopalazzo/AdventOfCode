import gleam/io
import gleam/list
import gleam/int
import gleam/string
import util

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day8.in"
  }
  let digits =
    util.read_text(path) |> string.trim |> string.to_graphemes

  let width = case util.argv() {
    [_, w, h] -> [w, h]
    _ -> ["25", "6"]
  } |> list.map(int.parse) |> list.filter_map(fn(x) { x })
  let w = case width {
    [a, _] -> a
    _ -> 25
  }
  let hgt = case width {
    [_, b] -> b
    _ -> 6
  }
  let layer = w * hgt
  let layers = chunk(digits, layer)

  io.println("part1: " <> int.to_string(part1(layers)))
  io.println("part2:")
  io.println(render(layers, w, hgt))
}

fn count(xs: List(String), target: String) -> Int {
  list.filter(xs, fn(x) { x == target }) |> list.length
}

fn part1(layers: List(List(String))) -> Int {
  let min_zeros =
    layers |> list.map(fn(l) { count(l, "0") }) |> list.fold(1_000_000_000, int.min)
  let best = layers |> list.filter(fn(l) { count(l, "0") == min_zeros }) |> list.first
  case best {
    Error(_) -> 0
    Ok(l) -> count(l, "1") * count(l, "2")
  }
}

fn render(layers: List(List(String)), w: Int, hgt: Int) -> String {
  let top =
    util.range(0, w * hgt - 1)
    |> list.map(fn(i) {
      layers
      |> list.map(fn(l) { list.drop(l, i) |> list.first })
      |> list.filter_map(fn(x) { x })
      |> list.drop_while(fn(x) { x == "2" })
      |> list.first
      |> fn(x) { case x {
        Ok(v) -> v
        Error(_) -> "2"
      } }
    })
  let rows = chunk(top, w)
  rows
  |> list.map(fn(row) {
    string.join(list.map(row, fn(px) { case px {
      "0" -> " "
      "1" -> "#"
      _ -> " "
    } }), "")
  })
  |> string.join("\n")
}

fn chunk(xs: List(a), n: Int) -> List(List(a)) {
  case xs {
    [] -> []
    _ -> [list.take(xs, n), ..chunk(list.drop(xs, n), n)]
  }
}
