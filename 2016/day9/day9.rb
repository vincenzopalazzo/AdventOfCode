#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 9: Explosives in Cyberspace
# Streaming: markers (NxM) repeat the next N chars M times.
# Part 1: markers inside referenced data are literal. Part 2: recursive.

def decompress_len(s, recursive)
  i = 0
  total = 0
  len = s.length
  while i < len
    c = s[i]
    if c == '('
      j = s.index(')', i)
      ln, times = s[i + 1...j].split('x').map(&:to_i)
      i = j + 1
      ref = s[i, ln]
      i += ln
      total += recursive ? times * decompress_len(ref, true) : times * ln
    else
      i += 1
      total += 1
    end
  end
  total
end

data = $stdin.read.strip

if __FILE__ == $PROGRAM_NAME
  puts decompress_len(data, false)
  puts decompress_len(data, true)
end
