#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 10: Balance Bots
# Simulate the bot factory: bots with 2 chips distribute low/high to bots or outputs.
# Part 1: bot number responsible for comparing chip values 61 and 17.
# Part 2: product of values in output bins 0, 1, 2.

robots = Hash.new { |h, k| h[k] = [] }
rules = {}
outputs = Hash.new { |h, k| h[k] = [] }

$stdin.each_line do |line|
  line = line.strip
  next if line.empty?
  if (m = line.match(/\Avalue (\d+) goes to bot (\d+)\z/))
    robots[m[2].to_i] << m[1].to_i
  elsif (m = line.match(/\Abot (\d+) gives low to (bot|output) (\d+) and high to (bot|output) (\d+)\z/))
    rules[m[1].to_i] = [m[2], m[3].to_i, m[4], m[5].to_i]
  end
end

part1_pair = (ENV['AOC_PAIR'] || '61 17').split.map(&:to_i)
compared = nil

loop do
  progress = false
  robots.keys.each do |id|
    next unless robots[id].length >= 2
    low, high = robots[id].minmax
    if compared.nil? && ([part1_pair[0], part1_pair[1]] - [low, high]).empty?
      compared = id
    end
    robots[id] = []
    rule = rules[id]
    [[rule[0], rule[1], low], [rule[2], rule[3], high]].each do |kind, idx, val|
      if kind == 'bot'
        robots[idx] << val
      else
        outputs[idx] << val
      end
    end
    progress = true
  end
  break unless progress
end

puts compared
puts outputs[0][0] * outputs[1][0] * outputs[2][0]
