import std/[strutils, sequtils]

let grid = stdin.readAll().strip().splitLines().mapIt(strip it)
let width = grid[0].len

proc countTrees(right, down: int): int =
  var x = 0
  var trees = 0
  for y in countup(0, grid.len - 1, down):
    if grid[y][x mod width] == '#':
      inc trees
    x += right
  trees

let slopes = [(1, 1), (3, 1), (5, 1), (7, 1), (1, 2)]
var product = 1
for (r, d) in slopes:
  product *= countTrees(r, d)

echo "part1 ", countTrees(3, 1)
echo "part2 ", product
