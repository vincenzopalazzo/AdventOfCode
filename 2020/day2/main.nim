import std/[strutils, sequtils]

proc isValid1(line: string): bool =
  let parts = line.split(' ')
  let rng = parts[0].split('-')
  let lo = parseInt rng[0]
  let hi = parseInt rng[1]
  let letter = parts[1][0]
  let password = parts[2]
  let count = password.countIt(it == letter)
  count >= lo and count <= hi

proc isValid2(line: string): bool =
  let parts = line.split(' ')
  let rng = parts[0].split('-')
  let pos1 = parseInt(rng[0]) - 1
  let pos2 = parseInt(rng[1]) - 1
  let letter = parts[1][0]
  let password = parts[2]
  (password[pos1] == letter) xor (password[pos2] == letter)

var valid1, valid2 = 0
for line in stdin.readAll().strip().splitLines():
  if line.strip() == "": continue
  if isValid1(line): inc valid1
  if isValid2(line): inc valid2
echo "part1 ", valid1
echo "part2 ", valid2
