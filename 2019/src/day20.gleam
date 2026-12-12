// 2019 Day 20: Donut Maze

import gleam/io
import gleam/int
import gleam/list
import gleam/string
import gleam/dict.{type Dict}
import util

type Poi {
  Poi(x: Int, y: Int, outer: Bool)
}

type Queue(t) {
  Queue(front: List(t), back: List(t))
}

fn enqueue(q: Queue(t), items: List(t)) -> Queue(t) {
  list.fold(items, q, fn(acc, item) { Queue(acc.front, [item, ..acc.back]) })
}

fn pop_next(q: Queue(t)) -> Result(#(t, Queue(t)), Nil) {
  case q.front {
    [x, ..xs] -> Ok(#(x, Queue(xs, q.back)))
    [] ->
      case q.back {
        [] -> Error(Nil)
        _ -> {
          let r = list.reverse(q.back)
          case r {
            [x, ..xs] -> Ok(#(x, Queue(xs, [])))
            [] -> Error(Nil)
          }
        }
      }
  }
}

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day20.in"
  }
  let text = util.read_text(path)
  let rows = string.split(text, "\n")
  let portals = find_portals(rows)
  let start = open_tile(portals, "AA")
  let target = open_tile(portals, "ZZ")
  io.println("part1: " <> int.to_string(part1(rows, portals, start, target)))
  io.println("part2: " <> int.to_string(part2(rows, portals, start, target)))
}

fn is_upper(c: String) -> Bool {
  case util.string_to_codes(c) {
    [code] -> code >= 65 && code <= 90
    _ -> False
  }
}

