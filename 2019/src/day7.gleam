import gleam/io
import gleam/list
import gleam/int
import gleam/string
import util
import intcode

pub fn main() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day7.in"
  }
  let text = util.read_text(path) |> string.trim
  let program =
    string.split(text, ",")
    |> list.filter_map(int.parse)

  let part1 = max_thruster(program, util.range(0, 4), False)
  let part2 = max_thruster(program, util.range(5, 9), True)

  io.println("part1: " <> int.to_string(part1))
  io.println("part2: " <> int.to_string(part2))
}

fn max_thruster(program: List(Int), phases: List(Int), feedback: Bool) -> Int {
  permutations(phases)
  |> list.map(fn(perm) {
    case feedback {
      False -> run_chain(program, perm, 0)
      True -> run_feedback(program, perm)
    }
  })
  |> list.fold(0, int.max)
}

fn run_chain(program: List(Int), phases: List(Int), signal: Int) -> Int {
  case phases {
    [] -> signal
    [phase, ..rest] -> {
      let out = intcode.run(intcode.from_list(program), [phase, signal]).output
      run_chain(program, rest, last_or(out, signal))
    }
  }
}

fn run_feedback(program: List(Int), phases: List(Int)) -> Int {
  let hists = list.map(phases, fn(_) { [] })
  feedback_loop(program, phases, hists, 0, 0)
}

fn feedback_loop(
  program: List(Int),
  phases: List(Int),
  hists: List(List(Int)),
  signal: Int,
  rounds: Int,
) -> Int {
  case rounds > 10000 {
    True -> signal
    False -> {
      let #(pairs2, sig2, halted) =
        step_all(program, list.zip(phases, hists), signal)
      let hists2 = list.map(pairs2, fn(pair) { pair.1 })
      case halted {
        True -> sig2
        False -> feedback_loop(program, phases, hists2, sig2, rounds + 1)
      }
    }
  }
}

fn step_all(
  program: List(Int),
  pairs: List(#(Int, List(Int))),
  signal: Int,
) -> #(List(#(Int, List(Int))), Int, Bool) {
  case pairs {
    [] -> #([], signal, False)
    [#(phase, hist), ..rest] -> {
      let r = intcode.run(intcode.from_list(program), list.append([phase], list.append(hist, [signal])))
      let sig2 = last_or(r.output, signal)
      let hist2 = list.append(hist, [signal])
      let #(rest2, sig3, halt_rest) = step_all(program, rest, sig2)
      #([#(phase, hist2), ..rest2], sig3, halt_rest || r.halted)
    }
  }
}

fn last_or(xs: List(Int), default: Int) -> Int {
  case xs {
    [] -> default
    [x] -> x
    [_, ..rest] -> last_or(rest, default)
  }
}

fn permutations(xs: List(Int)) -> List(List(Int)) {
  case xs {
    [] -> [[]]
    _ ->
      list.flat_map(xs, fn(x) {
        let rest = list.filter(xs, fn(y) { y != x })
        list.map(permutations(rest), fn(p) { [x, ..p] })
      })
  }
}
