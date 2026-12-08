#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 13: A Maze of Twisty Little Cubicles
# Maze from favorite number: open space iff popcount(x*x + 3*x + 2*x*y + y + y*y + fav) is even.
# Part 1: fewest steps from (1,1) to (31,39).
# Part 2: number of distinct open locations reachable within 50 steps.

def wall?(x, y, fav)
  n = x * x + 3 * x + 2 * x * y + y + y * y + fav
  (n.to_s(2).count('1') & 1) == 1
end

def bfs(fav, target, max_steps)
  seen = { [1, 1] => 0 }
  queue = [[1, 1]]
  until queue.empty?
    pos = queue.shift
    steps = seen[pos]
    return steps if target && pos == target
    next if max_steps && steps >= max_steps
    x, y = pos
    [[1, 0], [-1, 0], [0, 1], [0, -1]].each do |dx, dy|
      nx, ny = x + dx, y + dy
      next if nx < 0 || ny < 0 || wall?(nx, ny, fav)
      next if seen.key?([nx, ny])
      seen[[nx, ny]] = steps + 1
      queue << [nx, ny]
    end
  end
  max_steps ? seen.size : nil
end

fav = $stdin.read.to_i
puts bfs(fav, [31, 39], nil)
puts bfs(fav, nil, 50)
