lines = ARGF.readlines.map(&:chomp).reject(&:empty?)

def count_arrangements(pattern, groups)
  memo = {}
  rec = nil
  rec = lambda do |i, gi, run|
    key = [i, gi, run]
    cached = memo[key]
    return cached if cached
    result = if i == pattern.length
               if gi == groups.length
                 run.zero? ? 1 : 0
               elsif gi == groups.length - 1 && run == groups[gi]
                 1
               else
                 0
               end
             else
               total = 0
               ['.', '#'].each do |ch|
                 next unless pattern[i] == ch || pattern[i] == '?'
                 if ch == '#'
                   total += rec.call(i + 1, gi, run + 1)
                 else
                   if run.zero?
                     total += rec.call(i + 1, gi, 0)
                   elsif gi < groups.length && groups[gi] == run
                     total += rec.call(i + 1, gi + 1, 0)
                   end
                 end
               end
               total
             end
    memo[key] = result
  end
  rec.call(0, 0, 0)
end

part1 = 0
part2 = 0
lines.each do |line|
  pattern, groups_s = line.split(' ')
  groups = groups_s.split(',').map(&:to_i)
  part1 += count_arrangements(pattern, groups)
  unfolded_pattern = ([pattern] * 5).join('?')
  unfolded_groups = groups * 5
  part2 += count_arrangements(unfolded_pattern, unfolded_groups)
end

puts part1
puts part2
