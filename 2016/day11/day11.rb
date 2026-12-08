#!/usr/bin/env ruby
# frozen_string_literal: true
# Day 11: Radioisotope Thermoelectric Generators
# BFS over (elevator, per-item floor) states. Items are RTG generator (G) and chip (M),
# one pair per element. A floor is safe iff every chip on it either has its own
# generator on the same floor or no generator is present on that floor.

ORDER = %w[first second third fourth].freeze

def parse(text)
  items = []
  floors = []
  text.each_line do |line|
    m = line.strip.match(/\AThe (first|second|third|fourth) floor contains (.*)\.?\s*\z/)
    next unless m
    f = ORDER.index(m[1])
    m[2].scan(/([a-z]+)(?:-compatible)? (generator|microchip)/).each do |elem, kind|
      items << [elem, kind == 'generator' ? 'G' : 'M']
      floors << f
    end
  end
  [items, floors]
end

def safe_floor?(items, floors, f)
  gens = []
  chips = []
  items.each_with_index do |(elem, kind), i|
    next unless floors[i] == f
    kind == 'G' ? gens << elem : chips << elem
  end
  chips.all? { |elem| gens.include?(elem) || gens.empty? }
end

def solve(text)
  items, floors = parse(text)
  start = [0, *floors]
  seen = { start => 0 }
  queue = [start]
  until queue.empty?
    state = queue.shift
    steps = seen[state]
    elems = state[1..]
    return steps if elems.all? { |x| x == 3 }
    floor = state[0]
    here = (0...items.length).select { |i| elems[i] == floor }
    (1..2).each do |take|
      here.combination(take) do |idxs|
        [-1, 1].each do |dir|
          nf = floor + dir
          next if nf < 0 || nf > 3
          ns = elems.dup
          idxs.each { |i| ns[i] = nf }
          next unless safe_floor?(items, ns, nf) && safe_floor?(items, ns, floor)
          nfull = [nf, *ns]
          unless seen.key?(nfull)
            seen[nfull] = steps + 1
            queue << nfull
          end
        end
      end
    end
  end
end

data = $stdin.read
part1 = solve(data)
extra = "The first floor contains an elerium generator, an elerium-compatible microchip, a diium generator, and a diium-compatible microchip.\n"
part2 = solve(data + extra)
puts part1
puts part2
