import std/[strutils, sequtils]

let grid = stdin.readAll().strip().splitLines().mapIt(strip it)
let H = grid.len
let W = grid[0].len

proc simulate(part2: bool): int =
  var cur = grid
  while true:
    var nxt = cur
    for y in 0 ..< H:
      for x in 0 ..< W:
        if cur[y][x] == '.': continue
        var occupied = 0
        if not part2:
          for dy in -1 .. 1:
            for dx in -1 .. 1:
              if dy == 0 and dx == 0: continue
              let ny = y + dy
              let nx = x + dx
              if ny >= 0 and ny < H and nx >= 0 and nx < W and cur[ny][nx] == '#':
                inc occupied
        else:
          for dy in -1 .. 1:
            for dx in -1 .. 1:
              if dy == 0 and dx == 0: continue
              var ny = y + dy
              var nx = x + dx
              while ny >= 0 and ny < H and nx >= 0 and nx < W:
                if cur[ny][nx] == 'L': break
                if cur[ny][nx] == '#':
                  inc occupied
                  break
                ny += dy
                nx += dx
        if cur[y][x] == 'L' and occupied == 0:
          nxt[y][x] = '#'
        elif cur[y][x] == '#' and occupied >= (if part2: 5 else: 4):
          nxt[y][x] = 'L'
    if nxt == cur:
      break
    cur = nxt
  var count = 0
  for row in cur:
    for c in row:
      if c == '#': inc count
  count

echo "part1 ", simulate(false)
echo "part2 ", simulate(true)
