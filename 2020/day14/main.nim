import std/[strutils, tables, sequtils]

type Mem = Table[int64, int64]

let input = stdin.readAll().strip().splitLines()

proc applyValueMask(mask: string, value: int64): int64 =
  var result = value
  for i, c in mask:
    let bit = 35 - i
    case c
    of '1': result = result or (1'i64 shl bit)
    of '0': result = result and not (1'i64 shl bit)
    else: discard
  result

# part 1
block:
  var mem = initTable[int64, int64]()
  var mask = ""
  for line in input:
    if line.startsWith("mask = "):
      mask = line[7 .. ^1].strip()
    else:
      let eq = line.find("mem[")
      let close = line.find(']')
      let address = parseInt line[eq + 4 ..< close]
      let value = parseInt line[line.find(" = ") + 3 .. ^1]
      mem[int64 address] = applyValueMask(mask, int64 value)
  var sum = 0'i64
  for _, v in mem: sum += v
  echo "part1 ", sum

# part 2
block:
  var mem = initTable[int64, int64]()
  var mask = ""
  for line in input:
    if line.startsWith("mask = "):
      mask = line[7 .. ^1].strip()
    else:
      let eq = line.find("mem[")
      let close = line.find(']')
      let address = parseInt line[eq + 4 ..< close]
      let value = int64 parseInt line[line.find(" = ") + 3 .. ^1]
      # apply address mask: 0 -> unchanged, 1 -> set, X -> floating
      var base = int64 address
      var floating: seq[int] = @[]
      for i, c in mask:
        let bit = 35 - i
        case c
        of '1': base = base or (1'i64 shl bit)
        of 'X': floating.add bit
        else: discard
      let combos = 1 shl floating.len
      for combo in 0 ..< combos:
        var a = base
        for j, bit in floating:
          if (combo and (1 shl j)) != 0:
            a = a or (1'i64 shl bit)
          else:
            a = a and not (1'i64 shl bit)
        mem[a] = value
  var sum = 0'i64
  for _, v in mem: sum += v
  echo "part2 ", sum
