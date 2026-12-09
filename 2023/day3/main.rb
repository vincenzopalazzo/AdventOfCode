grid = ARGF.readlines.map(&:chomp)
height = grid.length
width = grid[0].length

def neighbors(i, j)
  [[i - 1, j - 1], [i - 1, j], [i - 1, j + 1],
   [i, j - 1],                 [i, j + 1],
   [i + 1, j - 1], [i + 1, j], [i + 1, j + 1]]
end

numbers = []
grid.each_with_index do |row, r|
  offset = 0
  row.scan(/\d+/) do |num|
    c = row.index(num, offset)
    offset = c + num.length
    numbers << { val: num.to_i, r: r, c0: c, c1: c + num.length - 1 }
  end
end

part1 = 0
gear_nums = Hash.new { |h, k| h[k] = [] }
numbers.each do |n|
  syms = []
  (n[:c0]..n[:c1]).each do |c|
    neighbors(n[:r], c).each { |x, y| syms << [x, y] }
  end
  syms.uniq!
  touches = syms.any? { |x, y| x.between?(0, height - 1) && y.between?(0, width - 1) && grid[x][y] != '.' && grid[x][y] !~ /\d/ }
  part1 += n[:val] if touches
  syms.each do |x, y|
    next unless x.between?(0, height - 1) && y.between?(0, width - 1)
    gear_nums[[x, y]] << n[:val] if grid[x][y] == '*'
  end
end

part2 = gear_nums.values.select { |v| v.length == 2 }.sum { |v| v[0] * v[1] }
puts part1
puts part2
