#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 23: Safe Cracking
# Assembunny VM with tgl. Part 1: a starts at 7. Part 2: a starts at 12.

def run(program, a_init)
  prog = program.map(&:dup)
  regs = { 'a' => a_init, 'b' => 0, 'c' => 0, 'd' => 0 }
  pc = 0
  num = /\A-?\d+\z/
  while pc < prog.length
    op, x, y = prog[pc]
    case op
    when 'cpy'
      dst = y
      if dst =~ num
        # invalid destination, instruction is skipped on execution
        pc += 1
        next
      end
      regs[dst] = x =~ num ? x.to_i : regs[x]
      pc += 1
    when 'inc'
      regs[x] += 1 if x !~ num
      pc += 1
    when 'dec'
      regs[x] -= 1 if x !~ num
      pc += 1
    when 'jnz'
      val = x =~ num ? x.to_i : regs[x]
      offset = y =~ num ? y.to_i : (regs[y] || 0)
      pc += (val != 0 ? offset : 1)
    when 'tgl'
      target = pc + (x =~ num ? x.to_i : regs[x])
      if target >= 0 && target < prog.length
        ins = prog[target]
        case ins[0]
        when 'inc' then ins[0] = 'dec'
        when 'dec', 'tgl' then ins[0] = 'inc'
        when 'cpy' then ins[0] = 'jnz'
        when 'jnz' then ins[0] = 'cpy'
        else ins[0] = 'inc'
        end
      end
      pc += 1
    else
      pc += 1 # invalid instruction, skip
    end
  end
  regs['a']
end

program = $stdin.read.each_line.filter_map do |line|
  parts = line.split
  parts.empty? ? nil : parts
end

puts run(program, 7)
puts run(program, 12)
