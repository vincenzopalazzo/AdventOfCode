# frozen_string_literal: true
# Advent of Code 2016, Day 22: Grid Computing
# Usage: ruby day22.rb < ../inputs/aoc2016_day22.in

Node = Struct.new(:x, :y, :size, :used, :avail)

nodes = []
ARGF.each_line do |line|
  m = line.match(%r{^/dev/grid/node-x(\d+)-y(\d+)\s+(\d+)T\s+(\d+)T\s+(\d+)T\s+(\d+)%})
  next unless m
  nodes << Node.new(m[1].to_i, m[2].to_i, m[3].to_i, m[4].to_i, m[5].to_i)
end

# Part 1: viable pairs (A not empty, A != B, A.used <= B.avail)
count = 0
nodes.each_with_index do |a, i|
  next if a.used.zero?
  nodes.each_with_index do |b, j|
    next if i == j
    count += 1 if a.used <= b.avail
  end
end
puts count

# Part 2: read the goal data off node (max_x, 0) and drag it to node (0, 0).
# Big nodes (>100T used) are immovable. The hole (node with 0 used) is walked
# adjacent to the data one cell at a time along the top row.
max_x = nodes.map(&:x).max
max_y = nodes.map(&:y).max
grid = {}
nodes.each { |n| grid[[n.x, n.y]] = n }
big = grid.select { |_, n| n.used > 100 }.keys

# BFS for the hole to reach the cell left of the goal, avoiding big nodes.
start = grid.find { |_, n| n.used.zero? }.first
goal_cell = [max_x - 1, 0]
require 'set'
visited = { start => 0 }
queue = [start]
dist = nil
until queue.empty?
  cx, cy = queue.shift
  d = visited[[cx, cy]]
  if [cx, cy] == goal_cell
    dist = d
    break
  end
  [[1, 0], [-1, 0], [0, 1], [0, -1]].each do |dx, dy|
    nx, ny = cx + dx, cy + dy
    next if nx < 0 || ny < 0 || nx > max_x || ny > max_y
    next if big.include?([nx, ny])
    next if visited.key?([nx, ny])
    visited[[nx, ny]] = d + 1
    queue << [nx, ny]
  end
end

# Move the goal data one cell left into the hole, then slide the hole around
# the top-row cycle for each of the remaining cells (4 moves + 1 shift each),
# plus the final shift into (0, 0).
steps = dist + 1 + 5 * (max_x - 1)
puts steps
