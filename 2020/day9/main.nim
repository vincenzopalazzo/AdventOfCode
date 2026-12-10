import std/[strutils, sequtils, os]

let nums = stdin.readAll().strip().splitLines().mapIt(parseInt(strip it))
let preamble = if paramCount() >= 1: parseInt(paramStr(1)) else: 25

proc findInvalid(nums: seq[int]): int =
  for i in preamble ..< nums.len:
    var found = false
    for a in i - preamble ..< i:
      for b in a + 1 ..< i:
        if nums[a] + nums[b] == nums[i]:
          found = true
          break
      if found: break
    if not found: return nums[i]
  -1

let invalid = findInvalid(nums)
echo "part1 ", invalid

proc encryptionWeakness(nums: seq[int], target: int): int =
  for start in 0 ..< nums.len:
    var sum = 0
    for stop in start ..< nums.len:
      sum += nums[stop]
      if sum == target and stop - start + 1 >= 2:
        var lo = high(int)
        var hi = low(int)
        for k in start .. stop:
          if nums[k] < lo: lo = nums[k]
          if nums[k] > hi: hi = nums[k]
        return lo + hi
      if sum > target: break
  -1

echo "part2 ", encryptionWeakness(nums, invalid)
