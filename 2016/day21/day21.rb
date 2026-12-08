#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 21: Scrambled Letters and Hash
# Apply scrambling ops to "abcdefgh" (part 1).
# Part 2: find the string which scrambles to "fbgdceah" (brute force 8! permutations).

ops = $stdin.read.lines.map(&:strip).reject(&:empty?)

def apply_op(s, op)
  if (m = op.match(/swap position (\d+) with position (\d+)/))
    x, y = m[1].to_i, m[2].to_i
    a = s.chars
    a[x], a[y] = a[y], a[x]
    a.join
  elsif (m = op.match(/swap letter (\w) with letter (\w)/))
    x, y = m[1], m[2]
    s.tr("#{x}#{y}", "#{y}#{x}")
  elsif (m = op.match(/rotate left (\d+)/))
    n = m[1].to_i % s.length
    n.zero? ? s : s[n..] + s[0...n]
  elsif (m = op.match(/rotate right (\d+)/))
    n = m[1].to_i % s.length
    n.zero? ? s : s[(-n)..] + s[0...(s.length - n)]
  elsif (m = op.match(/rotate based on position of letter (\w)/))
    i = s.index(m[1])
    n = (1 + i + (i >= 4 ? 1 : 0)) % s.length
    n.zero? ? s : s[(-n)..] + s[0...(s.length - n)]
  elsif (m = op.match(/reverse positions (\d+) through (\d+)/))
    x, y = m[1].to_i, m[2].to_i
    a = s.chars
    a[x..y] = a[x..y].reverse
    a.join
  elsif (m = op.match(/move position (\d+) to position (\d+)/))
    x, y = m[1].to_i, m[2].to_i
    a = s.chars
    ch = a.delete_at(x)
    a.insert(y, ch)
    a.join
  else
    raise "unknown op: #{op}"
  end
end

def scramble(s, ops)
  ops.reduce(s) { |acc, op| apply_op(acc, op) }
end

puts scramble('abcdefgh', ops)

target = 'fbgdceah'
found = 'abcdefgh'.chars.permutation.find { |p| scramble(p.join, ops) == target }
puts found.join
