lines = ARGF.readlines.map(&:chomp).reject(&:empty?)
grid = lines.map(&:chars)
h = grid.length
w = grid[0].length

row_empty = (0...h).map { |r| grid[r].none? { |c| c == '#' } }
col_empty = (0...w).map { |c| (0...h).all? { |r| grid[r][c] != '#' } }

def sum_pairs(galaxies)
  total = 0
  n = galaxies.length
  (0...n).each do |i|
    (i + 1...n).each do |j|
      total += (galaxies[i][0] - galaxies[j][0]).abs + (galaxies[i][1] - galaxies[j][1]).abs
    end
  end
  total
end

raw = []
(0...h).each do |r|
  (0...w).each do |c|
    raw << [r, c] if grid[r][c] == '#'
  end
end

def run(raw, row_empty, col_empty, factor)
  galaxies = raw.map do |r, c|
    [r + row_empty[0...r].count(true) * (factor - 1),
     c + col_empty[0...c].count(true) * (factor - 1)]
  end
  sum_pairs(galaxies)
end

puts run(raw, row_empty, col_empty, 2)
puts run(raw, row_empty, col_empty, 1_000_000)
