#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 14: One-Time Pad
# Keys: md5(salt + i) must contain a triple (first match only) and one of the next
# 1000 hashes must contain 5 in a row of the same character.
# Part 1: plain md5. Part 2: hash stretching — md5 applied 2017 times total.

require 'digest'

salt = $stdin.read.strip

def plain(salt, i)
  Digest::MD5.hexdigest("#{salt}#{i}")
end

def stretched(salt, i)
  h = Digest::MD5.hexdigest("#{salt}#{i}")
  2016.times { h = Digest::MD5.hexdigest(h) }
  h
end

def first_triplet(hex)
  i = 0
  while i + 2 < hex.length
    c = hex[i]
    return c if hex[i + 1] == c && hex[i + 2] == c
    i += 1
  end
  nil
end

def keys_64th(salt, mode)
  cache = {}
  hash_for = lambda do |i|
    cache[i] ||= (mode == :plain ? plain(salt, i) : stretched(salt, i))
  end
  i = 0
  found = []
  while found.length < 64
    h = hash_for.call(i)
    t = first_triplet(h)
    if t
      nxt = (i + 1..i + 1000).to_a
      quintet = nxt.any? { |j| hash_for.call(j).include?(t * 5) }
      found << i if quintet
    end
    i += 1
  end
  found.last
end

puts keys_64th(salt, :plain)
puts keys_64th(salt, :stretched)
