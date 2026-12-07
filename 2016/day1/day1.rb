# Advent of Code 2016, Day 1 — No Time for a Taxicab
# Reads the instruction sequence on stdin ("R4, R1, L2, ..."), prints
# part 1 (Manhattan distance of the destination) and part 2 (Manhattan
# distance of the first location visited twice) on two lines.

DIRS = [[0, 1], [1, 0], [0, -1], [-1, 0]] # N, E, S, W

input = STDIN.read
moves = input.scan(/([RL])(\d+)/).map { |d, n| [d, n.to_i] }

x = y = 0
face = 0 # 0 = N
seen = {}
first_twice = nil

moves.each do |turn, n|
  face = (face + (turn == "R" ? 1 : 3)) % 4
  dx, dy = DIRS[face]
  n.times do
    x += dx
    y += dy
    if first_twice.nil? && seen[[x, y]]
      first_twice = [x, y]
    end
    seen[[x, y]] = true
  end
end

puts(x.abs + y.abs)
puts(first_twice ? first_twice[0].abs + first_twice[1].abs : "no revisit")
