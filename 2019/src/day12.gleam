import gleam/dict
import gleam/io
import gleam/int
import gleam/list
import gleam/string
import util

type Moon =
  #(Int, Int, Int, Int, Int, Int) // x y z vx vy vz

fn parse_moon(line: String) -> Result(Moon, Nil) {
  let t =
    line
    |> string.trim
    |> string.replace("<", "")
    |> string.replace(">", "")
  let parts = string.split(t, ",")
  case list.filter_map(parts, fn(p) {
      case string.split(string.trim(p), "=") {
        [_k, v] -> int.parse(string.trim(v))
        _ -> Error(Nil)
      }
    }) {
    [x, y, z] -> Ok(#(x, y, z, 0, 0, 0))
    _ -> Error(Nil)
  }
}

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day12.in"
  }
  let moons =
    util.read_text(path)
    |> string.split("\n")
    |> list.filter_map(fn(l) {
        case string.trim(l) {
          "" -> Error(Nil)
          t -> parse_moon(t)
        }
      })

  let state1000 = simulate(moons, 1000)
  let energy =
    list.map(state1000, fn(m) {
      let pot =
        int.absolute_value(m.0) + int.absolute_value(m.1) + int.absolute_value(m.2)
      let kin =
        int.absolute_value(m.3) + int.absolute_value(m.4) + int.absolute_value(m.5)
      pot * kin
    })
    |> list.fold(0, fn(acc, e) { acc + e })
  io.println("part1: " <> int.to_string(energy))

  let px = axis_period(moons, 0)
  let py = axis_period(moons, 1)
  let pz = axis_period(moons, 2)
  io.println("part2: " <> int.to_string(lcm(lcm(px, py), pz)))
}

fn simulate(moons: List(Moon), steps: Int) -> List(Moon) {
  case steps {
    0 -> moons
    _ -> simulate(step_once(moons), steps - 1)
  }
}

fn sign_of(d: Int) -> Int {
  case d {
    d if d > 0 -> 1
    d if d < 0 -> -1
    _ -> 0
  }
}

fn step_once(moons: List(Moon)) -> List(Moon) {
  let n = list.length(moons)
  let deltas = util.range(0, n - 1) |> list.map(fn(_) { #(0, 0, 0) })
  let deltas = apply_pairs(moons, deltas, 0, n - 1)
  list.index_map(moons, fn(m, i) {
    let assert [d] = list.drop(deltas, i) |> list.take(1)
    let vx = m.3 + d.0
    let vy = m.4 + d.1
    let vz = m.5 + d.2
    #(m.0 + vx, m.1 + vy, m.2 + vz, vx, vy, vz)
  })
}

fn apply_pairs(moons: List(Moon), deltas: List(#(Int, Int, Int)), i: Int, n: Int) -> List(#(Int, Int, Int)) {
  case i >= n {
    True -> deltas
    False -> {
      let deltas =
        list.fold(util.range(i + 1, n), deltas, fn(d_acc, j) {
          let assert [a] = list.drop(moons, i) |> list.take(1)
          let assert [b] = list.drop(moons, j) |> list.take(1)
          let sx = sign_of(b.0 - a.0)
          let sy = sign_of(b.1 - a.1)
          let sz = sign_of(b.2 - a.2)
          d_acc
          |> update_at(i, fn(d) { #(d.0 + sx, d.1 + sy, d.2 + sz) })
          |> update_at(j, fn(d) { #(d.0 - sx, d.1 - sy, d.2 - sz) })
        })
      apply_pairs(moons, deltas, i + 1, n)
    }
  }
}

fn update_at(deltas: List(#(Int, Int, Int)), idx: Int, f: fn(#(Int, Int, Int)) -> #(Int, Int, Int)) -> List(#(Int, Int, Int)) {
  list.index_map(deltas, fn(d, k) {
    case k == idx {
      True -> f(d)
      False -> d
    }
  })
}

fn lcm(a: Int, b: Int) -> Int {
  a / gcd(a, b) * b
}

fn gcd(a: Int, b: Int) -> Int {
  case b {
    0 -> a
    _ -> gcd(b, a % b)
  }
}

// First t > 0 at which the projection of the system on axis `axis`
// (0=x, 1=y, 2=z) equals the initial projection.
fn axis_period(moons: List(Moon), axis: Int) -> Int {
  let take = fn(m: Moon, a: Int) -> #(Int, Int) {
    case a {
      0 -> #(m.0, m.3)
      1 -> #(m.1, m.4)
      _ -> #(m.2, m.5)
    }
  }
  let initial = list.map(moons, fn(m) { take(m, axis) })
  find_period(moons, axis, initial, 1)
}

fn find_period(moons: List(Moon), axis: Int, initial: List(#(Int, Int)), t: Int) -> Int {
  let stepped = step_once(moons)
  let projected = list.map(stepped, fn(m) {
    case axis {
      0 -> #(m.0, m.3)
      1 -> #(m.1, m.4)
      _ -> #(m.2, m.5)
    }
  })
  case projected == initial {
    True -> t
    False -> find_period(stepped, axis, initial, t + 1)
  }
}
