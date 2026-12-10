import std/[strutils, sequtils, math]

let lines = stdin.readAll().strip().splitLines()
let timestamp = parseInt lines[0].strip()
let buses = lines[1].strip().split(',').mapIt(if it == "x": 0 else: parseInt it)

# part 1
var bestId = -1
var bestWait = int.high
for b in buses:
  if b == 0: continue
  let wait = (b - timestamp mod b) mod b
  if wait < bestWait:
    bestWait = wait
    bestId = b
echo "part1 ", bestId * bestWait

# part 2: CRT — find smallest t such that (t + i) % id == 0
# incremental sieving
var step: int64 = 1
var t: int64 = 0
for i, b in buses:
  if b == 0: continue
  let id = int64 b
  while (t + int64 i) mod id != 0:
    t += step
  step = step * id
echo "part2 ", t
