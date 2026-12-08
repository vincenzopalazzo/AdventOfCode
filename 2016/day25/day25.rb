#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 25: Clock Signal
# Assembunny VM with out. Find the lowest positive a whose out stream is
# 0,1,0,1,... Find by simulation; stop each run after enough outputs to judge.

def run(program, a_init, want_outs)
  regs = { 'a' => a_init, 'b' => 0, 'c' => 0, 'd' => 0 }
  pc = 0
  outs = []
  num = /\A-?\d+\z/
  steps = 0
  while pc < program.length && outs.length < want_outs
    steps += 1
    break if steps > 50_000_000
    op, x, y = program[pc]
    case op
    when 'cpy'
      regs[y] = x =~ num ? x.to_i : regs[x]
      pc += 1
    when 'inc'
      regs[x] += 1
      pc += 1
    when 'dec'
      regs[x] -= 1
      pc += 1
    when 'jnz'
      val = x =~ num ? x.to_i : regs[x]
      pc += (val != 0 ? y.to_i : 1)
    when 'out'
      outs << (x =~ num ? x.to_i : regs[x])
      pc += 1
    else
      pc += 1
    end
  end
  outs
end

program = $stdin.read.each_line.filter_map { |l| p = l.split; p.empty? ? nil : p }
candidate = 1
loop do
  outs = run(program, candidate, 40)
  ok = outs.length == 40 && outs.each_with_index.all? { |v, i| v == i % 2 }
  if ok
    puts candidate
    break
  end
  candidate += 1
end
