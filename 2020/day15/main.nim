import std/[strutils, sequtils, tables]

let starts = stdin.readAll().strip().split(',').mapIt(parseInt(strip it))

proc nthNumber(n: int): int =
  var lastSpoken = initTable[int, int]()
  var turn = 0
  var last = 0
  for i, s in starts:
    inc turn
    if i < starts.len - 1:
      lastSpoken[s] = turn
    last = s
  # if n <= len(starts)
  if n <= starts.len:
    return starts[n - 1]
  var current = last
  while turn < n:
    inc turn
    if current in lastSpoken:
      let diff = turn - 1 - lastSpoken[current]
      lastSpoken[current] = turn - 1
      current = diff
    else:
      lastSpoken[current] = turn - 1
      current = 0
  current

echo "part1 ", nthNumber(2020)
echo "part2 ", nthNumber(30000000)
