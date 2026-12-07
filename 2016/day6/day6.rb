# Advent of Code 2016, Day 6 — Signals and Noise
# Reads repeated corrupted messages on stdin.
# Part 1: most common char per column. Part 2: least common.

lines = STDIN.read.split("\n").reject(&:empty?)
len = lines[0].length

cols = (0...len).map { |i| lines.map { |l| l[i] } }

most = cols.map { |c| c.tally.max_by { |_, n| n }[0] }.join
least = cols.map { |c| c.tally.min_by { |_, n| n }[0] }.join

puts most
puts least
