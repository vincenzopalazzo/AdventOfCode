import std/[strutils, sequtils, algorithm]

proc seatId(pass: string): int =
  var id = 0
  for c in pass:
    id = id * 2 + (if c == 'B' or c == 'R': 1 else: 0)
  id

let ids = stdin.readAll().strip().splitLines().mapIt(seatId(strip it))
let maxId = ids.max
echo "part1 ", maxId

let sorted = ids.sorted
var part2 = -1
for i in 1 ..< sorted.len:
  if sorted[i] == sorted[i - 1] + 2:
    part2 = sorted[i] - 1
    break
echo "part2 ", part2
