import std/[strutils]

let lines = stdin.readAll().strip().splitLines()

type Parser = object
  pos: int
  s: string
  addFirst: bool

proc skipSpaces(p: var Parser) =
  while p.pos < p.s.len and p.s[p.pos] == ' ':
    inc p.pos

proc parseExpr(p: var Parser): int64

proc parseFactor(p: var Parser): int64 =
  skipSpaces(p)
  if p.pos < p.s.len and p.s[p.pos] == '(':
    inc p.pos
    let v = parseExpr(p)
    skipSpaces(p)
    if p.pos < p.s.len and p.s[p.pos] == ')':
      inc p.pos
    return v
  var num = 0'i64
  while p.pos < p.s.len and p.s[p.pos] in {'0'..'9'}:
    num = num * 10 + int64(p.s[p.pos].ord - '0'.ord)
    inc p.pos
  num

proc parseAddGroup(p: var Parser): int64 =
  var value = parseFactor(p)
  while true:
    skipSpaces(p)
    if p.pos < p.s.len and p.s[p.pos] == '+':
      inc p.pos
      value += parseFactor(p)
    else: break
  value

proc parseExpr(p: var Parser): int64 =
  if p.addFirst:
    var value = parseAddGroup(p)
    while true:
      skipSpaces(p)
      if p.pos < p.s.len and p.s[p.pos] == '*':
        inc p.pos
        value *= parseAddGroup(p)
      else: break
    value
  else:
    var value = parseFactor(p)
    while true:
      skipSpaces(p)
      if p.pos < p.s.len and p.s[p.pos] in {'+', '*'}:
        let op = p.s[p.pos]
        inc p.pos
        let rhs = parseFactor(p)
        if op == '+': value += rhs
        else: value *= rhs
      else: break
    value

proc eval(s: string, addFirst: bool): int64 =
  var p = Parser(pos: 0, s: s, addFirst: addFirst)
  parseExpr(p)

var sum1, sum2 = 0'i64
for line in lines:
  let s = line.strip()
  if s == "": continue
  sum1 += eval(s, false)
  sum2 += eval(s, true)
echo "part1 ", sum1
echo "part2 ", sum2
