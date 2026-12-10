import std/[strutils, sequtils]

let input = stdin.readAll().strip()
let labels = input.mapIt(int(it.ord - '0'.ord))

# part 1: 100 moves, 9 cups
proc simulate(labels: seq[int], moves: int): seq[int] =
  # linked list via next array, labels 1..n
  let n = labels.len
  var next = newSeq[int](n + 1)
  var prev = labels[^1]
  for i, l in labels:
    if i + 1 < labels.len:
      next[l] = labels[i + 1]
    else:
      next[l] = labels[0]
  var current = labels[0]
  for _ in 0 ..< moves:
    let a = next[current]
    let b = next[a]
    let c = next[b]
    next[current] = next[c]
    # destination
    var dest = current - 1
    if dest < 1: dest = n
    while dest == a or dest == b or dest == c:
      dest -= 1
      if dest < 1: dest = n
    next[c] = next[dest]
    next[dest] = a
    current = next[current]
  # collect order after 1
  var order: seq[int] = @[]
  var cur = next[1]
  while cur != 1:
    order.add cur
    cur = next[cur]
  order

let order1 = simulate(labels, 100)
echo "part1 ", order1.mapIt($it).join("")

# part 2: 1,000,000 cups, 10,000,000 moves
let bigLabels = labels & toSeq(10 .. 1000000)
let order2 = simulate(bigLabels, 10000000)
echo "part2 ", int64(order2[0]) * int64(order2[1])
