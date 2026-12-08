// 2019 Day 15: Oxygen System

import gleam/io
import gleam/int
import gleam/list
import gleam/string
import gleam/dict.{type Dict}
import util
import intcode

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day15.in"
  }
  let text = util.read_text(path) |> string.trim
  let program =
    string.split(text, ",")
    |> list.filter_map(int.parse)

  let #(_, visited, edges, oxygen) =
    explore(
      intcode.start(intcode.from_list(program)),
      #(0, 0),
      0,
      dict.insert(dict.new(), #(0, 0), 0),
      [],
      #(-1, -1),
    )

  let adj = adjacency(edges)
  let distances = bfs_all(adj, #(0, 0))
  let ox = case dict.get(distances, oxygen) {
    Ok(d) -> d
    Error(_) -> -1
  }
  io.println("part1: " <> int.to_string(ox))
  io.println("part2: " <> int.to_string(fill_time(adj, oxygen)))
}

fn moves() -> List(#(Int, #(Int, Int), Int)) {
  // (cmd, delta, back_cmd)
  [
    #(1, #(0, -1), 2),
    #(2, #(0, 1), 1),
    #(3, #(-1, 0), 4),
    #(4, #(1, 0), 3),
  ]
}

fn send(m: intcode.Machine, cmd: Int) -> #(Int, intcode.Machine) {
  case intcode.step(m) {
    intcode.StepInput(waiting) -> collect(intcode.feed(waiting, cmd))
    other -> #(-1, unwrap_machine(other))
  }
}

fn unwrap_machine(s: intcode.Step) -> intcode.Machine {
  case s {
    intcode.StepOutput(_, m) -> m
    intcode.StepInput(m) -> m
    intcode.StepError(m) -> m
    intcode.StepHalted(_) -> intcode.Machine(dict.new(), 0, 0, 0)
  }
}

fn collect(m: intcode.Machine) -> #(Int, intcode.Machine) {
  case intcode.step(m) {
    intcode.StepOutput(v, rest) -> #(v, rest)
    intcode.StepInput(w) -> #(-2, w)
    intcode.StepHalted(_) -> #(-3, m)
    intcode.StepError(_) -> #(-1, m)
  }
}

fn explore(
  m: intcode.Machine,
  pos: #(Int, Int),
  dist: Int,
  visited: Dict(#(Int, Int), Int),
  edges: List(#(#(Int, Int), #(Int, Int))),
  oxy: #(Int, Int),
) -> #(intcode.Machine, Dict(#(Int, Int), Int), List(#(#(Int, Int), #(Int, Int))), #(Int, Int)) {
  list.fold(moves(), #(m, visited, edges, oxy), fn(acc, mv) {
    let #(m, visited, edges, oxy) = acc
    let #(cmd, #(dx, dy), back) = mv
    let #(out, m1) = send(m, cmd)
    case out > 0 {
      True -> {
        let np = #(pos.0 + dx, pos.1 + dy)
        let edges2 = [#(pos, np), ..edges]
        let oxy2 = case out == 2 {
          True -> np
          False -> oxy
        }
        let is_new = !dict.has_key(visited, np)
        let visited2 = case is_new {
          True -> dict.insert(visited, np, dist + 1)
          False -> visited
        }
        case is_new {
          True -> {
            let #(m_rec, v3, e3, o3) = explore(m1, np, dist + 1, visited2, edges2, oxy2)
            let #(_, m_back) = send(m_rec, back)
            #(m_back, v3, e3, o3)
          }
          False -> {
            let #(_, m_back) = send(m1, back)
            #(m_back, visited2, edges2, oxy2)
          }
        }
      }
      False -> #(m1, visited, edges, oxy)
    }
  })
}

fn adjacency(
  edges: List(#(#(Int, Int), #(Int, Int))),
) -> Dict(#(Int, Int), List(#(Int, Int))) {
  list.fold(edges, dict.new(), fn(acc, e) {
    let #(a, b) = e
    let acc = update_neighbors(acc, a, b)
    update_neighbors(acc, b, a)
  })
}

fn update_neighbors(
  acc: Dict(#(Int, Int), List(#(Int, Int))),
  key: #(Int, Int),
  val: #(Int, Int),
) -> Dict(#(Int, Int), List(#(Int, Int))) {
  case dict.get(acc, key) {
    Ok(l) -> case list.contains(l, val) {
      True -> acc
      False -> dict.insert(acc, key, [val, ..l])
    }
    Error(_) -> dict.insert(acc, key, [val])
  }
}

fn bfs_all(adj: Dict(#(Int, Int), List(#(Int, Int))), start: #(Int, Int)) -> Dict(#(Int, Int), Int) {
  bfs_dist(adj, [start], dict.insert(dict.new(), start, 0))
}

fn bfs_dist(
  adj: Dict(#(Int, Int), List(#(Int, Int))),
  frontier: List(#(Int, Int)),
  dist: Dict(#(Int, Int), Int),
) -> Dict(#(Int, Int), Int) {
  case frontier {
    [] -> dist
    [u, ..rest] -> {
      let du = case dict.get(dist, u) {
        Ok(v) -> v
        Error(_) -> 0
      }
      let neighbors = case dict.get(adj, u) {
        Ok(v) -> v
        Error(_) -> []
      }
      let #(dist2, nf) =
        list.fold(neighbors, #(dist, []), fn(acc, v) {
          let #(d, nf) = acc
          case dict.has_key(d, v) {
            True -> #(d, nf)
            False -> #(dict.insert(d, v, du + 1), [v, ..nf])
          }
        })
      bfs_dist(adj, list.append(rest, list.reverse(nf)), dist2)
    }
  }
}

fn fill_time(adj: Dict(#(Int, Int), List(#(Int, Int))), start: #(Int, Int)) -> Int {
  bfs(adj, [start], dict.insert(dict.new(), start, 0), 0)
}

fn bfs(
  adj: Dict(#(Int, Int), List(#(Int, Int))),
  frontier: List(#(Int, Int)),
  dist: Dict(#(Int, Int), Int),
  best: Int,
) -> Int {
  case frontier {
    [] -> best
    [u, ..rest] -> {
      let du = case dict.get(dist, u) {
        Ok(v) -> v
        Error(_) -> 0
      }
      let best1 = case du > best {
        True -> du
        False -> best
      }
      let neighbors = case dict.get(adj, u) {
        Ok(v) -> v
        Error(_) -> []
      }
      let #(dist2, nf) =
        list.fold(neighbors, #(dist, []), fn(acc, v) {
          let #(d, nf) = acc
          case dict.has_key(d, v) {
            True -> #(d, nf)
            False -> #(dict.insert(d, v, du + 1), [v, ..nf])
          }
        })
      bfs(adj, list.append(rest, list.reverse(nf)), dist2, best1)
    }
  }
}