fn find_portals(rows: List(String)) -> Dict(String, List(Poi)) {
  let grid: Dict(#(Int, Int), String) =
    rows
    |> list.index_map(fn(row, y) {
      list.index_map(string.to_graphemes(row), fn(c, x) { #(#(x, y), c) })
    })
    |> list.flatten
    |> dict.from_list
  let width = case list.first(rows) {
    Ok(r) -> string.length(r)
    Error(_) -> 0
  }
  let #(x_min, x_max, y_min, y_max) = bounds(grid)
  dict.fold(grid, dict.new(), fn(acc, pos, c) {
    let #(x, y) = pos
    case is_upper(c) {
      False -> acc
      True -> {
        // horizontal pair starting at (x, y)
        let acc = case dict.get(grid, #(x + 1, y)) {
          Ok(c2) ->
            case is_upper(c2) {
              True -> {
                let label = c <> c2
                // skip forward: opening is left or right of the pair
                let acc2 = case dict.get(grid, #(x - 1, y)) {
                  Ok(".") -> insert_portal(acc, label, x - 1, y, x_min, x_max, y_min, y_max)
                  _ -> acc
                }
                case dict.get(grid, #(x + 2, y)) {
                  Ok(".") -> insert_portal(acc2, label, x + 2, y, x_min, x_max, y_min, y_max)
                  _ -> acc2
                }
              }
              False -> acc
            }
          Error(_) -> acc
        }
        // vertical pair starting at (x, y)
        case dict.get(grid, #(x, y + 1)) {
          Ok(c3) ->
            case is_upper(c3) {
              True -> {
                let label = c <> c3
                let acc3 = case dict.get(grid, #(x, y - 1)) {
                  Ok(".") -> insert_portal(acc, label, x, y - 1, x_min, x_max, y_min, y_max)
                  _ -> acc
                }
                case dict.get(grid, #(x, y + 2)) {
                  Ok(".") -> insert_portal(acc3, label, x, y + 2, x_min, x_max, y_min, y_max)
                  _ -> acc3
                }
              }
              False -> acc
            }
          Error(_) -> acc
        }
      }
    }
  })
}

fn bounds(grid: Dict(#(Int, Int), String)) -> #(Int, Int, Int, Int) {
  dict.fold(grid, #(1_000_000, -1, 1_000_000, -1), fn(acc, pos, c) {
    let #(x, y) = pos
    case c {
      "#" -> {
        let #(a, b, c2, d) = acc
        #(int.min(a, x), int.max(b, x), int.min(c2, y), int.max(d, y))
      }
      _ -> acc
    }
  })
}

fn on_boundary(x: Int, y: Int, x_min: Int, x_max: Int, y_min: Int, y_max: Int) -> Bool {
  x == x_min || x == x_max || y == y_min || y == y_max
}

fn insert_portal(
  acc: Dict(String, List(Poi)),
  label: String,
  x: Int,
  y: Int,
  x_min: Int,
  x_max: Int,
  y_min: Int,
  y_max: Int,
) -> Dict(String, List(Poi)) {
  let existing = case dict.get(acc, label) {
    Ok(v) -> v
    Error(_) -> []
  }
  let poi = Poi(x, y, on_boundary(x, y, x_min, x_max, y_min, y_max))
  dict.insert(acc, label, list.append(existing, [poi]))
}

fn open_tile(portals: Dict(String, List(Poi)), label: String) -> #(Int, Int) {
  case dict.get(portals, label) {
    Ok([Poi(x, y, _), ..]) -> #(x, y)
    _ -> {
      io.println("missing portal " <> label)
      #(0, 0)
    }
  }
}

fn passable(rows: List(String), pos: #(Int, Int)) -> Bool {
  let #(x, y) = pos
  case list.drop(rows, y) {
    [row, ..] ->
      case string.to_graphemes(row) {
        gs ->
          case list.drop(gs, x) {
            [".", ..] -> True
            _ -> False
          }
      }
    [] -> False
  }
}

fn warp_map(portals: Dict(String, List(Poi))) -> Dict(#(Int, Int), #(Int, Int)) {
  dict.fold(portals, dict.new(), fn(acc, _label, ends_list) {
    case ends_list {
      [Poi(a, b, _), Poi(c, d, _)] ->
        acc
        |> dict.insert(#(a, b), #(c, d))
        |> dict.insert(#(c, d), #(a, b))
      _ -> acc
    }
  })
}

fn nbrs(pos: #(Int, Int)) -> List(#(Int, Int)) {
  let #(x, y) = pos
  [#(x - 1, y), #(x + 1, y), #(x, y - 1), #(x, y + 1)]
}

fn bfs(
  start: #(Int, Int),
  goal: #(Int, Int),
  rows: List(String),
  links: Dict(#(Int, Int), #(Int, Int)),
) -> Int {
  bfs_loop(Queue([start], []), dict.new(), 0, goal, rows, links)
}

fn bfs_loop(
  q: Queue(#(Int, Int)),
  dist: Dict(#(Int, Int), Int),
  d: Int,
  goal: #(Int, Int),
  rows: List(String),
  links: Dict(#(Int, Int), #(Int, Int)),
) -> Int {
  case pop_next(q) {
    Error(_) -> -1
    Ok(#(pos, q2)) -> {
      let d_here = case dict.get(dist, pos) {
        Ok(v) -> v
        Error(_) -> d
      }
      case pos == goal {
        True -> d_here
        False -> {
          let neighbors =
            list.append(
              list.filter(nbrs(pos), fn(p) { passable(rows, p) }),
              case dict.get(links, pos) {
                Ok(t) -> [t]
                Error(_) -> []
              },
            )
          let #(q3, dist2) =
            list.fold(neighbors, #(q2, dist), fn(acc, p) {
              let #(qq, dd) = acc
              case dict.has_key(dd, p) {
                True -> #(qq, dd)
                False ->
                  #(
                    enqueue(qq, [p]),
                    dict.insert(dd, p, d_here + 1),
                  )
              }
            })
          bfs_loop(q3, dist2, d_here + 1, goal, rows, links)
        }
      }
    }
  }
}

// Part 2: portals are recursive. Outer portals (label outside the wall bounds)
// lead to the next level in; inner portals lead one level out. AA and ZZ are
// only reachable on level 0; outer portals at level 0 are inert.

type State {
  State(x: Int, y: Int, level: Int)
}

type PortalEnd {
  PortalEnd(open: #(Int, Int), outer: Bool)
}

fn bfs_recursive(
  start: #(Int, Int),
  goal: #(Int, Int),
  rows: List(String),
  in_links: Dict(#(Int, Int), PortalEnd),
  out_links: Dict(#(Int, Int), PortalEnd),
) -> Int {
  bfs_rec_loop(
    Queue([State(start.0, start.1, 0)], []),
    dict.new(),
    0,
    goal,
    rows,
    in_links,
    out_links,
  )
}

fn bfs_rec_loop(
  q: Queue(State),
  dist: Dict(#(Int, Int, Int), Int),
  d: Int,
  goal: #(Int, Int),
  rows: List(String),
  in_links: Dict(#(Int, Int), PortalEnd),
  out_links: Dict(#(Int, Int), PortalEnd),
) -> Int {
  case pop_next(q) {
    Error(_) -> -1
    Ok(#(State(x, y, level), q2)) -> {
      let d_here = case dict.get(dist, #(x, y, level)) {
        Ok(v) -> v
        Error(_) -> d
      }
      case #(x, y) == goal && level == 0 {
        True -> d_here
        False -> {
          let walk =
            list.filter(nbrs(#(x, y)), fn(p) { passable(rows, p) })
            |> list.map(fn(p) { State(p.0, p.1, level) })
          let warp = case level {
            0 ->
              case dict.get(in_links, #(x, y)) {
                Ok(t) -> [State(t.open.0, t.open.1, 1)]
                Error(_) -> []
              }
            _ ->
              case dict.get(in_links, #(x, y)) {
                Ok(t) -> [State(t.open.0, t.open.1, level + 1)]
                Error(_) ->
                  case dict.get(out_links, #(x, y)) {
                    Ok(t) -> [State(t.open.0, t.open.1, level - 1)]
                    Error(_) -> []
                  }
              }
          }
          let #(q3, dist2) =
            list.fold(list.append(walk, warp), #(q2, dist), fn(acc, s) {
              let #(qq, dd) = acc
              let key = #(s.x, s.y, s.level)
              case dict.has_key(dd, key) {
                True -> #(qq, dd)
                False ->
                  #(
                    enqueue(qq, [s]),
                    dict.insert(dd, key, d_here + 1),
                  )
              }
            })
          bfs_rec_loop(q3, dist2, d_here + 1, goal, rows, in_links, out_links)
        }
      }
    }
  }
}

fn part1(
  rows: List(String),
  portals: Dict(String, List(Poi)),
  start: #(Int, Int),
  target: #(Int, Int),
) -> Int {
  warp_map(portals)
  |> fn(links) { bfs(start, target, rows, links) }
}

fn part2(
  rows: List(String),
  portals: Dict(String, List(Poi)),
  start: #(Int, Int),
  target: #(Int, Int),
) -> Int {
  // split portals into outer (recurse in) and inner (recurse out) ends
  let #(in_links, out_links) =
    dict.fold(portals, #(dict.new(), dict.new()), fn(acc, label, ends) {
      let #(inn, outt) = acc
      case label {
        "AA" -> acc
        "ZZ" -> acc
        _ ->
          case ends {
            [Poi(a, b, outer_a), Poi(c, d, outer_c)] -> {
              let inn = case outer_a {
                True -> inn
                False -> dict.insert(inn, #(a, b), PortalEnd(#(c, d), True))
              }
              let inn = case outer_c {
                True -> inn
                False -> dict.insert(inn, #(c, d), PortalEnd(#(a, b), True))
              }
              let outt = case outer_a {
                True -> dict.insert(outt, #(a, b), PortalEnd(#(c, d), False))
                False -> outt
              }
              let outt = case outer_c {
                True -> dict.insert(outt, #(c, d), PortalEnd(#(a, b), False))
                False -> outt
              }
              #(inn, outt)
            }
            _ -> acc
          }
      }
    })
  bfs_recursive(start, target, rows, in_links, out_links)
}
