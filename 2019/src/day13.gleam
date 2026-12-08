// 2019 Day 13: Care Package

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
    [] -> "inputs/aoc2019_day13.in"
  }
  let text = util.read_text(path) |> string.trim
  let program =
    string.split(text, ",")
    |> list.filter_map(int.parse)

  // Part 1: run once, count id==2 tiles among all (x, y, id) triples.
  let blocks1 = count_blocks(intcode.start(intcode.from_list(program)), [], 0)
  io.println("part1: " <> int.to_string(blocks1))

  // Part 2: set mem[0]=2 (play for free), AI moves paddle toward the ball.
  let mem2 = dict.insert(intcode.from_list(program), 0, 2)
  let score = play(intcode.start(mem2), [], 0, 0, 0)
  io.println("part2: " <> int.to_string(score))
}

fn count_blocks(m: intcode.Machine, pending: List(Int), blocks: Int) -> Int {
  case intcode.step(m) {
    intcode.StepOutput(v, rest) -> {
      let pending = [v, ..pending]
      case list.length(pending) {
        3 -> {
          let assert [id, _y, _x] = pending
          let blocks = case id == 2 {
            True -> blocks + 1
            False -> blocks
          }
          count_blocks(rest, [], blocks)
        }
        _ -> count_blocks(rest, pending, blocks)
      }
    }
    intcode.StepHalted(_) -> blocks
    _ -> blocks
  }
}

fn play(m: intcode.Machine, pending: List(Int), score: Int, pad: Int, ball: Int) -> Int {
  case intcode.step(m) {
    intcode.StepOutput(v, rest) -> {
      let pending = [v, ..pending]
      case list.length(pending) {
        3 -> {
          let assert [id, y, x] = pending
          let score = case x == -1 {
            True -> id
            False -> score
          }
          let pad = case id == 3 {
            True -> x
            False -> pad
          }
          let ball = case id == 4 {
            True -> x
            False -> ball
          }
          play(rest, [], score, pad, ball)
        }
        _ -> play(rest, pending, score, pad, ball)
      }
    }
    intcode.StepInput(waiting) -> {
      let joy = case ball < pad {
        True -> -1
        False -> case ball > pad {
          True -> 1
          False -> 0
        }
      }
      play(intcode.feed(waiting, joy), pending, score, pad, ball)
    }
    intcode.StepHalted(_) -> score
    intcode.StepError(_) -> score
  }
}
