import std/[strutils, tables, sequtils]

# parse "light red bags contain 1 bright white bag, 2 muted yellow bags."
var contains = initTable[string, seq[(int, string)]]()
for rawLine in stdin.readAll().strip().splitLines():
  let line = rawLine.strip()
  if line == "": continue
  let marker = " bags contain "
  let idx = line.find(marker)
  let outerColor = line[0 ..< idx]
  var rest = line[idx + marker.len .. ^1]
  if rest.endsWith("."): rest = rest[0 ..< rest.len - 1]
  if rest == "no other bags":
    contains[outerColor] = @[]
    continue
  var items: seq[(int, string)] = @[]
  for part in rest.split(", "):
    # "1 bright white bag" / "2 muted yellow bags"
    let spaceIdx = part.find(' ')
    let n = parseInt part[0 ..< spaceIdx]
    var color = part[spaceIdx + 1 .. ^1]
    if color.endsWith(" bags"): color = color[0 ..< color.len - 5]
    elif color.endsWith(" bag"): color = color[0 ..< color.len - 4]
    items.add (n, color)
  contains[outerColor] = items

proc canContain(target: string): int =
  var count = 0
  for color in contains.keys:
    if color == target: continue
    var stack = @[color]
    var seen = initTable[string, bool]()
    var found = false
    while stack.len > 0 and not found:
      let cur = stack.pop()
      for (_, inner) in contains.getOrDefault(cur, @[]):
        if inner == target:
          found = true
          break
        if inner notin seen:
          seen[inner] = true
          stack.add inner
    if found: inc count
  count

proc countInside(color: string): int =
  var total = 0
  for (n, inner) in contains.getOrDefault(color, @[]):
    total += n + n * countInside(inner)
  total

echo "part1 ", canContain("shiny gold")
echo "part2 ", countInside("shiny gold")
