#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 16: Dragon Checksum
# Dragon curve: a -> a + '0' + b, b = reverse(a) with 0<->1 swapped.
# Fill disk of given length, take first n chars, checksum via pairwise reduction
# until odd length.
# Part 1: disk length 272. Part 2: disk length 35651584.

def generate(initial, length)
  a = initial.dup
  while a.length < length
    b = a.reverse.tr('01', '10')
    a = a + '0' + b
  end
  a[0, length]
end

def checksum(data)
  loop do
    out = +''
    i = 0
    while i < data.length
      out << (data[i] == data[i + 1] ? '1' : '0')
      i += 2
    end
    data = out
    break if data.length.odd?
  end
  data
end

initial = $stdin.read.strip
puts checksum(generate(initial, 272))
puts checksum(generate(initial, 35651584))
