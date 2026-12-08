#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 17: Two Steps Forward
# 4x4 maze, doors depend on md5(passcode + path). Path ends at (3,3).
# Part 1: shortest path (as a string). Part 2: length of the longest path.

require 'digest'

passcode = $stdin.read.strip

moves = {
  'U' => [0, -1],
  'D' => [0, 1],
  'L' => [-1, 0],
  'R' => [1, 0]
}

shortest = nil
longest = 0
stack = [[0, 0, +'']]
while (node = stack.pop)
  x, y, path = node
  if x == 3 && y == 3
    shortest ||= path # DFS isn't BFS; compute separately below
    longest = [longest, path.length].max
    next
  end
  h = Digest::MD5.hexdigest(passcode + path)
  dirs = %w[U D L R]
  %w[U D L R].each_with_index do |dir, i|
    next unless 'bcdef'.include?(h[i])
    dx, dy = moves[dir]
    nx, ny = x + dx, y + dy
    next if nx < 0 || ny < 0 || nx > 3 || ny > 3
    stack << [nx, ny, path + dir]
  end
end

# BFS for the true shortest path
queue = [[0, 0, +'']]
shortest = nil
seen = {}
until queue.empty?
  x, y, path = queue.shift
  if x == 3 && y == 3
    shortest = path
    break
  end
  h = Digest::MD5.hexdigest(passcode + path)
  %w[U D L R].each_with_index do |dir, i|
    next unless 'bcdef'.include?(h[i])
    dx, dy = moves[dir]
    nx, ny = x + dx, y + dy
    next if nx < 0 || ny < 0 || nx > 3 || ny > 3
    queue << [nx, ny, path + dir]
  end
end

puts shortest
puts longest
