import std/[strutils, sequtils]

type Instr = object
  op: string
  arg: int

let instrs = stdin.readAll().strip().splitLines().mapIt(block:
  let p = strip(it).split(' ')
  Instr(op: p[0], arg: parseInt p[1]))

proc run(instrs: var seq[Instr], fixIdx: int): (bool, int) =
  # returns (terminatedCleanly, acc); if fixIdx >= 0, flip that nop<->jmp
  var acc = 0
  var pc = 0
  var steps = 0
  let n = instrs.len
  while pc >= 0 and pc < n:
    if steps > n * 2: return (false, acc)
    inc steps
    var op = instrs[pc].op
    var arg = instrs[pc].arg
    if pc == fixIdx:
      if op == "nop": op = "jmp"
      elif op == "jmp": op = "nop"
    case op
    of "acc":
      acc += arg
      inc pc
    of "jmp":
      pc += arg
    of "nop":
      inc pc
    else: discard
  (pc == n, acc)

proc part1(): int =
  var seen = newSeq[bool](instrs.len)
  var acc = 0
  var pc = 0
  while pc >= 0 and pc < instrs.len:
    if seen[pc]: return acc
    seen[pc] = true
    case instrs[pc].op
    of "acc":
      acc += instrs[pc].arg
      inc pc
    of "jmp":
      pc += instrs[pc].arg
    of "nop":
      inc pc
    else: discard
  acc

proc part2(): int =
  var work = instrs
  for i in 0 ..< work.len:
    if work[i].op == "nop" or work[i].op == "jmp":
      let (ok, acc) = run(work, i)
      if ok: return acc
  -1

echo "part1 ", part1()
echo "part2 ", part2()
