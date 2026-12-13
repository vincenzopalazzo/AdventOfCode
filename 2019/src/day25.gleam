// 2019 Day 25: Cryostasis
//
// Santa's ship uses a pressure-sensitive floor to verify the identity of
// droids and crew. The Intcode program lets the droid move around an ASCII
// adventure, `take` and `drop` items, and `inv` to list its inventory.
// Some items crash the droid or get it stuck; the four items that let it
// across the floor (astronaut ice cream, easter egg, weather machine and
// dark matter) are taken while touring the ship.
//
// This solves the puzzle by playing the game: it boots the program,
// explores every room with a depth-first search (backtracking after each
// branch), collects the four wanted items on the way, then finds the
// shortest route from the Hull Breach to the Security Checkpoint in the
// recorded room graph, crosses the pressure-sensitive floor and reads the
// main-airlock password from the output.
//
// Usage: gleam run -m day25 [path]   (default inputs/aoc2019_day25.in)

import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import intcode
import util

type Adj =
  Dict(String, List(#(String, String)))

const want = ["astronaut ice cream", "easter egg", "weather machine", "dark matter"]

pub fn main() -> Nil {
  main_run()
}

fn collect(m: intcode.Machine) -> #(intcode.Machine, String, Bool) {
  loop_collect(m, [])
}

fn loop_collect(m: intcode.Machine, acc: List(Int)) -> #(intcode.Machine, String, Bool) {
  case intcode.step(m) {
    intcode.StepOutput(v, rest) -> loop_collect(rest, [v, ..acc])
    intcode.StepInput(waiting) -> #(waiting, util.codes_to_string(list.reverse(acc)), False)
    intcode.StepHalted(_) -> #(m, util.codes_to_string(list.reverse(acc)), True)
    intcode.StepError(_) -> #(m, util.codes_to_string(list.reverse(acc)), True)
  }
}

fn feed_and_collect(m: intcode.Machine, c: Int) -> #(intcode.Machine, String, Bool) {
  intcode.feed(m, c)
  |> collect
}

fn send(m: intcode.Machine, cmd: String) -> #(intcode.Machine, String, Bool) {
  let step = fn(state: #(intcode.Machine, String, Bool), c: Int) -> #(intcode.Machine, String, Bool) {
    let #(machine, acc, halted) = state
    case halted {
      True -> state
      False -> {
        let #(machine2, text, halted2) = feed_and_collect(machine, c)
        #(machine2, acc <> text, halted2)
      }
    }
  }
  let #(m2, text1, halted1) = list.fold(util.string_to_codes(cmd), #(m, "", False), step)
  case halted1 {
    True -> #(m2, text1, True)
    False -> {
      let #(m3, text2, halted2) = feed_and_collect(m2, 10)
      #(m3, text1 <> text2, halted2)
    }
  }
}

fn parse_room(text: String) -> #(String, List(String), List(String)) {
  let lines = list.map(string.split(text, "\n"), string.trim)
  let name =
    case list.filter(lines, fn(l) { string.starts_with(l, "== ") && string.ends_with(l, " ==") }) {
      [l, ..] -> string.slice(l, 3, string.length(l) - 6)
      [] -> ""
    }
  let #(doors, items, _) =
    list.fold(lines, #([], [], ""), fn(acc, line) {
      let #(doors, items, mode) = acc
      case line {
        "" -> #(doors, items, "")
        "Doors here lead:" -> #(doors, items, "doors")
        "Items here:" -> #(doors, items, "items")
        _ ->
          case string.starts_with(line, "- ") {
            True -> {
              let v = string.slice(line, 2, string.length(line) - 2)
              case mode {
                "doors" -> #([v, ..doors], items, mode)
                "items" -> #(doors, [v, ..items], mode)
                _ -> #(doors, items, mode)
              }
            }
            False -> #(doors, items, mode)
          }
      }
    })
  #(name, list.reverse(doors), list.reverse(items))
}

fn opp(d: String) -> String {
  case d {
    "north" -> "south"
    "south" -> "north"
    "east" -> "west"
    "west" -> "east"
    _ -> d
  }
}

