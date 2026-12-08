import gleam/io
import gleam/list
import gleam/int
import gleam/float
import gleam/string
import util

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day10.in"
  }
  let grid = util.read_text(path) |> string.trim |> string.split("\n") |> list.map(string.to_graphemes)
  let asteroids =
    list.index_map(grid, fn(row, y) {
      list.index_map(row, fn(px, x) { case px {
        "#" -> [[x, y]]
        _ -> []
      } }) |> list.flatten
    }) |> list.flatten

  // Day 10 Part 1: number of asteroids the best station can detect.
  let scored = list.map(asteroids, fn(a) { #(a, count_visible(asteroids, a)) })
  let max_visible = list.fold(scored, 0, fn(acc, s) { int.max(acc, s.1) })
  io.println("part1: " <> int.to_string(max_visible))

  let station =
    list.fold(scored, #([0, 0], 0), fn(best, cur) {
      case cur.1 >= best.1 {
        True -> cur
        False -> best
      }
    }).0

  let order = vaporize(asteroids, station)
  let answer = case list.drop(order, 199) |> list.first {
    Ok(coord) -> {
      let assert [x, y] = coord
      x * 100 + y
    }
    _ -> 0
  }
  io.println("part2: " <> int.to_string(answer))
}

fn list_group(items: List(List(Int)), key: fn(List(Int)) -> String) -> List(#(String, List(List(Int)))) {
  let dict = list.fold(items, [], fn(acc: List(#(String, List(List(Int)))), item) {
    let k = key(item)
    case list.find(acc, fn(pair) { pair.0 == k }) {
      Ok(_) -> list.map(acc, fn(pair) {
        case pair.0 == k {
          True -> #(k, [item, ..pair.1])
          False -> pair
        }
      })
      Error(_) -> [#(k, [item]), ..acc]
    }
  })
  list.map(dict, fn(pair) { #(pair.0, list.reverse(pair.1)) })
}

fn count_visible(asteroids: List(List(Int)), here: List(Int)) -> Int {
  let assert [hx, hy] = here
  asteroids
  |> list.filter(fn(a) { a != here })
  |> list.map(fn(a) {
      let assert [ax, ay] = a
      reduce(ax - hx, ay - hy)
    })
  |> list.unique
  |> list.length
}

fn reduce(dx: Int, dy: Int) -> String {
  let g = gcd(int.absolute_value(dx), int.absolute_value(dy))
  int.to_string(dx / g) <> "," <> int.to_string(dy / g)
}

fn gcd(a: Int, b: Int) -> Int {
  case b {
    0 -> a
    _ -> gcd(b, a % b)
  }
}

fn dist2(a: List(Int), b: List(Int)) -> Int {
  let assert [ax, ay] = a
  let assert [bx, by] = b
  let dx = ax - bx
  let dy = ay - by
  dx * dx + dy * dy
}

fn angle(a: List(Int), station: List(Int)) -> Float {
  let assert [ax, ay] = a
  let assert [sx, sy] = station
  let a = util.atan2(int.to_float(ax - sx), 0.0 -. int.to_float(ay - sy))
  case a <. 0.0 {
    True -> a +. 6.283185307179586
    False -> a
  }
}

// Group asteroids by direction, sort each group by distance, then cycle
// clockwise from straight up vaporizing one per direction per round.
fn vaporize(asteroids: List(List(Int)), station: List(Int)) -> List(List(Int)) {
  let others = list.filter(asteroids, fn(a) { a != station })
  let groups =
    list_group(others, fn(a) {
      let assert [ax, ay] = a
      let assert [sx, sy] = station
      reduce(ax - sx, ay - sy)
    })
  let entries =
    list.map(groups, fn(pair) {
      let #(k, v) = pair
      let sorted = list.sort(v, fn(a, b) { int.compare(dist2(a, station), dist2(b, station)) })
      let a0 = case sorted {
        [f, ..] -> angle(f, station)
        [] -> 0.0
      }
      #(a0, k, sorted)
    })
  let sorted = list.sort(entries, fn(a, b) { float.compare(a.0, b.0) })
  round_robin(sorted, [])
}

fn round_robin(groups: List(#(Float, String, List(List(Int)))), acc: List(List(Int))) -> List(List(Int)) {
  let remaining = list.filter(groups, fn(g) {
    case g.2 {
      [_, ..] -> True
      [] -> False
    }
  })
  case remaining {
    [] -> list.reverse(acc)
    _ -> {
      let new_groups =
        list.map(remaining, fn(g) {
          case g.2 {
            [_, ..rest] -> #(g.0, g.1, rest)
            [] -> g
          }
        })
      let vaporized =
        list.map(remaining, fn(g) {
          let assert [next, ..] = g.2
          next
        })
      round_robin(new_groups, list.flatten([list.reverse(vaporized), acc]))
    }
  }
}
