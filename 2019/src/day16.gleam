// 2019 Day 16: Flawed Frequency Transmission

import gleam/io
import gleam/int
import gleam/list
import gleam/string
import gleam/dict
import util

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day16.in"
  }
  let text = util.read_text(path) |> string.trim
  let digits = string.to_graphemes(text) |> list.filter_map(int.parse)

  io.println("part1: " <> part1(digits))
  io.println("part2: " <> part2(digits))
}

fn part1(digits: List(Int)) -> String {
  let n = list.length(digits)
  let cur = dict.from_list(list.index_map(digits, fn(d, i) { #(i, d) }))
  let final = repeat_phase(cur, n, 100)
  take_str(final, 0, 8)
}

fn repeat_phase(cur: dict.Dict(Int, Int), n: Int, times: Int) -> dict.Dict(Int, Int) {
  case times <= 0 {
    True -> cur
    False -> repeat_phase(phase(cur, n), n, times - 1)
  }
}

fn phase(cur: dict.Dict(Int, Int), n: Int) -> dict.Dict(Int, Int) {
  list.fold(int_range(0, n - 1, []), dict.new(), fn(acc, i) {
    let rep = i + 1
    let total = do_sum(cur, rep, 0, n - 1, 0)
    dict.insert(acc, i, int.absolute_value(total) % 10)
  })
}

fn int_range(from: Int, to: Int, acc: List(Int)) -> List(Int) {
  case from > to {
    True -> list.reverse(acc)
    False -> int_range(from + 1, to, [from, ..acc])
  }
}

fn pat_at(idx: Int) -> Int {
  case idx {
    1 -> 1
    3 -> -1
    _ -> 0
  }
}

fn do_sum(
  cur: dict.Dict(Int, Int),
  rep: Int,
  j: Int,
  j_end: Int,
  acc: Int,
) -> Int {
  case j > j_end {
    True -> acc
    False -> {
      let d = case dict.get(cur, j) {
        Ok(v) -> v
        Error(_) -> 0
      }
      let p = pat_at({ j + 1 } / rep % 4)
      do_sum(cur, rep, j + 1, j_end, acc + d * p)
    }
  }
}

fn take_str(d: dict.Dict(Int, Int), from: Int, count: Int) -> String {
  case count <= 0 {
    True -> ""
    False -> {
      let v = case dict.get(d, from) {
        Ok(v) -> v
        Error(_) -> 0
      }
      int.to_string(v) <> take_str(d, from + 1, count - 1)
    }
  }
}

fn part2(digits: List(Int)) -> String {
  let n = list.length(digits)
  let offset = list.take(digits, 7) |> list.fold(0, fn(a, d) { a * 10 + d })
  let full_len = n * 10000
  // reversed tail (index 0 == last digit)
  let rem = offset % n
  let cycle = list.drop(digits, rem)
  let count = full_len - offset
  let cur_rev = walk_rev(digits, cycle, count, [])
  let final_rev = repeat_phase_suffix(cur_rev, 100)
  // final_rev is reversed layout (index 0 == last); natural tail = reverse
  let natural = list.reverse(final_rev)
  take_first(natural, 8, "")
}

fn walk_rev(
  whole: List(Int),
  cycle_rem: List(Int),
  count: Int,
  acc: List(Int),
) -> List(Int) {
  case count <= 0 {
    True -> acc
    False -> case cycle_rem {
      [x, ..rest] -> walk_rev(whole, rest, count - 1, [x, ..acc])
      [] -> {
        let assert [first, ..rest] = whole
        walk_rev(whole, rest, count - 1, [first, ..acc])
      }
    }
  }
}

fn repeat_phase_suffix(cur: List(Int), times: Int) -> List(Int) {
  case times <= 0 {
    True -> cur
    False -> repeat_phase_suffix(phase_rev(cur), times - 1)
  }
}

// cur is reversed (index 0 == last digit). Returns the new reversed tail.
fn phase_rev(cur: List(Int)) -> List(Int) {
  // compute reversed suffix sums from the end; result stored reversed again
  list.reverse(do_suffix(cur, 0, []))
}

fn do_suffix(cur: List(Int), running: Int, acc: List(Int)) -> List(Int) {
  case cur {
    [] -> acc
    [x, ..rest] -> {
      let s = { x + running } % 10
      do_suffix(rest, s, [s, ..acc])
    }
  }
}

fn take_first(xs: List(Int), count: Int, acc: String) -> String {
  case count <= 0 {
    True -> acc
    False -> case xs {
      [x, ..rest] -> take_first(rest, count - 1, acc <> int.to_string(x))
      [] -> acc
    }
  }
}
