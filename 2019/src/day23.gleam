// 2019 Day 23: Category Six

import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option}
import gleam/string
import intcode
import util

fn push_queue(
  queues: Dict(Int, List(#(Int, Int))),
  dest: Int,
  packet: #(Int, Int),
) -> Dict(Int, List(#(Int, Int))) {
  let q = case dict.get(queues, dest) {
    Ok(v) -> v
    Error(_) -> []
  }
  dict.insert(queues, dest, list.append(q, [packet]))
}

fn dispatch(
  triple: List(Int),
  queues: Dict(Int, List(#(Int, Int))),
  inflight: Int,
  part1: Int,
  nat_last: Option(#(Int, Int)),
  sent: Int,
) -> #(Dict(Int, List(#(Int, Int))), Int, Int, Option(#(Int, Int)), Int) {
  case triple {
    [255, x, y] -> #(
      queues,
      inflight,
      case part1 >= 0 {
        True -> part1
        False -> y
      },
      option.Some(#(x, y)),
      sent + 1,
    )
    [dest, x, y] -> #(push_queue(queues, dest, #(x, y)), inflight + 1, part1, nat_last, sent + 1)
    _ -> #(queues, inflight, part1, nat_last, sent)
  }
}

fn dispatch_all(
  outs: List(Int),
  queues: Dict(Int, List(#(Int, Int))),
  inflight: Int,
  part1: Int,
  nat_last: Option(#(Int, Int)),
  sent: Int,
) -> #(Dict(Int, List(#(Int, Int))), Int, Int, Option(#(Int, Int)), Int) {
  case outs {
    [a, b, c, ..rest] -> {
      let #(q2, inflight2, p1_2, nat2, sent2) =
        dispatch([a, b, c], queues, inflight, part1, nat_last, sent)
      dispatch_all(rest, q2, inflight2, p1_2, nat2, sent2)
    }
    _ -> #(queues, inflight, part1, nat_last, sent)
  }
}

fn step_collect(
  machine: intcode.Machine,
  outs: List(Int),
  steps: Int,
) -> #(intcode.Step, List(Int)) {
  case steps > 10_000_000 {
    True -> #(intcode.StepError(machine), outs)
    False ->
      case intcode.step(machine) {
        intcode.StepOutput(v, m2) -> step_collect(m2, list.append(outs, [v]), steps + 1)
        s -> #(s, outs)
      }
  }
}

// Execute one machine until it blocks on input or halts.
fn run_to_block(
  machine: intcode.Machine,
  queues: Dict(Int, List(#(Int, Int))),
  inflight: Int,
  part1: Int,
  nat_last: Option(#(Int, Int)),
) -> #(intcode.Step, Dict(Int, List(#(Int, Int))), Int, Int, Option(#(Int, Int)), Int) {
  let #(s, outs) = step_collect(machine, [], 0)
  let #(queues2, inflight2, part1_2, nat2, sent) =
    dispatch_all(outs, queues, inflight, part1, nat_last, 0)
  #(s, queues2, inflight2, part1_2, nat2, sent)
}

fn finish(s: intcode.Step, fed: intcode.Machine) -> intcode.Machine {
  case s {
    intcode.StepInput(m) -> m
    intcode.StepHalted(_) -> fed
    intcode.StepError(m) -> m
    intcode.StepOutput(_, m) -> m
  }
}

// Feed one input, run the machine to its next blocking point, and dispatch
// any packets it produces. This keeps "the network is idle" honest: a
// computer that was just given a packet (e.g. 0 receiving the NAT packet)
// executes its response within the same round, so the idle check can't fire
// while a machine still has unexecuted work behind a consumed input.
fn feed_and_run(
  fed: intcode.Machine,
  queues: Dict(Int, List(#(Int, Int))),
  owed: Dict(Int, Int),
  inflight: Int,
  part1: Int,
  nat_last: Option(#(Int, Int)),
  sent_base: Int,
) -> #(intcode.Machine, Dict(Int, List(#(Int, Int))), Dict(Int, Int), Int, Int, Option(#(Int, Int)), Int) {
  let #(s2, q2, infl2, p1b, natb, sent) = run_to_block(fed, queues, inflight, part1, nat_last)
  let m2 = finish(s2, fed)
  #(m2, q2, owed, infl2, p1b, natb, sent_base + sent)
}

// Advance one network participant: execute all pending instructions, then
// feed exactly one input (the owed Y, else the head of its queue as X, else -1).
fn activate(
  id: Int,
  machine: intcode.Machine,
  queues: Dict(Int, List(#(Int, Int))),
  owed: Dict(Int, Int),
  inflight: Int,
  part1: Int,
  nat_last: Option(#(Int, Int)),
) -> #(intcode.Machine, Dict(Int, List(#(Int, Int))), Dict(Int, Int), Int, Int, Option(#(Int, Int)), Int) {
  let #(s, queues2, inflight2, part1_2, nat2, sent) =
    run_to_block(machine, queues, inflight, part1, nat_last)
  case s {
    intcode.StepInput(blocked) ->
      case dict.get(owed, id) {
        Ok(y) -> {
          let fed = intcode.feed(blocked, y)
          feed_and_run(
            fed,
            queues2,
            dict.delete(owed, id),
            inflight2,
            part1_2,
            nat2,
            sent,
          )
        }
        Error(_) ->
          case dict.get(queues2, id) {
            Ok([#(x, y), ..rest]) -> {
              let fed = intcode.feed(blocked, x)
              feed_and_run(
                fed,
                dict.insert(queues2, id, rest),
                dict.insert(owed, id, y),
                inflight2 - 1,
                part1_2,
                nat2,
                sent,
              )
            }
            _ -> {
              let fed = intcode.feed(blocked, -1)
              feed_and_run(fed, queues2, owed, inflight2, part1_2, nat2, sent)
            }
          }
      }
    intcode.StepHalted(_) -> #(machine, queues2, owed, inflight2, part1_2, nat2, sent)
    intcode.StepError(_) -> #(machine, queues2, owed, inflight2, part1_2, nat2, sent)
    intcode.StepOutput(_, m2) -> activate(id, m2, queues2, owed, inflight2, part1_2, nat2)
  }
}

fn main_run() -> Nil {
  let path = case util.argv() {
    [p, ..] -> p
    [] -> "inputs/aoc2019_day23.in"
  }
  let text = util.read_text(path)
  let program =
    string.trim(text)
    |> string.split(",")
    |> list.filter_map(int.parse)

  let machines =
    list.fold(util.range(0, 49), dict.new(), fn(acc, i) {
      let m = intcode.start(intcode.from_list(program))
      case intcode.step(m) {
        intcode.StepInput(mi) -> dict.insert(acc, i, intcode.feed(mi, i))
        _ -> dict.insert(acc, i, m)
      }
    })

  loop(machines, dict.new(), dict.new(), 0, -1, option.None, [], -1, 0)
}

fn loop(
  machines: Dict(Int, intcode.Machine),
  queues: Dict(Int, List(#(Int, Int))),
  owed: Dict(Int, Int),
  inflight: Int,
  part1: Int,
  nat_last: Option(#(Int, Int)),
  nat_deliveries: List(Int),
  part2: Int,
  iterations: Int,
) -> Nil {
  case iterations > 4_000_000 || part2 >= 0 {
    True -> {
      io.println("part1: " <> int.to_string(part1))
      io.println("part2: " <> int.to_string(part2))
      Nil
    }
    False -> {
      let #(machines2, queues2, owed2, inflight2, part1_2, nat2, sent_round) =
        list.fold(
          util.range(0, 49),
          #(machines, queues, owed, inflight, part1, nat_last, 0),
          fn(acc, id) {
            let #(mach, qs, ow, infl, p1, nat, sent) = acc
            case dict.get(mach, id) {
              Ok(m) -> {
                let #(m2, q2, ow2, infl2, p1_2, nat2, sent2) = activate(id, m, qs, ow, infl, p1, nat)
                #(dict.insert(mach, id, m2), q2, ow2, infl2, p1_2, nat2, sent + sent2)
              }
              Error(_) -> acc
            }
          },
        )

      let idle =
        sent_round == 0 && inflight2 == 0 && all_queues_empty(queues2) && list.is_empty(dict.keys(owed2))
      case idle {
        True ->
          case nat2, list.last(nat_deliveries) {
            option.Some(#(x, y)), Ok(prev) ->
              case prev == y {
                True ->
                  loop(
                    machines2,
                    dict.insert(queues2, 0, [#(x, y)]),
                    owed2,
                    inflight2 + 1,
                    part1_2,
                    nat2,
                    list.append(nat_deliveries, [y]),
                    y,
                    iterations + 1,
                  )
                False ->
                  loop(
                    machines2,
                    dict.insert(queues2, 0, [#(x, y)]),
                    owed2,
                    inflight2 + 1,
                    part1_2,
                    nat2,
                    list.append(nat_deliveries, [y]),
                    part2,
                    iterations + 1,
                  )
              }
            option.Some(#(x, y)), Error(_) ->
              loop(
                machines2,
                dict.insert(queues2, 0, [#(x, y)]),
                owed2,
                inflight2 + 1,
                part1_2,
                nat2,
                list.append(nat_deliveries, [y]),
                part2,
                iterations + 1,
              )
            _, _ -> loop(machines2, queues2, owed2, inflight2, part1_2, nat2, nat_deliveries, part2, iterations + 1)
          }
        False ->
          loop(machines2, queues2, owed2, inflight2, part1_2, nat2, nat_deliveries, part2, iterations + 1)
      }
    }
  }
}

fn all_lists_empty(xs: List(List(a))) -> Bool {
  case xs {
    [] -> True
    [x, ..rest] ->
      case x {
        [] -> all_lists_empty(rest)
        _ -> False
      }
  }
}

fn all_queues_empty(queues: Dict(Int, List(#(Int, Int)))) -> Bool {
  all_lists_empty(dict.values(queues))
}

pub fn main() -> Nil {
  main_run()
}
