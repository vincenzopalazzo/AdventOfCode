patterns = ARGF.read.split("\n\n")

def reflection(rows, max_diff)
  (1...rows.size).each do |i|
    diff = 0
    (0...i).each do |d|
      a = rows[i - 1 - d]
      b = rows[i + d]
      break if b.nil?
      diff += a.chars.zip(b.chars).count { |x, y| x != y }
      break if diff > max_diff
    end
    return i if diff == max_diff
  end
  nil
end

part1 = 0
part2 = 0
patterns.each do |p|
  rows = p.lines.map(&:chomp)
  cols = rows[0].chars.each_index.map { |i| rows.map { |r| r[i] }.join }

  part1 += 100 * reflection(rows, 0) if reflection(rows, 0)
  part1 += reflection(cols, 0) if reflection(cols, 0)

  part2 += 100 * reflection(rows, 1) if reflection(rows, 1)
  part2 += reflection(cols, 1) if reflection(cols, 1)
end

puts part1
puts part2
