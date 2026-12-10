import std/[strutils]

const dirs = ["N", "E", "S", "W"]

# Instead read all lines once.
let input = stdin.readAll()
block:
  let lines = input.strip().splitLines()
  var x = 0
  var y = 0
  var dirIdx = 1
  for line in lines:
    let action = line[0]
    let value = parseInt line[1 .. ^1]
    case action
    of 'N': y += value
    of 'S': y -= value
    of 'E': x += value
    of 'W': x -= value
    of 'L': dirIdx = ((dirIdx - value div 90) mod 4 + 4) mod 4
    of 'R': dirIdx = (dirIdx + value div 90) mod 4
    of 'F':
      case dirs[dirIdx]
      of "N": y += value
      of "S": y -= value
      of "E": x += value
      of "W": x -= value
      else: discard
    else: discard
  echo "part1 ", abs(x) + abs(y)
block:
  let lines = input.strip().splitLines()
  var x = 0
  var y = 0
  var wx = 10
  var wy = 1
  for line in lines:
    let action = line[0]
    let value = parseInt line[1 .. ^1]
    case action
    of 'N': wy += value
    of 'S': wy -= value
    of 'E': wx += value
    of 'W': wx -= value
    of 'L', 'R':
      var deg = value mod 360
      if action == 'L': deg = (360 - deg) mod 360
      for _ in 0 ..< deg div 90:
        let tmp = wx
        wx = wy
        wy = -tmp
    of 'F':
      x += wx * value
      y += wy * value
    else: discard
  echo "part2 ", abs(x) + abs(y)
