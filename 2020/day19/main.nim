import std/[strutils, tables, sequtils, sets]

let input = stdin.readAll().strip()
let sections = input.split("\n\n")
let ruleSection = sections[0]
let messages = sections[1].strip().splitLines().mapIt(strip it)

type Rule = object
  alternatives: seq[seq[int]]
  literal: string

var rules = initTable[int, Rule]()
for line in ruleSection.splitLines():
  let line = line.strip()
  if line == "": continue
  let colon = line.find(':')
  let id = parseInt line[0 ..< colon]
  var body = line[colon + 1 .. ^1].strip()
  if body.startsWith('"'):
    rules[id] = Rule(literal: body[1 .. ^2])
  else:
    var alts: seq[seq[int]] = @[]
    for alt in body.split('|'):
      let ids = alt.splitWhitespace().mapIt(parseInt it)
      if ids.len > 0: alts.add ids
    rules[id] = Rule(alternatives: alts)

proc match(id: int, msg: string, pos: int): seq[int] =
  # returns all positions after matching rule id starting at pos
  let rule = rules[id]
  result = @[]
  if rule.literal.len > 0:
    if pos + rule.literal.len <= msg.len and msg[pos ..< pos + rule.literal.len] == rule.literal:
      result.add pos + rule.literal.len
    return
  for alt in rule.alternatives:
    var positions = @[pos]
    for sub in alt:
      var newPositions: seq[int] = @[]
      for p in positions:
        newPositions.add match(sub, msg, p)
      positions = newPositions
      if positions.len == 0: break
    result.add positions

proc countValid(): int =
  var c = 0
  for msg in messages:
    if msg.len == 0: continue
    if msg.len in match(0, msg, 0): inc c
  c

let part1 = countValid()

# part 2: change rules 8 and 11 to recursive versions
rules[8] = Rule(alternatives: @[@[42], @[42, 8]])
rules[11] = Rule(alternatives: @[@[42, 31], @[42, 11, 31]])
echo "part1 ", part1
echo "part2 ", countValid()
