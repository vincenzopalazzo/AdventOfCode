import std/[strutils, sequtils, sets, deques]

let input = stdin.readAll().strip()
let sections = input.split("\n\n")
let p1 = sections[0].strip().splitLines()[1 .. ^1].mapIt(parseInt(strip it))
let p2 = sections[1].strip().splitLines()[1 .. ^1].mapIt(parseInt(strip it))

proc score(deck: seq[int]): int =
  var total = 0
  for i, card in deck:
    total += card * (deck.len - i)
  total

# part 1
block:
  var d1 = p1
  var d2 = p2
  while d1.len > 0 and d2.len > 0:
    let c1 = d1[0]
    let c2 = d2[0]
    d1.delete(0)
    d2.delete(0)
    if c1 > c2:
      d1.add c1
      d1.add c2
    else:
      d2.add c2
      d2.add c1
  let winner = if d1.len > 0: d1 else: d2
  echo "part1 ", score(winner)

# part 2: recursive combat
proc recursiveCombat(a, b: seq[int]): (int, seq[int]) =
  # returns (winner 1|2, winning deck)
  var d1 = a
  var d2 = b
  var seen = initHashSet[string]()
  while d1.len > 0 and d2.len > 0:
    let key = d1.join(",") & "|" & d2.join(",")
    if key in seen:
      return (1, d1)
    seen.incl key
    let c1 = d1[0]
    let c2 = d2[0]
    d1.delete(0)
    d2.delete(0)
    var p1wins = false
    if d1.len >= c1 and d2.len >= c2:
      let (w, _) = recursiveCombat(d1[0 ..< c1], d2[0 ..< c2])
      p1wins = w == 1
    else:
      p1wins = c1 > c2
    if p1wins:
      d1.add c1
      d1.add c2
    else:
      d2.add c2
      d2.add c1
  if d1.len > 0: (1, d1) else: (2, d2)

block:
  let (winner, deck) = recursiveCombat(p1, p2)
  echo "part2 ", score(deck)
