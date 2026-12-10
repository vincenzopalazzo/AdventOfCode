require 'set'

lines = ARGF.readlines.map(&:chomp).reject(&:empty?)
grid = lines.map(&:chars)
gh = grid.length
gw = grid[0].length

sr = grid.index { |row| row.include?('S') }
sc = grid[sr].index('S')

PIPE_EXITS = {
  '|' => [[-1, 0], [1, 0]],
  '-' => [[0, -1], [0, 1]],
  'L' => [[-1, 0], [0, 1]],
  'J' => [[-1, 0], [0, -1]],
  '7' => [[1, 0], [0, -1]],
  'F' => [[1, 0], [0, 1]]
}
FACES = {
  '|' => %w[N S],
  '-' => %w[W E],
  'L' => %w[N E],
  'J' => %w[N W],
  '7' => %w[S W],
  'F' => %w[S E]
}
OPP = { 'N' => 'S', 'S' => 'N', 'W' => 'E', 'E' => 'W' }

# Identify the shape of the S tile by which neighbors face it.
open_dirs = []
{ 'N' => [-1, 0], 'S' => [1, 0], 'W' => [0, -1], 'E' => [0, 1] }.each do |dir, (dr, dc)|
  r = sr + dr
  c = sc + dc
  next if r < 0 || c < 0 || r >= gh || c >= gw
  ch = grid[r][c]
  open_dirs << dir if FACES[ch]&.include?(OPP[dir])
end
S_SHAPE = {
  %w[N S] => '|', %w[W E] => '-', %w[N E] => 'L',
  %w[N W] => 'J', %w[S E] => 'F', %w[S W] => '7'
}.transform_keys(&:sort)[open_dirs.sort]
grid[sr][sc] = S_SHAPE

# Walk the main loop once to collect its tiles.
loop_set = Set.new
r = sr
c = sc
dir = PIPE_EXITS[S_SHAPE][0]
loop do
  loop_set << [r, c]
  r += dir[0]
  c += dir[1]
  break if r == sr && c == sc
  exits = PIPE_EXITS[grid[r][c]]
  dir = exits.find { |d| d != [-dir[0], -dir[1]] }
end
part1 = loop_set.size / 2

# Part 2: inflate each tile 3x3, block the pipe cells, flood fill from the
# outside, and count original tiles the outside cannot reach.
S = 3
sh = gh * S
sw = gw * S
blocked = Array.new(sh) { Array.new(sw, false) }
SHAPES = {
  '|' => [[0, 1], [1, 1], [2, 1]],
  '-' => [[1, 0], [1, 1], [1, 2]],
  'L' => [[0, 1], [1, 1], [1, 2]],
  'J' => [[0, 1], [1, 1], [1, 0]],
  '7' => [[2, 1], [1, 1], [1, 0]],
  'F' => [[2, 1], [1, 1], [1, 2]]
}
loop_set.each do |(r, c)|
  SHAPES[grid[r][c]].each do |dr, dc|
    blocked[r * S + dr][c * S + dc] = true
  end
end
visited = Array.new(sh) { Array.new(sw, false) }
queue = []
(0...sh).each do |r|
  [[r, 0], [r, sw - 1]].each do |(rr, cc)|
    unless blocked[rr][cc] || visited[rr][cc]
      visited[rr][cc] = true
      queue << [rr, cc]
    end
  end
end
(0...sw).each do |c|
  [[0, c], [sh - 1, c]].each do |(rr, cc)|
    unless blocked[rr][cc] || visited[rr][cc]
      visited[rr][cc] = true
      queue << [rr, cc]
    end
  end
end
until queue.empty?
  r, c = queue.shift
  [[-1, 0], [1, 0], [0, -1], [0, 1]].each do |dr, dc|
    rr = r + dr
    cc = c + dc
    next if rr < 0 || cc < 0 || rr >= sh || cc >= sw
    next if blocked[rr][cc] || visited[rr][cc]
    visited[rr][cc] = true
    queue << [rr, cc]
  end
end
part2 = 0
(0...gh).each do |r|
  (0...gw).each do |c|
    next if loop_set.include?([r, c])
    outside = (0...S).any? { |dr| (0...S).any? { |dc| visited[r * S + dr][c * S + dc] } }
    part2 += 1 unless outside
  end
end

puts part1
puts part2
