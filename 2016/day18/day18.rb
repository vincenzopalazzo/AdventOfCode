#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 18: Like a Rogue
# Tile rule: new tile is a trap iff left and right tiles differ (left XOR right).
# Part 1: safe tiles in total of 40 rows (including start row).
# Part 2: safe tiles in total of 400000 rows.

def count_safe(start, rows)
  total = start.count('.')
  prev = start.chars
  (rows - 1).times do
    width = prev.length
    curr = Array.new(width) do |i|
      l = i > 0 ? prev[i - 1] : '.'
      r = i < width - 1 ? prev[i + 1] : '.'
      l == r ? '.' : '^'
    end
    total += curr.count('.')
    prev = curr
  end
  total
end

start = $stdin.read.strip
puts count_safe(start, 40)
puts count_safe(start, 400_000)
