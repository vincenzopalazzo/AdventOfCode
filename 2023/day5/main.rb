input = ARGF.read
blocks = input.strip.split(/\n\s*\n/)
seeds = blocks.shift.split(":").last.split.map(&:to_i)

maps = blocks.map do |block|
  lines = block.split("\n")
  lines.shift # drop the "xxx map:" header
  lines.map { |l| l.split.map(&:to_i) }
end

def map_number(n, entries)
  entries.each do |dst, src, len|
    return dst + (n - src) if n >= src && n < src + len
  end
  n
end

def location(seed, maps)
  maps.reduce(seed) { |n, entries| map_number(n, entries) }
end

part1 = seeds.map { |s| location(s, maps) }.min

# Part 2: seeds are (start, length) pairs; map ranges instead of numbers.
def map_ranges(ranges, entries)
  result = []
  ranges.each do |s, e|
    pending = [[s, e]]
    entries.each do |dst, src, len|
      src_end = src + len
      nxt = []
      pending.each do |a, b|
        if b <= src || a >= src_end
          nxt << [a, b]
          next
        end
        before = [a, [a, src].max] # unused placeholder, kept simple below
        nxt << [a, src] if a < src
        nxt << [src_end, b] if b > src_end
        lo, hi = [a, src].max, [b, src_end].min
        result << [dst + (lo - src), dst + (hi - src)]
      end
      pending = nxt
    end
    result.concat(pending)
  end
  result
end

part2 = Float::INFINITY
seeds.each_slice(2) do |start, len|
  ranges = [[start, start + len]]
  maps.each { |entries| ranges = map_ranges(ranges, entries) }
  ranges.each { |a, _| part2 = a if a < part2 }
end

puts part1
puts part2
