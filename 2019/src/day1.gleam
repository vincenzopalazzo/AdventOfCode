import gleam/io
import gleam/string
import gleam/list
import gleam/int
import gleam/bit_array
import util

fn fuel(mass: Int) -> Int {
  mass / 3 - 2
}

fn fuel_recursive(mass: Int) -> Int {
  let f = fuel(mass)
  case f > 0 {
    True -> f + fuel_recursive(f)
    False -> 0
  }
}

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day1.in"
  }
  let assert Ok(bytes) = util.read_file(path)
  let assert Ok(text) = bit_array.to_string(bytes)
  let masses =
    text
    |> string.split("\n")
    |> list.filter_map(int.parse)
  let part1 = list.fold(masses, 0, fn(acc, m) { acc + fuel(m) })
  let part2 = list.fold(masses, 0, fn(acc, m) { acc + fuel_recursive(m) })
  io.println("part1: " <> int.to_string(part1))
  io.println("part2: " <> int.to_string(part2))
}