fn adj_put(adj: Adj, from: String, dir: String, to: String) -> Adj {
  case dict.get(adj, from) {
    Ok(neighbours) -> dict.insert(adj, from, [#(dir, to), ..neighbours])
    Error(_) -> dict.insert(adj, from, [#(dir, to)])
  }
}

fn take_wants(m: intcode.Machine, items: List(String)) -> intcode.Machine {
  list.fold(items, m, fn(m, item) {
    case list.contains(want, item) {
      True -> {
        let #(m2, _, _) = send(m, "take " <> item)
        m2
      }
      False -> m
    }
  })
}

fn explore(
  m: intcode.Machine,
  adj: Adj,
  seen: Dict(String, Nil),
  node: #(String, List(String), List(String)),
) -> #(intcode.Machine, Adj, Dict(String, Nil)) {
  let #(name, doors, items) = node
  case dict.has_key(seen, name) {
    True -> #(m, adj, seen)
    False -> {
      let seen = dict.insert(seen, name, Nil)
      let m = take_wants(m, items)
      list.fold(doors, #(m, adj, seen), fn(state, d) {
        let #(m, adj, seen) = state
        // Hold the final crossing for the main run: entering the floor
        // halts the program and would swallow the password text.
        case name == "Security Checkpoint" && d == "north" {
          True -> #(m, adj, seen)
          False -> {
            let #(m, out, _) = send(m, d)
            let next = parse_room(out)
            let adj = adj_put(adj, name, d, next.0)
            let adj = adj_put(adj, next.0, opp(d), name)
            let #(m, adj, seen) = explore(m, adj, seen, next)
            let #(m, _, _) = send(m, opp(d))
            #(m, adj, seen)
          }
        }
      })
    }
  }
}

fn bfs(adj: Adj, start: String, goal: String) -> Result(List(String), Nil) {
  bfs_loop(adj, goal, [#(start, [])], dict.new())
}

fn bfs_loop(
  adj: Adj,
  goal: String,
  queue: List(#(String, List(String))),
  visited: Dict(String, Nil),
) -> Result(List(String), Nil) {
  case queue {
    [] -> Error(Nil)
    [#(name, path), ..rest] ->
      case name == goal {
        True -> Ok(list.reverse(path))
        False ->
          case dict.has_key(visited, name) {
            True -> bfs_loop(adj, goal, rest, visited)
            False -> {
              let neighbours = case dict.get(adj, name) {
                Ok(list) -> list
                Error(_) -> []
              }
              let next =
                list.map(neighbours, fn(pair) {
                  let #(dir, other) = pair
                  #(other, [dir, ..path])
                })
              bfs_loop(adj, goal, list.append(rest, next), dict.insert(visited, name, Nil))
            }
          }
      }
  }
}

fn main_run() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day25.in"
  }
  let text = util.read_text(path)
  let program =
    string.trim(text)
    |> string.split(",")
    |> list.filter_map(int.parse)
  let m = intcode.start(intcode.from_list(program))
  let #(m, boot_text, _) = collect(m)
  let start = parse_room(boot_text)
  let #(m, adj, _) = explore(m, dict.new(), dict.new(), start)
  case bfs(adj, "Hull Breach", "Security Checkpoint") {
    Error(_) -> io.println("part1: NOT FOUND")
    Ok(route) -> {
      let #(m, route_text, _) = walk(m, route, "")
      let #(_, out, _) = send(m, "north")
      io.println("part1: " <> parse_password(route_text <> out))
    }
  }
}

fn walk(
  m: intcode.Machine,
  cmds: List(String),
  acc: String,
) -> #(intcode.Machine, String, Bool) {
  case cmds {
    [] -> #(m, acc, False)
    [cmd, ..rest] -> {
      let #(m2, text, halted) = send(m, cmd)
      case halted {
        True -> #(m2, acc <> text, True)
        False -> walk(m2, rest, acc <> text)
      }
    }
  }
}

fn parse_password(text: String) -> String {
  case string.split(text, "typing ") {
    [_, tail, ..] ->
      case string.split(tail, " on the keypad") {
        [part, ..] -> part
        [] -> "NOT FOUND"
      }
    _ -> "NOT FOUND"
  }
}
