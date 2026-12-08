#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 24: Air Duct Spelunking
# BFS between all numbered locations, TSP DP over the remaining locations.
# Part 1: shortest route visiting every location (no return). Part 2: return to 0.

grid = ARGF.each_line.map(&:chomp)
h = grid.length
w = grid[0].length
pos = {}
grid.each_with_index do |row, y|
  row.each_char.with_index do |ch, x|
    pos[ch] = [x, y] if ch =~ /\d/
  end
end

require 'set'
def bfs(grid, start, h, w)
  dist = Array.new(h) { Array.new(w, -1) }
  dist[start[1]][start[0]] = 0
  queue = [start]
  until queue.empty?
    x, y = queue.shift
    d = dist[y][x]
    [[1, 0], [-1, 0], [0, 1], [0, -1]].each do |dx, dy|
      nx, ny = x + dx, y + dy
      next if nx < 0 || ny < 0 || nx >= w || ny >= h
      next if grid[ny][nx] == '#'
      next if dist[ny][nx] != -1
      dist[ny][nx] = d + 1
      queue << [nx, ny]
    end
  end
  dist
end

keys = pos.keys.sort
dists = {}
keys.each do |k|
  d = bfs(grid, pos[k], h, w)
  keys.each { |k2| dists[[k, k2]] = d[pos[k2][1]][pos[k2][0]] }
end

targets = keys - ['0']
idx = targets.each_with_index.to_h
n = targets.length
full = (1 << n) - 1
dp = {}
(1 << n).times do |mask|
  n.times do |i|
    next if mask & (1 << i) == 0
    prev = mask ^ (1 << i)
    ti = targets[i]
    best = nil
    if prev.zero?
      best = dists[['0', ti]]
    else
      n.times do |j|
        next if prev & (1 << j) == 0
        cand = dp[[prev, j]] + dists[[targets[j], ti]]
        best = cand if best.nil? || cand < best
      end
    end
    dp[[mask, i]] = best
  end
end

p1 = n.times.map { |i| dp[[full, i]] }.min
p2 = n.times.map { |i| dp[[full, i]] + dists[[targets[i], '0']] }.min
puts p1
puts p2
