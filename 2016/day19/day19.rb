#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 19: An Elephant Named Joseph
# Part 1: every second Elf takes turns in a circle, 1-based Josephus k=2 survivor.
# Part 2: each Elf steals from the Elf directly across the circle; closed form.

n = $stdin.read.to_i

# Part 1: 1-based Josephus with k=2
pow2 = 1
pow2 *= 2 while pow2 * 2 <= n
puts 2 * (n - pow2) + 1

# Part 2: closed form based on powers of 3
pow3 = 1
pow3 *= 3 while pow3 * 3 < n
if n <= 2 * pow3
  puts n - pow3
else
  puts 2 * n - 3 * pow3
end
