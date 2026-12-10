import std/[strutils, sequtils, tables, sets]

let grid = stdin.readAll().strip().splitLines().mapIt(strip it)

# generic: simulate in `dim` dimensions
proc simulate(dim: int): int =
  var active = initHashSet[seq[int]]()
  for y, row in grid:
    for x, c in row:
      if c == '#':
        active.incl (if dim == 3: @[x, y, 0] else: @[x, y, 0, 0])
  for cycle in 1 .. 6:
    var neighborCounts = initTable[seq[int], int]()
    for cell in active:
      # iterate over all neighbors
      var ranges: seq[seq[int]] = @[]
      for d in 0 ..< dim:
        ranges.add @[cell[d] - 1, cell[d], cell[d] + 1]
      # recursive product
      var combos: seq[seq[int]] = @[@[]]
      for d in 0 ..< dim:
        var newCombos: seq[seq[int]] = @[]
        for c in combos:
          for v in ranges[d]:
            newCombos.add c & @[v]
        combos = newCombos
      for nb in combos:
        if nb == cell: continue
        neighborCounts[nb] = neighborCounts.getOrDefault(nb, 0) + 1
    var newActive = initHashSet[seq[int]]()
    for cell, count in neighborCounts:
      let isActive = cell in active
      if isActive and (count == 2 or count == 3):
        newActive.incl cell
      elif not isActive and count == 3:
        newActive.incl cell
    active = newActive
  active.len

echo "part1 ", simulate(3)
echo "part2 ", simulate(4)
