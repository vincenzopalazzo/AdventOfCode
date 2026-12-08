#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 15: Timing is Everything
# Classic CRT: first t with (pos_i + t + i+1) % size_i == 0 for all discs i (0-based).
# Part 2: an extra Disc #7 with 11 positions at position 0 is added.

discs = $stdin.read.each_line.filter_map do |line|
  m = line.match(/Disc #(\d+) has (\d+) positions; at time=0, it is at position (\d+)/)
  m ? [m[2].to_i, m[3].to_i] : nil
end

def first_t(discs)
  t = 0
  loop do
    ok = discs.each_with_index.all? { |(size, pos), i| (pos + t + i + 1) % size == 0 }
    return t if ok
    t += 1
  end
end

puts first_t(discs)
puts first_t(discs + [[11, 0]])
