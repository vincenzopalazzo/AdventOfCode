import std/[strutils, sequtils, sets]

let input = stdin.readAll().strip()
let sections = input.split("\n\n")
let ruleLines = sections[0].strip().splitLines()
let myTicket = sections[1].strip().splitLines()[1].strip().split(',').mapIt(parseInt(strip it))
let nearbyLines = sections[2].strip().splitLines()[1 .. ^1]
let nearbyTickets = nearbyLines.mapIt(strip(it).split(',').mapIt(parseInt(strip it)))

type Rule = object
  name: string
  r1a, r1b, r2a, r2b: int

let rules = ruleLines.mapIt(block:
  let line = strip it
  let colon = line.find(':')
  let name = line[0 ..< colon]
  let rest = line[colon + 2 .. ^1]
  let parts = rest.split(" or ")
  let p1 = parts[0].split('-')
  let p2 = parts[1].split('-')
  Rule(name: name, r1a: parseInt p1[0], r1b: parseInt p1[1], r2a: parseInt p2[0], r2b: parseInt p2[1]))

proc validForRule(r: Rule, v: int): bool =
  (v >= r.r1a and v <= r.r1b) or (v >= r.r2a and v <= r.r2b)

proc validAny(v: int): bool =
  for r in rules:
    if validForRule(r, v): return true
  false

# part 1
var errorRate = 0
var validTickets: seq[seq[int]] = @[]
for t in nearbyTickets:
  var ok = true
  for v in t:
    if not validAny(v):
      errorRate += v
      ok = false
  if ok: validTickets.add t
echo "part1 ", errorRate

# part 2
let n = myTicket.len
var possible = newSeq[HashSet[int]](n)
for pos in 0 ..< n:
  var s = initHashSet[int]()
  for rid in 0 ..< rules.len:
    s.incl rid
  possible[pos] = s
for t in validTickets:
  for pos, v in t:
    for rid in 0 ..< rules.len:
      if rid in possible[pos] and not validForRule(rules[rid], v):
        possible[pos].excl rid

var assigned = newSeq[int](n)
for i in 0 ..< n: assigned[i] = -1
var remaining = initHashSet[int]()
for i in 0 ..< rules.len: remaining.incl i
while remaining.len > 0:
  var progress = false
  for pos in 0 ..< n:
    if assigned[pos] != -1: continue
    if possible[pos].len == 1:
      let rid = possible[pos].toSeq[0]
      assigned[pos] = rid
      remaining.excl rid
      for other in 0 ..< n:
        possible[other].excl rid
      progress = true
  if assigned.countIt(it == -1) == 0: break
  if not progress: break

var product = 1'i64
for pos in 0 ..< n:
  if assigned[pos] != -1 and rules[assigned[pos]].name.startsWith("departure"):
    product *= int64 myTicket[pos]
echo "part2 ", product
