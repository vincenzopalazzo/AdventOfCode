#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 8: Two-Factor Authentication
# Simulates a 6x50 LCD: rect / rotate row / rotate column.
# Part 1: count lit pixels. Part 2: print the rendered screen (the code).

W = 50
H = 6
screen = Array.new(H) { Array.new(W, false) }

$stdin.each_line do |line|
  case line
  when /\Arect (\d+)x(\d+)/
    w, h = Regexp.last_match(1).to_i, Regexp.last_match(2).to_i
    h.times { |y| w.times { |x| screen[y][x] = true } }
  when /\Arotate row y=(\d+) by (\d+)/
    y, by = Regexp.last_match(1).to_i, Regexp.last_match(2).to_i
    screen[y] = screen[y].rotate(-by)
  when /\Arotate column x=(\d+) by (\d+)/
    x, by = Regexp.last_match(1).to_i, Regexp.last_match(2).to_i
    col = (0...H).map { |y| screen[y][x] }.rotate(-by)
    (0...H).each { |y| screen[y][x] = col[y] }
  else
    warn "unrecognized line: #{line.inspect}"
  end
end

puts screen.flatten.count(true)
screen.each { |row| puts row.map { |v| v ? '#' : '.' }.join }
