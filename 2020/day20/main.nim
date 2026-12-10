import std/[strutils, tables, sequtils, sets, math, algorithm]

let input = stdin.readAll().strip()
let blocks = input.split("\n\n")

type Tile = object
  id: int
  rows: seq[string]

let tiles = blocks.mapIt(block:
  let b = it.strip()
  let header = b.splitLines()[0]
  let id = parseInt header.split(' ')[1][0 ..< header.split(' ')[1].len - 1]
  Tile(id: id, rows: b.splitLines()[1 .. ^1].mapIt(strip it)))

let side = int(sqrt(float(tiles.len)))

proc rotateCW(rows: seq[string]): seq[string] =
  let n = rows.len
  result = newSeq[string](n)
  for i in 0 ..< n:
    var s = ""
    for j in 0 ..< n:
      s.add rows[n - 1 - j][i]
    result[i] = s

proc reverseStr(s: string): string =
  for i in countdown(s.len - 1, 0):
    result.add s[i]

proc flipH(rows: seq[string]): seq[string] =
  rows.mapIt(reverseStr(it))

proc orientations(rows: seq[string]): seq[seq[string]] =
  var seen = initHashSet[string]()
  var base = rows
  for f in 0 .. 1:
    var cur = base
    if f == 1: cur = flipH(cur)
    for r in 0 .. 3:
      let key = cur.join("\n")
      if key notin seen:
        seen.incl key
        result.add cur
      cur = rotateCW(cur)

proc edges(rows: seq[string]): (string, string, string, string) =
  let top = rows[0]
  let bottom = rows[^1]
  var left = ""
  var right = ""
  for r in rows:
    left.add r[0]
    right.add r[^1]
  (top, right, bottom, left)

# backtracking placement, row-major
let tileOrients = tiles.mapIt(orientations(it.rows))
var used = newSeq[bool](tiles.len)
var grid = newSeq[int](side * side)      # tile index
var gridOrient = newSeq[int](side * side) # orientation index

proc solve(): bool =
  var filled = 0
  for i in 0 ..< grid.len:
    if grid[i] != -1: inc filled
  if filled == grid.len: return true
  let pos = filled
  let row = pos div side
  let col = pos mod side
  for ti in 0 ..< tiles.len:
    if used[ti]: continue
    for oi in 0 ..< tileOrients[ti].len:
      let rows = tileOrients[ti][oi]
      let (top, right, bottom, left) = edges(rows)
      if col > 0:
        # check left match with cell to the left
        let lTile = grid[pos - 1]
        let lRows = tileOrients[lTile][gridOrient[pos - 1]]
        let (_, lRight, _, _) = edges(lRows)
        if lRight != left: continue
      if row > 0:
        let uTile = grid[pos - side]
        let uRows = tileOrients[uTile][gridOrient[pos - side]]
        let (_, _, uBottom, _) = edges(uRows)
        if uBottom != top: continue
      grid[pos] = ti
      gridOrient[pos] = oi
      used[ti] = true
      if solve(): return true
      used[ti] = false
      grid[pos] = -1
      gridOrient[pos] = -1
  false

grid.fill(-1)
gridOrient.fill(-1)
discard solve()

# part 1: corners
var product = 1'i64
for pos in [0, side - 1, (side - 1) * side, side * side - 1]:
  product *= int64 tiles[grid[pos]].id
echo "part1 ", product

# stitch image dropping borders
let inner = side * 8
var image = newSeq[string](inner)
for r in 0 ..< side:
  for c in 0 ..< side:
    let ti = grid[r * side + c]
    let rows = tileOrients[ti][gridOrient[r * side + c]]
    for ir in 1 ..< 9:
      let target = r * 8 + ir - 1
      image[target] = image[target] & rows[ir][1 ..< 9]

const pattern = [(0, 18),
  (1, 0), (1, 5), (1, 6), (1, 11), (1, 12), (1, 17), (1, 18), (1, 19),
  (2, 1), (2, 4), (2, 7), (2, 10), (2, 13), (2, 16)]

proc countMonsters(img: seq[string]): int =
  var count = 0
  for y in 0 ..< img.len - 2:
    for x in 0 ..< img[0].len - 19:
      var ok = true
      for (dy, dx) in pattern:
        if img[y + dy][x + dx] != '#':
          ok = false
          break
      if ok: inc count
  count

var monsters = 0
var totalHashes = 0
for row in image:
  for c in row:
    if c == '#': inc totalHashes

for orient in orientations(image):
  let m = countMonsters(orient)
  if m > 0:
    monsters = m
    break

echo "part2 ", totalHashes - monsters * 15
