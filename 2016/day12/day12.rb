#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 12: Leonardo's Monorail
# Assembunny VM: cpy x y, inc x, dec x, jnz x y.
# Part 1: all registers start at 0. Part 2: register c starts at 1.

def run(program, c_init)
  regs = { 'a' => 0, 'b' => 0, 'c' => c_init, 'd' => 0 }
  pc = 0
  while pc < program.length
    op, x, y = program[pc]
    case op
    when 'cpy'
      regs[y] = x =~ /\A-?\d+\z/ ? x.to_i : regs[x]
      pc += 1
    when 'inc'
      regs[x] += 1
      pc += 1
    when 'dec'
      regs[x] -= 1
      pc += 1
    when 'jnz'
      val = x =~ /\A-?\d+\z/ ? x.to_i : regs[x]
      pc += (val != 0 ? y.to_i : 1)
    end
  end
  regs['a']
end

program = $stdin.read.each_line.filter_map do |line|
  parts = line.split
  parts.empty? ? nil : parts
end

puts run(program, 0)
puts run(program, 1)
