import std/[strutils, sequtils]

let nums = stdin.readAll().strip().splitLines().mapIt(parseInt it)

proc twoSum(nums: seq[int]): int =
  for i in 0 ..< nums.len:
    for j in i + 1 ..< nums.len:
      if nums[i] + nums[j] == 2020:
        return nums[i] * nums[j]
  -1

proc threeSum(nums: seq[int]): int =
  for i in 0 ..< nums.len:
    for j in i + 1 ..< nums.len:
      for k in j + 1 ..< nums.len:
        if nums[i] + nums[j] + nums[k] == 2020:
          return nums[i] * nums[j] * nums[k]
  -1

echo "part1 ", twoSum(nums)
echo "part2 ", threeSum(nums)
