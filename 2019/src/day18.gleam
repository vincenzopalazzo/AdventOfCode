// 2019 Day 18: Many-Worlds Interpretation

import gleam/io
import gleam/int
import gleam/list
import gleam/string
import gleam/dict
import util

type Poi {
  Poi(x: Int, y: Int, ch: String) // ch == "" for the @ entrance
}

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day18.in"
  }
  let text = util.read_text(path) |> string.trim
  io.println("part1: " <> int.to_string(solve_text(text, False)))
  io.println("part2: " <> int.to_string(solve_text(text, True)))
}

fn solve_text(text: String, four: Bool) -> Int {
  let rows = string.split(text, "\n")
  let width = case list.first(rows) {
    Ok(r) -> string.length(r)
    Error(_) -> 0
  }
  let height = list.length(rows)
  let cx = width / 2
  let cy = height / 2
  let raw_grid = build_grid(rows)
  let grid = case four {
    True ->
      raw_grid
      |> dict.insert(#(cx, cy), "#")
      |> dict.insert(#(cx - 1, cy), "#")
      |> dict.insert(#(cx + 1, cy), "#")
      |> dict.insert(#(cx, cy - 1), "#")
      |> dict.insert(#(cx, cy + 1), "#")
      |> dict.insert(#(cx - 1, cy - 1), "@")
      |> dict.insert(#(cx + 1, cy - 1), "@")
      |> dict.insert(#(cx - 1, cy + 1), "@")
      |> dict.insert(#(cx + 1, cy + 1), "@")
    False -> raw_grid
  }
  let pois = collect_pois(grid)
  case four {
    False ->
      case find_start(pois) {
        Ok(s) -> run_solve(grid, pois, s, all_bits(pois))
        Error(_) -> 0
      }
    True -> {
      let starts = find_starts(pois)
      let goal = all_bits(pois)
      let zone_members = list.map(starts, fn(s) { flood_members(grid, pois, s) })
      let start_t = case starts {
        [a, b, c, d] -> #(a, b, c, d)
        _ -> #(0, 0, 0, 0)
      }
      let #(best, _) = joint_dp(grid, pois, start_t, 0, goal, zone_members, dict.new())
      best
    }
  }
}

fn build_grid(rows: List(String)) -> dict.Dict(#(Int, Int), String) {
  rows
  |> list.index_map(fn(row, y) {
    string.to_graphemes(row)
    |> list.index_map(fn(c, x) { #(#(x, y), c) })
  })
  |> list.flatten()
  |> dict.from_list
}

fn collect_pois(grid: dict.Dict(#(Int, Int), String)) -> List(Poi) {
  dict.fold(grid, [], fn(acc, pos, c) {
    case c {
      "@" -> [Poi(pos.0, pos.1, ""), ..acc]
      _ -> case is_lower(c) {
        True -> [Poi(pos.0, pos.1, c), ..acc]
        False -> acc
      }
    }
  })
  |> list.sort(fn(a, b) { int.compare(a.y * 10000 + a.x, b.y * 10000 + b.x) })
}

fn at(l: List(a), i: Int) -> Result(a, Nil) {
  case l {
    [] -> Error(Nil)
    [x, ..rest] ->
      case i {
        0 -> Ok(x)
        _ -> at(rest, i - 1)
      }
  }
}

fn find_start(pois: List(Poi)) -> Result(Int, Nil) {
  pois
  |> list.index_map(fn(p, i) { #(p, i) })
  |> list.filter(fn(e) { e.0.ch == "" })
  |> list.map(fn(e) { e.1 })
  |> list.first
}

fn find_starts(pois: List(Poi)) -> List(Int) {
  pois
  |> list.index_map(fn(p, i) { #(p, i) })
  |> list.filter(fn(e) { e.0.ch == "" })
  |> list.map(fn(e) { e.1 })
}

fn char_code(g: String) -> Int {
  case util.string_to_codes(g) {
    [n, ..] -> n
    [] -> 0
  }
}

fn is_lower(g: String) -> Bool {
  let n = char_code(g)
  n >= 97 && n <= 122
}

fn is_upper(g: String) -> Bool {
  let n = char_code(g)
  n >= 65 && n <= 90
}

fn pow2(i: Int) -> Int {
  int.bitwise_shift_left(1, i)
}

fn idx_of(c: String) -> Int {
  char_code(c) - 97
}

fn key_bit(c: String) -> Int {
  pow2(idx_of(c))
}

fn all_bits(pois: List(Poi)) -> Int {
  list.fold(pois, 0, fn(acc, p) {
    case p.ch {
      "" -> acc
      c -> acc + key_bit(c)
    }
  })
}

// Two-pile constant-time queue: pop from front, push reversed into back.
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

fn nbrs(x: Int, y: Int) -> List(#(Int, Int)) {
  [#(x - 1, y), #(x + 1, y), #(x, y - 1), #(x, y + 1)]
}

fn passable(grid: dict.Dict(#(Int, Int), String), pos: #(Int, Int), mask: Int) -> Bool {
  case dict.get(grid, pos) {
    Ok(c) ->
      case is_upper(c) {
        True -> int.bitwise_and(mask, pow2(char_code(c) - 65)) != 0
        False -> c != "#"
      }
    Error(_) -> False
  }
}



fn run_solve(
  grid: dict.Dict(#(Int, Int), String),
  pois: List(Poi),
  start: Int,
  goal: Int,
) -> Int {
  let #(best, _) = solve_dp(grid, pois, start, 0, goal, dict.new())
  best
}

fn solve_dp(
  grid: dict.Dict(#(Int, Int), String),
  pois: List(Poi),
  u: Int,
  mask: Int,
  goal: Int,
  memo: dict.Dict(#(Int, Int), Int),
) -> #(Int, dict.Dict(#(Int, Int), Int)) {
  case mask == goal {
    True -> #(0, memo)
    False ->
      case dict.get(memo, #(u, mask)) {
        Ok(v) -> #(v, memo)
        Error(_) -> {
          let u_p = case at(pois, u) {
            Ok(p) -> p
            Error(_) -> Poi(0, 0, "")
          }
          let #(dists, _) = bfs_all(grid, u_p, pois, mask, goal)
          let pois_list = list.index_map(pois, fn(p, i) { #(p, i) })
          let #(best, memo2) =
            dp_inner(grid, pois, pois_list, mask, goal, 1_000_000_000, memo, dists)
          #(best, dict.insert(memo2, #(u, mask), best))
        }
      }
  }
}

fn dp_inner(
  grid: dict.Dict(#(Int, Int), String),
  pois: List(Poi),
  entries: List(#(Poi, Int)),
  mask: Int,
  goal: Int,
  best: Int,
  memo: dict.Dict(#(Int, Int), Int),
  dists: dict.Dict(Int, Int),
) -> #(Int, dict.Dict(#(Int, Int), Int)) {
  case entries {
    [] -> #(best, memo)
    [#(poi, v), ..rest] -> {
      case poi.ch {
        "" -> dp_inner(grid, pois, rest, mask, goal, best, memo, dists)
        c -> {
          let abit = key_bit(c)
          case int.bitwise_and(mask, abit) != 0 {
            True -> dp_inner(grid, pois, rest, mask, goal, best, memo, dists)
            False ->
              case int.bitwise_and(goal, abit) == 0 {
                True -> dp_inner(grid, pois, rest, mask, goal, best, memo, dists)
                False ->
                  case dict.get(dists, v) {
                    Error(_) ->
                      dp_inner(grid, pois, rest, mask, goal, best, memo, dists)
                    Ok(d) -> {
                      let #(r, memo2) =
                        solve_dp(grid, pois, v, int.bitwise_or(mask, abit), goal, memo)
                      let cand = d + r
                      let best2 = int.min(best, cand)
                      dp_inner(grid, pois, rest, mask, goal, best2, memo2, dists)
                    }
                  }
              }
          }
        }
      }
    }
  }
}

// Single BFS from u_p returning distances to every POI reachable under mask.
fn bfs_all(
  grid: dict.Dict(#(Int, Int), String),
  u_p: Poi,
  pois: List(Poi),
  mask: Int,
  goal: Int,
) -> #(dict.Dict(Int, Int), Nil) {
  let pos_idx =
    list.index_map(pois, fn(p, i) { #(#(p.x, p.y), #(i, p.ch)) })
    |> dict.from_list
  let remaining =
    list.fold(list.index_map(pois, fn(p, i) { #(p, i) }), 0, fn(acc, e) {
      let #(p, _) = e
      case p.ch {
        "" -> acc
        c ->
          case
            int.bitwise_and(goal, key_bit(c)) != 0
            && int.bitwise_and(mask, key_bit(c)) == 0
          {
            True -> acc + 1
            False -> acc
          }
      }
    })
  let seen = dict.insert(dict.new(), #(u_p.x, u_p.y), True)
  let dists = dict.new()
  let q = Queue([#(u_p.x, u_p.y, 0)], [])
  bfs_walk(grid, pos_idx, mask, goal, q, seen, dists, remaining)
}

fn bfs_walk(
  grid: dict.Dict(#(Int, Int), String),
  pos_idx: dict.Dict(#(Int, Int), #(Int, String)),
  mask: Int,
  goal: Int,
  q: Queue(#(Int, Int, Int)),
  seen: dict.Dict(#(Int, Int), Bool),
  dists: dict.Dict(Int, Int),
  remaining: Int,
) -> #(dict.Dict(Int, Int), Nil) {
  case remaining {
    0 -> #(dists, Nil)
    _ ->
      case pop_next(q) {
        Error(_) -> #(dists, Nil)
        Ok(#(#(x, y, d), q2)) -> {
          let #(dists2, remaining2) = case dict.get(pos_idx, #(x, y)) {
            Ok(#(i, ch)) ->
              case dict.get(dists, i) {
                Ok(_) -> #(dists, remaining)
                Error(_) -> {
                  let counts = case ch {
                    "" -> 0
                    c ->
                      case
                        int.bitwise_and(goal, key_bit(c)) != 0
                        && int.bitwise_and(mask, key_bit(c)) == 0
                      {
                        True -> 1
                        False -> 0
                      }
                  }
                  #(dict.insert(dists, i, d), remaining - counts)
                }
              }
            Error(_) -> #(dists, remaining)
          }
          let fresh =
            nbrs(x, y)
            |> list.filter(fn(n) {
              case dict.get(seen, n) {
                Ok(_) -> False
                Error(_) -> passable(grid, n, mask)
              }
            })
          let seen2 =
            list.fold(fresh, seen, fn(acc, n) { dict.insert(acc, n, True) })
          let pushed = list.map(fresh, fn(n) { #(n.0, n.1, d + 1) })
          bfs_walk(grid, pos_idx, mask, goal, enqueue(q2, pushed), seen2, dists2, remaining2)
        }
      }
  }
}

fn flood_members(
  grid: dict.Dict(#(Int, Int), String),
  pois: List(Poi),
  start: Int,
) -> List(Int) {
  let p = case at(pois, start) {
    Ok(p) -> p
    Error(_) -> Poi(0, 0, "")
  }
  let pos_idx =
    list.index_map(pois, fn(p, i) { #(#(p.x, p.y), i) })
    |> dict.from_list
  let seen = dict.insert(dict.new(), #(p.x, p.y), True)
  let q = Queue([#(p.x, p.y)], [])
  flood_members_walk(grid, pos_idx, pois, q, seen, [])
}

fn flood_members_walk(
  grid: dict.Dict(#(Int, Int), String),
  pos_idx: dict.Dict(#(Int, Int), Int),
  pois: List(Poi),
  q: Queue(#(Int, Int)),
  seen: dict.Dict(#(Int, Int), Bool),
  acc: List(Int),
) -> List(Int) {
  case pop_next(q) {
    Error(_) -> acc
    Ok(#(pos, q2)) -> {
      let #(x, y) = pos
      let acc2 = case dict.get(pos_idx, #(x, y)) {
        Ok(i) ->
          case at(pois, i) {
            Ok(poi) ->
              case is_lower(poi.ch) {
                True -> [i, ..acc]
                False -> acc
              }
            Error(_) -> acc
          }
        Error(_) -> acc
      }
      let all_mask = 67108863
      let fresh =
        nbrs(x, y)
        |> list.filter(fn(n) { passable(grid, n, all_mask) })
        |> list.filter(fn(n) {
          case dict.get(seen, n) {
            Ok(_) -> False
            Error(_) -> True
          }
        })
      let seen2 =
        list.fold(fresh, seen, fn(acc2, n) { dict.insert(acc2, n, True) })
      flood_members_walk(grid, pos_idx, pois, enqueue(q2, fresh), seen2, acc2)
    }
  }
}

fn joint_dp(
  grid: dict.Dict(#(Int, Int), String),
  pois: List(Poi),
  t: #(Int, Int, Int, Int),
  mask: Int,
  goal: Int,
  zones: List(List(Int)),
  memo: dict.Dict(#(#(Int, Int, Int, Int), Int), Int),
) -> #(Int, dict.Dict(#(#(Int, Int, Int, Int), Int), Int)) {
  case mask == goal {
    True -> #(0, memo)
    False ->
      case dict.get(memo, #(t, mask)) {
        Ok(v) -> #(v, memo)
        Error(_) -> {
          let #(best, memo2) =
            joint_inner(grid, pois, t, mask, goal, zones, 1_000_000_000, memo, 0)
          #(best, dict.insert(memo2, #(t, mask), best))
        }
      }
  }
}

fn tuple_set(t: #(Int, Int, Int, Int), r: Int, v: Int) -> #(Int, Int, Int, Int) {
  case r {
    0 -> #(v, t.1, t.2, t.3)
    1 -> #(t.0, v, t.2, t.3)
    2 -> #(t.0, t.1, v, t.3)
    _ -> #(t.0, t.1, t.2, v)
  }
}

fn tuple_get(t: #(Int, Int, Int, Int), r: Int) -> Int {
  case r {
    0 -> t.0
    1 -> t.1
    2 -> t.2
    _ -> t.3
  }
}

fn joint_inner(
  grid: dict.Dict(#(Int, Int), String),
  pois: List(Poi),
  t: #(Int, Int, Int, Int),
  mask: Int,
  goal: Int,
  zones: List(List(Int)),
  best: Int,
  memo: dict.Dict(#(#(Int, Int, Int, Int), Int), Int),
  r: Int,
) -> #(Int, dict.Dict(#(#(Int, Int, Int, Int), Int), Int)) {
  case r >= list.length(zones) {
    True -> #(best, memo)
    False -> {
      let members = case at(zones, r) {
        Ok(m) -> m
        Error(_) -> []
      }
      let u_r = tuple_get(t, r)
      let u_p = case at(pois, u_r) {
        Ok(p) -> p
        Error(_) -> Poi(0, 0, "")
      }
      // Indices of this robot's keys not yet collected.
      let active =
        list.filter(members, fn(m) {
          case at(pois, m) {
            Ok(p) ->
              case int.bitwise_and(mask, key_bit(p.ch)) == 0 {
                True -> True
                False -> False
              }
            Error(_) -> False
          }
        })
      case active {
        [] -> joint_inner(grid, pois, t, mask, goal, zones, best, memo, r + 1)
        _ -> {
          let #(dists, _) = bfs_members(grid, u_p, pois, mask, active)
          let #(best2, memo2) =
            joint_candidates(grid, pois, t, mask, goal, zones, r, active, best, memo, dists)
          joint_inner(grid, pois, t, mask, goal, zones, best2, memo2, r + 1)
        }
      }
    }
  }
}

fn joint_candidates(
  grid: dict.Dict(#(Int, Int), String),
  pois: List(Poi),
  t: #(Int, Int, Int, Int),
  mask: Int,
  goal: Int,
  zones: List(List(Int)),
  r: Int,
  active: List(Int),
  best: Int,
  memo: dict.Dict(#(#(Int, Int, Int, Int), Int), Int),
  dists: dict.Dict(Int, Int),
) -> #(Int, dict.Dict(#(#(Int, Int, Int, Int), Int), Int)) {
  case active {
    [] -> #(best, memo)
    [v, ..rest] -> {
      let p = case at(pois, v) {
        Ok(p) -> p
        Error(_) -> Poi(0, 0, "")
      }
      let abit = key_bit(p.ch)
      case dict.get(dists, v) {
        Error(_) ->
          joint_candidates(grid, pois, t, mask, goal, zones, r, rest, best, memo, dists)
        Ok(d) -> {
          let t2 = tuple_set(t, r, v)
          let mask2 = int.bitwise_or(mask, abit)
          let #(rr, memo2) = joint_dp(grid, pois, t2, mask2, goal, zones, memo)
          let cand = d + rr
          let best2 = int.min(best, cand)
          joint_candidates(grid, pois, t, mask, goal, zones, r, rest, best2, memo2, dists)
        }
      }
    }
  }
}

// BFS from u_p with mask; returns distances only to the given poi indices,
// stopping once all of them are found.
fn bfs_members(
  grid: dict.Dict(#(Int, Int), String),
  u_p: Poi,
  pois: List(Poi),
  mask: Int,
  targets: List(Int),
) -> #(dict.Dict(Int, Int), Nil) {
  let pos_idx =
    list.index_map(pois, fn(p, i) { #(#(p.x, p.y), i) })
    |> dict.from_list
  let target_set = dict.from_list(list.map(targets, fn(i) { #(i, True) }))
  let remaining = list.length(targets)
  let seen = dict.insert(dict.new(), #(u_p.x, u_p.y), True)
  let q = Queue([#(u_p.x, u_p.y, 0)], [])
  bfs_members_walk(grid, pos_idx, target_set, mask, q, seen, dict.new(), remaining)
}

fn bfs_members_walk(
  grid: dict.Dict(#(Int, Int), String),
  pos_idx: dict.Dict(#(Int, Int), Int),
  target_set: dict.Dict(Int, Bool),
  mask: Int,
  q: Queue(#(Int, Int, Int)),
  seen: dict.Dict(#(Int, Int), Bool),
  dists: dict.Dict(Int, Int),
  remaining: Int,
) -> #(dict.Dict(Int, Int), Nil) {
  case remaining {
    0 -> #(dists, Nil)
    _ ->
      case pop_next(q) {
        Error(_) -> #(dists, Nil)
        Ok(#(#(x, y, d), q2)) -> {
          let #(dists2, remaining2) = case dict.get(pos_idx, #(x, y)) {
            Ok(i) ->
              case dict.get(target_set, i) {
                Ok(_) ->
                  case dict.get(dists, i) {
                    Ok(_) -> #(dists, remaining)
                    Error(_) -> #(dict.insert(dists, i, d), remaining - 1)
                  }
                Error(_) -> #(dists, remaining)
              }
            Error(_) -> #(dists, remaining)
          }
          let fresh =
            nbrs(x, y)
            |> list.filter(fn(n) {
              case dict.get(seen, n) {
                Ok(_) -> False
                Error(_) -> passable(grid, n, mask)
              }
            })
          let seen2 =
            list.fold(fresh, seen, fn(acc, n) { dict.insert(acc, n, True) })
          let pushed = list.map(fresh, fn(n) { #(n.0, n.1, d + 1) })
          bfs_members_walk(
            grid,
            pos_idx,
            target_set,
            mask,
            enqueue(q2, pushed),
            seen2,
            dists2,
            remaining2,
          )
        }
      }
  }
}
