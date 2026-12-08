#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 20: Firewall Rules
# Blocked ranges (inclusive). Part 1: lowest IP not blocked in 0..4294967295.
# Part 2: count of IPs not blocked.

ranges = $stdin.read.lines.map do |l|
  a, b = l.strip.split('-')
  [a.to_i, b.to_i]
end

MAX = 4_294_967_295
# Merge overlapping/adjacent-blocked ranges; allowed set = complement
ranges.sort_by!(&:first)
merged = []
ranges.each do |a, b|
  if merged.empty? || a > merged[-1][1] + 1
    merged << [a, b]
  else
    merged[-1][1] = [merged[-1][1], b].max
  end
end

# lowest allowed
lowest = nil
cursor = 0
merged.each do |a, b|
  if cursor < a
    lowest = cursor
    break
  end
  cursor = b + 1
end
lowest = cursor if lowest.nil? && cursor <= MAX
puts lowest

# count allowed
total = 0
cursor = 0
merged.each do |a, b|
  total += a - cursor if a > cursor
  cursor = b + 1
end
total += MAX - cursor + 1 if cursor <= MAX
puts total
