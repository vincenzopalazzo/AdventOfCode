grid = ARGF.readlines.map(&:chomp).reject(&:empty?).map(&:chars)
h = grid.length
w = grid[0].length

DIR = { 'R' => [0, 1], 'L' => [0, -1], 'U' => [-1, 0], 'D' => [1, 0] }

def energized(grid, h, w, r, c, dir)
  visited = {}
  stack = [[r, c, dir]]
  while (state = stack.pop)
    r, c, d = state
    next if visited[state]
    visited[state] = true
    tile = grid[r][c]
    case tile
    when '.'
      spawn(stack, grid, h, w, r, c, d)
    when '/'
      newd = { 'R' => 'U', 'L' => 'D', 'U' => 'R', 'D' => 'L' }[d]
      spawn(stack, grid, h, w, r, c, newd)
    when '\\'
      newd = { 'R' => 'D', 'L' => 'U', 'U' => 'L', 'D' => 'R' }[d]
      spawn(stack, grid, h, w, r, c, newd)
    when '|'
      if d == 'U' || d == 'D'
        spawn(stack, grid, h, w, r, c, d)
      else
        spawn(stack, grid, h, w, r, c, 'U')
        spawn(stack, grid, h, w, r, c, 'D')
      end
    when '-'
      if d == 'L' || d == 'R'
        spawn(stack, grid, h, w, r, c, d)
      else
        spawn(stack, grid, h, w, r, c, 'L')
        spawn(stack, grid, h, w, r, c, 'R')
      end
    end
  end
  visited.keys.map { |r, c, _| [r, c] }.uniq.length
end

def spawn(stack, grid, h, w, r, c, d)
  nr = r + DIR[d][0]
  nc = c + DIR[d][1]
  return if nr < 0 || nc < 0 || nr >= h || nc >= w
  stack.push([nr, nc, d])
end

puts energized(grid, h, w, 0, 0, 'R')

best = 0
(0...h).each do |r|
  best = [best, energized(grid, h, w, r, 0, 'R')].max
  best = [best, energized(grid, h, w, r, w - 1, 'L')].max
end
(0...w).each do |c|
  best = [best, energized(grid, h, w, 0, c, 'D')].max
  best = [best, energized(grid, h, w, h - 1, c, 'U')].max
end
puts best
