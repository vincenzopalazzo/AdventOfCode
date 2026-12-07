import gleam/io
import gleam/string
import gleam/list
import gleam/int
import util

fn digits(n: Int) -> List(Int) {
  string.to_graphemes(int.to_string(n))
  |> list.filter_map(int.parse)
}

fn is_non_decreasing(ds: List(Int)) -> Bool {
  ds
  |> list.window_by_2
  |> list.all(fn(w) {
    let #(a, b) = w
    a <= b
  })
}

fn has_pair(ds: List(Int)) -> Bool {
  list.window_by_2(ds)
  |> list.any(fn(w) {
    let #(a, b) = w
    a == b
  })
}

fn has_exact_pair(ds: List(Int)) -> Bool {
  // group runs and check for a run of exactly length 2
  runs(ds) |> list.any(fn(r) { r == 2 })
}

fn runs(ds: List(Int)) -> List(Int) {
  case ds {
    [] -> []
    [first, ..rest] -> runs_acc(rest, first, 1, [])
  }
}

fn runs_acc(ds: List(Int), current: Int, len: Int, acc: List(Int)) -> List(Int) {
  case ds {
    [] -> list.append(acc, [len])
    [x, ..rest] -> {
      case x == current {
        True -> runs_acc(rest, current, len + 1, acc)
        False -> runs_acc(rest, x, 1, list.append(acc, [len]))
      }
    }
  }
}

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day4.in"
  }
  let text = util.read_text(path) |> string.trim
  let assert [lo_s, hi_s] = string.split(text, "-")
  let assert Ok(lo) = int.parse(lo_s)
  let assert Ok(hi) = int.parse(hi_s)
  let count = fn(pred: fn(List(Int)) -> Bool) -> Int {
    util.range(lo, hi)
    |> list.filter(fn(n) {
      let ds = digits(n)
      is_non_decreasing(ds) && pred(ds)
    })
    |> list.length
  }
  io.println("part1: " <> int.to_string(count(has_pair)))
  io.println("part2: " <> int.to_string(count(has_exact_pair)))
}
