# Advent of Code 2016, Day 3 — Squares With Three Sides
# Reads the triangle side lengths on stdin, prints part 1
# (valid triangles per line) and part 2 (valid triangles read
# vertically, three rows at a time) on two lines.

rows = STDIN.read.strip.lines.map { |l| l.split.map(&:to_i) }

def valid?(a, b, c)
  a + b > c && a + c > b && b + c > a
end

part1 = rows.count { |a, b, c| valid?(a, b, c) }

part2 = 0
rows.each_slice(3) do |triple|
  3.times do |i|
    part2 += 1 if valid?(triple[0][i], triple[1][i], triple[2][i])
  end
end

puts part1
puts part2
