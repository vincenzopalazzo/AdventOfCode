import std/[strutils, sequtils]

const MODULO = 20201227'i64

let lines = stdin.readAll().strip().splitLines()
let cardPub = parseInt lines[0].strip()
let doorPub = parseInt lines[1].strip()

proc findLoopSize(pub: int): int =
  var value = 1'i64
  var loop = 0
  while true:
    value = (value * 7) mod MODULO
    inc loop
    if value == int64 pub: return loop

let cardLoop = findLoopSize(cardPub)
var key = 1'i64
for _ in 0 ..< cardLoop:
  key = (key * int64 doorPub) mod MODULO
echo "part1 ", key
echo "part2 0"
