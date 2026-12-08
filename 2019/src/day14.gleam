// 2019 Day 14: Space Stoichiometry

import gleam/io
import gleam/int
import gleam/list
import gleam/string
import gleam/dict.{type Dict}
import util

pub type Reaction =
  #(List(#(Int, String)), Int)

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day14.in"
  }
  let text = util.read_text(path) |> string.trim
  let reactions = parse(text)
  io.println("part1: " <> int.to_string(ore_for(reactions, 1)))
  io.println("part2: " <> int.to_string(max_fuel(reactions, 1_000_000_000_000)))
}

fn parse(text: String) -> Dict(String, Reaction) {
  string.split(text, "\n")
  |> list.fold(dict.new(), fn(acc, line) {
      case string.split(line, "=>") {
        [inp, out] -> {
          let assert [ochem] =
            string.split(string.trim(out), " ")
            |> list.reverse
            |> list.take(1)
          let assert [oqty] =
            string.split(string.trim(out), " ")
            |> list.take(1)
          let oq = int.parse(oqty) |> unwrap_ok(1)
          let inputs =
            string.split(string.trim(inp), ",")
            |> list.filter_map(fn(part) {
                case string.split(string.trim(part), " ") {
                  [q, c] -> case int.parse(q) {
                    Ok(n) -> Ok(#(n, c))
                    _ -> Error(Nil)
                  }
                  _ -> Error(Nil)
                }
              })
          dict.insert(acc, ochem, #(inputs, oq))
        }
        _ -> acc
      }
    })
}

fn unwrap_ok(r: Result(Int, a), default: Int) -> Int {
  case r {
    Ok(v) -> v
    Error(_) -> default
  }
}

// Returns (ore_needed, leftover_inventory)
fn produce(reactions: Dict(String, Reaction), chem: String, need: Int, inv: Dict(String, Int)) -> #(Int, Dict(String, Int)) {
  case chem {
    "ORE" -> #(need, inv)
    _ -> {
      let have = case dict.get(inv, chem) {
        Ok(v) -> v
        Error(_) -> 0
      }
      case need <= have {
        True -> #(0, dict.insert(inv, chem, have - need))
        False -> {
          let short = need - have
          let assert Ok(#(inputs, out_qty)) = dict.get(reactions, chem)
          let times = short / out_qty + case short % out_qty == 0 {
            True -> 0
            False -> 1
          }
          let inv = dict.insert(inv, chem, have + times * out_qty - need)
          list.fold(inputs, #(0, inv), fn(acc, pair) {
            let #(q, c) = pair
            let #(ore1, inv1) = acc
            let #(ore2, inv2) = produce(reactions, c, q * times, inv1)
            #(ore1 + ore2, inv2)
          })
        }
      }
    }
  }
}

fn ore_for(reactions: Dict(String, Reaction), fuel: Int) -> Int {
  let #(ore, _) = produce(reactions, "FUEL", fuel, dict.new())
  ore
}

fn max_fuel(reactions: Dict(String, Reaction), ore_budget: Int) -> Int {
  // binary search the largest fuel n with ore_for(n) <= ore_budget
  var_from(0, 10_000_000_000, ore_budget, reactions)
}

fn var_from(lo: Int, hi: Int, ore_budget: Int, reactions: Dict(String, Reaction)) -> Int {
  case lo >= hi {
    True -> lo
    False -> {
      let mid = { lo + hi + 1 } / 2
      case ore_for(reactions, mid) <= ore_budget {
        True -> var_from(mid, hi, ore_budget, reactions)
        False -> var_from(lo, mid - 1, ore_budget, reactions)
      }
    }
  }
}
