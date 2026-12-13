// 2019 Day 24: Planet of Discord

import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import util

fn cell(grid: List(List(String)), x: Int, y: Int) -> Int {
  case y >= 0 && y < 5 && x >= 0 && x < 5 {
    True ->
      case list.drop(grid, y) {
        [row, ..] ->
          case list.drop(row, x) {
            [c, ..] ->
              case c {
                "#" -> 1
                _ -> 0
              }
            _ -> 0
          }
        _ -> 0
      }
    False -> 0
  }
}

fn neighbour_count(grid: List(List(String)), x: Int, y: Int) -> Int {
  cell(grid, x - 1, y) + cell(grid, x + 1, y) + cell(grid, x, y - 1) + cell(grid, x, y + 1)
}

fn evolve(grid: List(List(String))) -> List(List(String)) {
  util.range(0, 4)
  |> list.map(fn(y) {
    util.range(0, 4)
    |> list.map(fn(x) {
      let bug = cell(grid, x, y) == 1
      let count = neighbour_count(grid, x, y)
      case bug {
        True -> case count == 1 {
          True -> "#"
          False -> "."
        }
        False -> case count == 1 || count == 2 {
          True -> "#"
          False -> "."
        }
      }
    })
  })
}

fn encode(grid: List(List(String))) -> String {
  list.flat_map(grid, list.map(_, fn(c) { c }))
  |> string.join("")
}

fn power_of_two(i: Int) -> Int {
  case i {
    0 -> 1
    _ -> 2 * power_of_two(i - 1)
  }
}

fn biodiversity(grid: List(List(String))) -> Int {
  list.flat_map(grid, list.map(_, fn(c) { c }))
  |> list.index_fold(0, fn(acc, cell, i) {
    case cell {
      "#" -> acc + power_of_two(i)
      _ -> acc
    }
  })
}

fn main_run() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day24.in"
  }
  let text = util.read_text(path)
  let grid =
    string.trim(text)
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(l) { l != "" })
    |> list.map(string.split(_, ""))

  loop(grid, dict.new(), 0)
  io.println("part2: " <> int.to_string(part2(grid)))
}

fn cell_idx(r: Int, c: Int) -> Int {
  r * 5 + c
}

fn neighbours(lvl: Int, idx: Int) -> List(#(Int, Int)) {
  let r = idx / 5
  let c = idx % 5
  let same =
    [#(r - 1, c), #(r + 1, c), #(r, c - 1), #(r, c + 1)]
    |> list.filter_map(fn(p) {
      let #(nr, nc) = p
      case nr >= 0 && nr < 5 && nc >= 0 && nc < 5 && cell_idx(nr, nc) != 12 {
        True -> Ok(#(lvl, cell_idx(nr, nc)))
        False -> Error(Nil)
      }
    })
  let outer =
    list.flatten([
      case r == 0 {
        True -> [#(lvl - 1, 7)]
        False -> []
      },
      case r == 4 {
        True -> [#(lvl - 1, 17)]
        False -> []
      },
      case c == 0 {
        True -> [#(lvl - 1, 11)]
        False -> []
      },
      case c == 4 {
        True -> [#(lvl - 1, 13)]
        False -> []
      },
    ])
  let inner =
    case idx {
      7 -> [#(lvl + 1, 0), #(lvl + 1, 1), #(lvl + 1, 2), #(lvl + 1, 3), #(lvl + 1, 4)]
      17 -> [#(lvl + 1, 20), #(lvl + 1, 21), #(lvl + 1, 22), #(lvl + 1, 23), #(lvl + 1, 24)]
      11 -> [#(lvl + 1, 0), #(lvl + 1, 5), #(lvl + 1, 10), #(lvl + 1, 15), #(lvl + 1, 20)]
      13 -> [#(lvl + 1, 4), #(lvl + 1, 9), #(lvl + 1, 14), #(lvl + 1, 19), #(lvl + 1, 24)]
      _ -> []
    }
  list.flatten([same, outer, inner])
}

fn step_bugs(bugs: Dict(#(Int, Int), Nil), minutes: Int) -> Dict(#(Int, Int), Nil) {
  let all =
    util.range(-minutes - 3, minutes + 3)
    |> list.flat_map(fn(lvl) {
      util.range(0, 24)
      |> list.filter(fn(idx) { idx != 12 })
      |> list.map(fn(idx) { #(lvl, idx) })
    })
  list.fold(all, dict.new(), fn(acc, cell) {
    let #(lv, ix) = cell
    let bug = case dict.get(bugs, cell) {
      Ok(Nil) -> True
      Error(_) -> False
    }
    let count =
      neighbours(lv, ix)
      |> list.fold(0, fn(n, nb) {
        case dict.get(bugs, nb) {
          Ok(Nil) -> n + 1
          Error(_) -> n
        }
      })
    let keep = case bug {
      True -> count == 1
      False -> count == 1 || count == 2
    }
    case keep {
      True -> dict.insert(acc, cell, Nil)
      False -> acc
    }
  })
}

fn part2(grid: List(List(String))) -> Int {
  let initial =
    list.flatten(
      list.index_map(grid, fn(row, y) {
        list.index_map(row, fn(c, x) {
          #(x, y, c)
        })
        |> list.filter_map(fn(t) {
          let #(x, y, c) = t
          case c {
            "#" -> Ok(#(#(0, cell_idx(y, x)), Nil))
            _ -> Error(Nil)
          }
        })
      }),
    )
    |> dict.from_list

  let final =
    util.range(1, 200)
    |> list.fold(initial, fn(bugs, minute) { step_bugs(bugs, minute) })
  list.length(dict.keys(final))
}

fn loop(grid: List(List(String)), seen: Dict(String, Nil), iterations: Int) -> Nil {
  let key = encode(grid)
  case dict.get(seen, key) {
    Ok(_) -> {
      io.println("part1: " <> int.to_string(biodiversity(grid)))
      Nil
    }
    Error(_) ->
      case iterations > 1000 {
        True -> {
          io.println("part1: NOT FOUND")
          Nil
        }
        False -> loop(evolve(grid), dict.insert(seen, key, Nil), iterations + 1)
      }
  }
}

pub fn main() -> Nil {
  main_run()
}
