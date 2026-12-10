import std/[strutils, sequtils, algorithm, tables]

let raw = stdin.readAll().strip().splitLines().mapIt(parseInt(strip it))
var adapters = raw
let device = adapters.max + 3
adapters.add 0
adapters.add device
adapters.sort()

var ones, threes = 0
for i in 1 ..< adapters.len:
  let d = adapters[i] - adapters[i - 1]
  if d == 1: inc ones
  elif d == 3: inc threes
echo "part1 ", ones * threes

# part 2: count arrangements via DP over sorted adapters
var ways = initTable[int, int]()
ways[0] = 1
for a in adapters[1 ..< adapters.len]:
  ways[a] = ways.getOrDefault(a - 1, 0) + ways.getOrDefault(a - 2, 0) + ways.getOrDefault(a - 3, 0)
echo "part2 ", ways[device]
