// Shared Intcode VM for AoC 2019.

import gleam/dict.{type Dict}
import gleam/list

pub type Mem =
  Dict(Int, Int)

pub fn from_list(xs: List(Int)) -> Mem {
  xs
  |> list.index_map(fn(x, i) { #(i, x) })
  |> dict.from_list
}

pub fn get(mem: Mem, i: Int) -> Int {
  case dict.get(mem, i) {
    Ok(v) -> v
    Error(_) -> 0
  }
}

fn param(mem: Mem, ip: Int, k: Int, mode: Int, rb: Int) -> Int {
  let v = get(mem, ip + k)
  case mode {
    0 -> get(mem, v)
    1 -> v
    _ -> get(mem, rb + v)
  }
}

fn addr(mem: Mem, ip: Int, k: Int, mode: Int, rb: Int) -> Int {
  let v = get(mem, ip + k)
  case mode {
    2 -> rb + v
    _ -> v
  }
}

pub type RunResult {
  RunResult(mem: Mem, output: List(Int), halted: Bool)
}

pub fn run(mem: Mem, inputs: List(Int)) -> RunResult {
  loop(mem, 0, 0, inputs, [], 0)
}

fn loop(mem: Mem, ip: Int, rb: Int, inputs: List(Int), output: List(Int), steps: Int) -> RunResult {
  case steps > 50_000_000 {
    True -> RunResult(mem, list.reverse(output), False)
    False -> {
      let instr = get(mem, ip)
      let op = instr % 100
      let mode1 = instr / 100 % 10
      let mode2 = instr / 1000 % 10
      let mode3 = instr / 10000 % 10
      case op {
        1 -> {
          let a = param(mem, ip, 1, mode1, rb)
          let b = param(mem, ip, 2, mode2, rb)
          let t = addr(mem, ip, 3, mode3, rb)
          loop(dict.insert(mem, t, a + b), ip + 4, rb, inputs, output, steps + 1)
        }
        2 -> {
          let a = param(mem, ip, 1, mode1, rb)
          let b = param(mem, ip, 2, mode2, rb)
          let t = addr(mem, ip, 3, mode3, rb)
          loop(dict.insert(mem, t, a * b), ip + 4, rb, inputs, output, steps + 1)
        }
        3 -> {
          case inputs {
            [] -> RunResult(mem, list.reverse(output), False)
            [x, ..rest] -> {
              let t = addr(mem, ip, 1, mode1, rb)
              loop(dict.insert(mem, t, x), ip + 2, rb, rest, output, steps + 1)
            }
          }
        }
        4 -> {
          let v = param(mem, ip, 1, mode1, rb)
          loop(mem, ip + 2, rb, inputs, [v, ..output], steps + 1)
        }
        5 -> {
          let cond = param(mem, ip, 1, mode1, rb)
          case cond != 0 {
            True -> loop(mem, param(mem, ip, 2, mode2, rb), rb, inputs, output, steps + 1)
            False -> loop(mem, ip + 3, rb, inputs, output, steps + 1)
          }
        }
        6 -> {
          let cond = param(mem, ip, 1, mode1, rb)
          case cond == 0 {
            True -> loop(mem, param(mem, ip, 2, mode2, rb), rb, inputs, output, steps + 1)
            False -> loop(mem, ip + 3, rb, inputs, output, steps + 1)
          }
        }
        7 -> {
          let a = param(mem, ip, 1, mode1, rb)
          let b = param(mem, ip, 2, mode2, rb)
          let t = addr(mem, ip, 3, mode3, rb)
          let v = case a < b {
            True -> 1
            False -> 0
          }
          loop(dict.insert(mem, t, v), ip + 4, rb, inputs, output, steps + 1)
        }
        8 -> {
          let a = param(mem, ip, 1, mode1, rb)
          let b = param(mem, ip, 2, mode2, rb)
          let t = addr(mem, ip, 3, mode3, rb)
          let v = case a == b {
            True -> 1
            False -> 0
          }
          loop(dict.insert(mem, t, v), ip + 4, rb, inputs, output, steps + 1)
        }
        9 -> {
          let v = param(mem, ip, 1, mode1, rb)
          loop(mem, ip + 2, rb + v, inputs, output, steps + 1)
        }
        99 -> RunResult(mem, list.reverse(output), True)
        _ -> RunResult(mem, list.reverse(output), False)
      }
    }
  }
}

pub type Machine {
  Machine(mem: Mem, ip: Int, rb: Int, steps: Int)
}

pub type Step {
  StepOutput(Int, Machine)
  StepHalted(Mem)
  StepInput(Machine)
  StepError(Machine)
}

pub fn start(mem: Mem) -> Machine {
  Machine(mem, 0, 0, 0)
}

pub fn step(m: Machine) -> Step {
  case m.steps > 50_000_000 {
    True -> StepError(m)
    False -> {
      let Machine(mem, ip, rb, steps) = m
      let instr = get(mem, ip)
      let op = instr % 100
      let mode1 = instr / 100 % 10
      let mode2 = instr / 1000 % 10
      let mode3 = instr / 10000 % 10
      case op {
        1 -> advance(Machine(dict.insert(mem, addr(mem, ip, 3, mode3, rb), param(mem, ip, 1, mode1, rb) + param(mem, ip, 2, mode2, rb)), ip + 4, rb, steps))
        2 -> advance(Machine(dict.insert(mem, addr(mem, ip, 3, mode3, rb), param(mem, ip, 1, mode1, rb) * param(mem, ip, 2, mode2, rb)), ip + 4, rb, steps))
        3 -> StepInput(Machine(mem, ip, rb, steps))
        4 -> StepOutput(param(mem, ip, 1, mode1, rb), Machine(mem, ip + 2, rb, steps + 1))
        5 -> case param(mem, ip, 1, mode1, rb) != 0 {
          True -> advance(Machine(mem, param(mem, ip, 2, mode2, rb), rb, steps))
          False -> advance(Machine(mem, ip + 3, rb, steps))
        }
        6 -> case param(mem, ip, 1, mode1, rb) == 0 {
          True -> advance(Machine(mem, param(mem, ip, 2, mode2, rb), rb, steps))
          False -> advance(Machine(mem, ip + 3, rb, steps))
        }
        7 -> advance(Machine(dict.insert(mem, addr(mem, ip, 3, mode3, rb), case param(mem, ip, 1, mode1, rb) < param(mem, ip, 2, mode2, rb) {
          True -> 1
          False -> 0
        }), ip + 4, rb, steps))
        8 -> advance(Machine(dict.insert(mem, addr(mem, ip, 3, mode3, rb), case param(mem, ip, 1, mode1, rb) == param(mem, ip, 2, mode2, rb) {
          True -> 1
          False -> 0
        }), ip + 4, rb, steps))
        9 -> advance(Machine(mem, ip + 2, rb + param(mem, ip, 1, mode1, rb), steps))
        99 -> StepHalted(mem)
        _ -> StepError(m)
      }
    }
  }
}

fn advance(m: Machine) -> Step {
  step(Machine(m.mem, m.ip, m.rb, m.steps + 1))
}

pub fn feed(m: Machine, input: Int) -> Machine {
  let Machine(mem, ip, rb, steps) = m
  let instr = get(mem, ip)
  let mode1 = instr / 100 % 10
  let t = addr(mem, ip, 1, mode1, rb)
  Machine(dict.insert(mem, t, input), ip + 2, rb, steps + 1)
}
