import gleam/io
import gleam/list
import gleam/int
import gleam/string
import gleam/dict.{type Dict}
import gleam/set.{type Set}
import util

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day6.in"
  }
  let text = util.read_text(path) |> string.trim
  let edges =
    string.split(text, "\n")
    |> list.filter_map(fn(l) {
      case string.split(l, ")") {
        [a, b] -> Ok(#(a, b))
        _ -> Error(Nil)
      }
    })
  let parent: Dict(String, String) =
    dict.from_list(list.map(edges, fn(e) {
      let #(a, b) = e
      #(b, a)
    }))

  // Part 1: sum of depths over all objects (direct + indirect orbits)
  let all = dict.keys(parent)
  let part1 = list.fold(all, 0, fn(acc, obj) { acc + depth(parent, obj) })

  // Part 2: BFS from YOU to SAN, edges go both ways
  let adj: Dict(String, List(String)) =
    list.fold(edges, dict.new(), fn(acc, e) {
      let #(a, b) = e
      acc |> insert_adj(a, b) |> insert_adj(b, a)
    })
  let steps = bfs(adj, "YOU", "SAN")

  io.println("part1: " <> int.to_string(part1))
  io.println("part2: " <> int.to_string(steps - 2))
}

fn depth(parent: Dict(String, String), name: String) -> Int {
  case dict.get(parent, name) {
    Error(_) -> 0
    Ok(p) -> 1 + depth(parent, p)
  }
}

fn insert_adj(acc: Dict(String, List(String)), k: String, v: String) -> Dict(String, List(String)) {
  case dict.get(acc, k) {
    Ok(xs) -> dict.insert(acc, k, [v, ..xs])
    Error(_) -> dict.insert(acc, k, [v])
  }
}

fn bfs(adj: Dict(String, List(String)), start: String, goal: String) -> Int {
  bfs_loop(adj, [#(start, 0)], goal, set.new() |> set.insert(start))
}

fn bfs_loop(
  adj: Dict(String, List(String)),
  q: List(#(String, Int)),
  goal: String,
  seen: Set(String),
) -> Int {
  case q {
    [] -> -1
    [#(node, dist), ..rest] -> {
      case node == goal {
        True -> dist
        False -> {
          let neighbors = dict.get(adj, node) |> unwrap([])
          let #(q2, seen2) =
            list.fold(neighbors, #(rest, seen), fn(state, nb) {
              let #(qq, sn) = state
              case set.contains(sn, nb) {
                True -> #(qq, sn)
                False -> #(list.append(qq, [#(nb, dist + 1)]), set.insert(sn, nb))
              }
            })
          bfs_loop(adj, q2, goal, seen2)
        }
      }
    }
  }
}

fn unwrap(r: Result(List(String), Nil), default: List(String)) -> List(String) {
  case r {
    Ok(v) -> v
    Error(_) -> default
  }
}
