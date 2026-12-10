grid = ARGF.readlines.map(&:chomp).reject(&:empty?).map(&:chars)
h = grid.length
w = grid[0].length
sr = sc = nil
(0...h).each do |r|
  (0...w).each do |c|
    if grid[r][c] == 'S'
      sr = r; sc = c
      grid[r][c] = '.'
    end
  end
end

def dists(grid, h, w, sr, sc, max_steps)
  dist = {}
  seen = {}
  seen[[sr, sc]] = 0
  queue = [[sr, sc, 0]]
  until queue.empty?
    r, c, d = queue.shift
    dist[[r, c]] = d
    break if d >= max_steps
    [[1, 0], [-1, 0], [0, 1], [0, -1]].each do |dr, dc|
      nr = r + dr; nc = c + dc
      tilem = grid[nr % h][nc % w]
      next if tilem == '#'
      key = [nr, nc]
      next if seen.key?(key)
      seen[key] = d + 1
      queue << [nr, nc, d + 1]
    end
  end
  dist
end

dist_fin = dists(grid, h, w, sr, sc, 327)

def count_steps(dist_fin, n)
  dist_fin.count { |_, d| d <= n && (n - d) % 2 == 0 }
end

puts count_steps(dist_fin, 64)

p65 = count_steps(dist_fin, 65)
p196 = count_steps(dist_fin, 196)
p327 = count_steps(dist_fin, 327)

n = (26_501_365 - 65) / 131
diff1 = p196 - p65
diff2 = p327 - p196
a2 = (diff2 - diff1) / 2
b2 = diff1 - a2
c = p65
puts a2 * n * n + b2 * n + c
