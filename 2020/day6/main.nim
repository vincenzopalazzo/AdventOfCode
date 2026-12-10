import std/[strutils, sets, sequtils]

let groups = stdin.readAll().strip().split("\n\n")
var sum1, sum2 = 0
for g in groups:
  let lines = g.strip().splitLines().mapIt(strip it).filterIt(it != "")
  var unionSet = initHashSet[char]()
  for line in lines:
    for c in line: unionSet.incl c
  sum1 += unionSet.len
  var inter = initHashSet[char]()
  for c in lines[0]: inter.incl c
  for line in lines[1 ..< lines.len]:
    var s = initHashSet[char]()
    for c in line: s.incl c
    inter = inter * s
  sum2 += inter.len
echo "part1 ", sum1
echo "part2 ", sum2
