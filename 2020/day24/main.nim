import std/[strutils, sets, tables]

const neighborOffsets = [(2, 0), (1, 1), (-1, 1), (-2, 0), (-1, -1), (1, -1)]

let lines = stdin.readAll().strip().splitLines()

proc parseLine(line: string): (int, int) =
  var x = 0
  var y = 0
  var i = 0
  while i < line.len:
    case line[i]
    of 'e': x += 2; inc i
    of 'w': x -= 2; inc i
    of 's':
      if line[i + 1] == 'e': x += 1; y += 1
      else: x -= 1; y += 1
      i += 2
    of 'n':
      if line[i + 1] == 'e': x += 1; y -= 1
      else: x -= 1; y -= 1
      i += 2
    else: inc i
  (x, y)

var black = initHashSet[(int, int)]()
for line in lines:
  let (x, y) = parseLine(line.strip())
  let key = (x, y)
  if key in black: black.excl key
  else: black.incl key
echo "part1 ", black.len

# part 2: 100 days
for day in 1 .. 100:
  var counts = initTable[(int, int), int]()
  for tile in black:
    for (dx, dy) in neighborOffsets:
      let nb = (tile[0] + dx, tile[1] + dy)
      counts[nb] = counts.getOrDefault(nb, 0) + 1
  var newBlack = initHashSet[(int, int)]()
  for tile, c in counts:
    let isBlack = tile in black
    if isBlack and (c == 1 or c == 2):
      newBlack.incl tile
    elif not isBlack and c == 2:
      newBlack.incl tile
  black = newBlack
echo "part2 ", black.len
