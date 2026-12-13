// 2019 Day 21: Springdroid Adventure

import gleam/int
import gleam/io
import gleam/list
import gleam/string
import intcode
import util

fn damage(output: List(Int)) -> Int {
  // The final out-of-ASCII-range integer is the hull damage report.
  output
  |> list.filter(fn(n) { n > 255 })
  |> list.last
  |> fn(r) {
    case r {
      Ok(v) -> v
      Error(_) -> 0
    }
  }
}

// WALK (part 1): jump iff (A is hole OR B is hole OR C is hole) AND D is ground.
fn walk_springscript() -> String {
  "NOT A J\nNOT B T\nOR T J\nNOT C T\nOR T J\nAND D J\nWALK\n"
}

// RUN (part 2): same, but D must land somewhere safe (E or H ground).
// NOT J T clears T to false whenever J is true (the only case where AND T J matters).
fn run_springscript() -> String {
  "NOT A J\nNOT B T\nOR T J\nNOT C T\nOR T J\nAND D J\nNOT J T\nOR E T\nOR H T\nAND T J\nRUN\n"
}

fn run_part(path: String, script: String) -> intcode.RunResult {
  let text = util.read_text(path)
  let mem_list =
    string.trim(text)
    |> string.split(",")
    |> list.filter_map(int.parse)
  let mem = intcode.from_list(mem_list)
  let inputs = util.string_to_codes(script)
  intcode.run(mem, inputs)
}

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day21.in"
  }
  let r1 = run_part(path, walk_springscript())
  let r2 = run_part(path, run_springscript())
  io.println("part1: " <> int.to_string(damage(r1.output)))
  io.println("part2: " <> int.to_string(damage(r2.output)))
}
