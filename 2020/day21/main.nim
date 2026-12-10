import std/[strutils, sets, tables, sequtils, algorithm]

type Food = object
  ingredients: seq[string]
  allergens: seq[string]

let foods = stdin.readAll().strip().splitLines().mapIt(block:
  let line = strip it
  let ci = line.find(" (contains ")
  let ing = line[0 ..< ci].splitWhitespace()
  let rest = line[ci + 11 .. ^1]
  let alg = rest[0 ..< rest.len - 1].split(", ")
  Food(ingredients: ing, allergens: alg))

# candidate ingredients per allergen
var candidates = initTable[string, HashSet[string]]()
for f in foods:
  for a in f.allergens:
    let ingSet = toHashSet(f.ingredients)
    if a in candidates:
      candidates[a] = candidates[a] * ingSet
    else:
      candidates[a] = ingSet

var allergenOf = initTable[string, string]() # ingredient -> allergen
var remaining = candidates
while remaining.len > 0:
  var progress = false
  for a, cand in remaining:
    if cand.len == 1:
      let ing = cand.toSeq[0]
      allergenOf[ing] = a
      remaining.del a
      for other, _ in remaining:
        remaining[other].excl ing
      progress = true
      break
  if not progress:
    break

var allergenIngredientNames = initHashSet[string]()
for k, _ in allergenOf: allergenIngredientNames.incl k
let allergenIngredients = allergenIngredientNames

# part 1: count occurrences of ingredients that can't contain any allergens
var count = 0
for f in foods:
  for ing in f.ingredients:
    if ing notin allergenIngredients:
      inc count
echo "part1 ", count

# part 2: canonical dangerous list: allergens sorted alphabetically, ingredient list
var pairs: seq[(string, string)] = @[]
for k, v in allergenOf: pairs.add (k, v)
pairs.sort do (a, b: (string, string)) -> int: cmp(a[1], b[1])
echo "part2 ", pairs.mapIt(it[0]).join(",")
