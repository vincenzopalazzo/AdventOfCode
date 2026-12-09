import std/[strutils, tables, re, sequtils]

const required = ["byr", "iyr", "eyr", "hgt", "hcl", "ecl", "pid"]

proc fields(passport: string): Table[string, string] =
  for token in passport.splitWhitespace():
    let kv = token.split(':')
    if kv.len == 2:
      result[kv[0]] = kv[1]

proc valid1(p: Table[string, string]): bool =
  for f in required:
    if f notin p: return false
  true

proc inRange(s: string, lo, hi: int): bool =
  try:
    let v = parseInt s
    v >= lo and v <= hi
  except ValueError:
    false

proc valid2(p: Table[string, string]): bool =
  if not valid1(p): return false
  if not inRange(p["byr"], 1920, 2002): return false
  if not inRange(p["iyr"], 2010, 2020): return false
  if not inRange(p["eyr"], 2020, 2030): return false
  let hgt = p["hgt"]
  if hgt.endsWith("cm"):
    if not inRange(hgt[0 ..< hgt.len - 2], 150, 193): return false
  elif hgt.endsWith("in"):
    if not inRange(hgt[0 ..< hgt.len - 2], 59, 76): return false
  else:
    return false
  if p["hcl"].len != 7 or p["hcl"][0] != '#': return false
  for c in p["hcl"][1 ..< p["hcl"].len]:
    if c notin {'0'..'9', 'a'..'f'}: return false
  if p["ecl"] notin ["amb", "blu", "brn", "gry", "grn", "hzl", "oth"]: return false
  if p["pid"].len != 9: return false
  for c in p["pid"]:
    if c notin {'0'..'9'}: return false
  true

let passports = stdin.readAll().strip().split("\n\n")
var c1, c2 = 0
for chunk in passports:
  if chunk.strip() == "": continue
  let p = fields(chunk)
  if valid1(p): inc c1
  if valid2(p): inc c2
echo "part1 ", c1
echo "part2 ", c2
