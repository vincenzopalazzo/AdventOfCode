// 2019 Day 22: Slam Shuffle

import gleam/int
import gleam/io
import gleam/list
import gleam/string
import util

fn mod_(a: Int, m: Int) -> Int {
  let r = a % m
  case r < 0 {
    True -> r + m
    False -> r
  }
}

fn pow_mod(base: Int, exp: Int, m: Int) -> Int {
  case exp {
    0 -> 1 % m
    _ -> {
      let half = pow_mod(mod_(base, m), exp / 2, m)
      let sq = mod_(half * half, m)
      case exp % 2 == 1 {
        True -> mod_(sq * mod_(base, m), m)
        False -> sq
      }
    }
  }
}

// card at position p (0-based, top first)
fn step(line: String, m: Int) -> #(Int, Int) {
  let parts = string.split(line, " ")
  case list.first(parts) {
    Ok("deal") ->
      case list.drop(parts, 1) {
        ["into", ..] -> #(mod_(m - 1, m), mod_(m - 1, m))
        _ -> {
          let assert Ok(nstr) = list.last(parts)
          let assert Ok(n) = int.parse(nstr)
          #(mod_(n, m), 0)
        }
      }
    Ok("cut") -> {
      let assert Ok(nstr) = list.last(parts)
      let assert Ok(n) = int.parse(nstr)
      #(1, mod_(0 - n, m))
    }
    _ -> #(1, 0)
  }
}

fn solve_once(lines: List(String), m: Int) -> #(Int, Int) {
  list.fold(lines, #(1, 0), fn(acc, line) {
    let s = step(line, m)
    #(mod_(s.0 * acc.0, m), mod_(s.0 * acc.1 + s.1, m))
  })
}

fn main_run() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day22.in"
  }
  let text = util.read_text(path)
  let lines =
    string.split(text, "\n")
    |> list.map(string.trim)
    |> list.filter(fn(l) { l != "" })

  let m1 = 10007
  let #(a1, b1) = solve_once(lines, m1)
  io.println("part1: " <> int.to_string(mod_(a1 * 2019 + b1, m1)))

  let m2 = 119315717514047
  let k = 101741582076661
  let #(a2, b2) = solve_once(lines, m2)
  let a2r = mod_(a2, m2)
  let a_k = pow_mod(a2r, k, m2)
  let b_k = case a2r == 1 {
    True -> mod_(b2 * k, m2)
    False ->
      mod_(b2 * mod_(mod_(a_k - 1, m2) * pow_mod(mod_(a2r - 1, m2), m2 - 2, m2), m2), m2)
  }
  // inverse of the composed affine map (m2 is prime)
  let card = mod_(mod_(2020 - b_k, m2) * pow_mod(a_k, m2 - 2, m2), m2)
  io.println("part2: " <> int.to_string(card))
  Nil
}

pub fn main() -> Nil {
  main_run()
}
