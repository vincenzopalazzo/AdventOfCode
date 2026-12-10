grid = ARGF.readlines.map(&:chomp).reject(&:empty?).map(&:chars)

def roll(grid, dir)
  h = grid.length
  w = grid[0].length
  cells = case dir
          when 'N' then w.times.map { |c| (0...h).map { |r| grid[r][c] } }
          when 'S' then w.times.map { |c| (0...h).map { |r| grid[h - 1 - r][c] } }
          when 'W' then grid.dup
          when 'E' then grid.map(&:reverse)
          end
  lines = cells.map do |line|
    line.join.split('#', -1).map { |seg| 'O' * seg.count('O') + '.' * (seg.length - seg.count('O')) }.join('#').chars
  end
  new_grid = Array.new(h) { Array.new(w, '.') }
  case dir
  when 'N' then w.times { |c| (0...h).each { |r| new_grid[r][c] = lines[c][r] } }
  when 'S' then w.times { |c| (0...h).each { |r| new_grid[h - 1 - r][c] = lines[c][r] } }
  when 'W' then h.times { |r| new_grid[r] = lines[r] }
  when 'E' then h.times { |r| new_grid[r] = lines[r].reverse }
  end
  new_grid
end

def roll_north(grid)
  roll(grid, 'N')
end

def load(grid)
  h = grid.length
  grid.each_with_index.sum { |row, r| row.count('O') * (h - r) }
end

puts load(roll_north(grid.map(&:dup)))

current = grid.map(&:dup)
CYCLE = %w[N W S E]
seen = {}
count = 0
TARGET = 1_000_000_000
loop do
  key = current.map(&:join).join("\n")
  if seen[key]
    cycle_len = count - seen[key]
    remaining = (TARGET - count) % cycle_len
    remaining.times { CYCLE.each { |d| current = roll(current, d) } }
    break
  end
  seen[key] = count
  CYCLE.each { |d| current = roll(current, d) }
  count += 1
end
puts load(current)
