#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 7: Internet Protocol Version 7
# Part 1: count IPs supporting TLS — an ABBA outside square brackets and none inside.
# Part 2: count IPs supporting SSL — an ABA in a supernet with a corresponding BAB in a hypernet.

def abba?(s)
  (0..s.length - 4).each do |i|
    sub = s[i, 4]
    return true if sub[0] == sub[3] && sub[1] == sub[2] && sub[0] != sub[1]
  end
  false
end

def abas(s)
  found = []
  (0..s.length - 3).each do |i|
    sub = s[i, 3]
    found << sub if sub[0] == sub[2] && sub[0] != sub[1]
  end
  found
end

input = $stdin.read.split("\n").reject(&:empty?)

tls = input.count do |ip|
  inside = ip.scan(/\[([a-z]+)\]/).flatten
  outside = ip.gsub(/\[[a-z]+\]/, " ").split
  outside.any? { |seg| abba?(seg) } && inside.none? { |seg| abba?(seg) }
end

ssl = input.count do |ip|
  inside = ip.scan(/\[([a-z]+)\]/).flatten
  outside = ip.gsub(/\[[a-z]+\]/, " ").split
  # For an outside ABA x y x, the corresponding BAB y x y must appear in a hypernet.
  outside.flat_map { |seg| abas(seg) }.any? do |aba|
    bab = aba[1] + aba[0] + aba[1]
    inside.any? { |seg| seg.include?(bab) }
  end
end

puts tls
puts ssl
