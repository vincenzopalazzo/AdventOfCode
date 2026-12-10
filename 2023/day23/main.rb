grid = ARGF.readlines.map(&:chomp).reject(&:empty?).map(&:chars)
h = grid.length
w = grid[0].length
sr, sc = 0, grid[0].index('.')
er, ec = h - 1, grid[h - 1].index('.')

DIRS = [[1, 0], [-1, 0], [0, 1], [0, -1]]
SLOPE = { '^' => [-1, 0], 'v' => [1, 0], '<' => [0, -1], '>' => [0, 1] }

invalid = ->(r, c) { r < 0 || c < 0 || r >= h || c >= w || grid[r][c] == '#' }

# ---- part 1: longest path following slope directions (cells, simple path) ----
best = 0
visited = {}
dfs = nil
dfs = lambda do |r, c, steps|
  if r == er && c == ec
    best = [best, steps].max
    return
  end
  cell = grid[r][c]
  dirs = SLOPE.key?(cell) ? [SLOPE[cell]] : DIRS
  dirs.each do |dr, dc|
    nr = r + dr; nc = c + dc
    next if invalid.call(nr, nc)
    next if visited[[nr, nc]]
    visited[[nr, nc]] = true
    dfs.call(nr, nc, steps + 1)
    visited[[nr, nc]] = false
  end
end
visited[[sr, sc]] = true
dfs.call(sr, sc, 0)
puts best

# ---- part 2: compress corridors, slopes ignored, simple path ----
is_node = {}
(0...h).each do |r|
  (0...w).each do |c|
    next if grid[r][c] == '#'
    deg = DIRS.count do |dr, dc|
      nr = r + dr; nc = c + dc
      !invalid.call(nr, nc)
    end
    is_node[[r, c]] = true if deg != 2 || (r == sr && c == sc) || (r == er && c == ec)
  end
end
adj = Hash.new { |hash, key| hash[key] = [] }
is_node.each_key do |node|
  r, c = node
  DIRS.each do |dr, dc|
    nr = r + dr; nc = c + dc
    next if invalid.call(nr, nc)
    steps = 1
    prev = node
    cur = [nr, nc]
    loop do
      if is_node[cur]
        adj[node] << [cur, steps]
        break
      end
      nxt = DIRS.map { |dr2, dc2| [cur[0] + dr2, cur[1] + dc2] }
                      .reject { |pos| invalid.call(pos[0], pos[1]) || pos == prev }
      break if nxt.length != 1
      prev, cur = cur, nxt[0]
      steps += 1
    end
  end
end

best2 = 0
visited2 = {}
dfs2 = nil
dfs2 = lambda do |node, dist|
  if node == [er, ec]
    best2 = [best2, dist].max
    return
  end
  adj[node].each do |(nxt, weight)|
    next if visited2[nxt]
    visited2[nxt] = true
    dfs2.call(nxt, dist + weight)
    visited2[nxt] = false
  end
end
visited2[[sr, sc]] = true
dfs2.call([sr, sc], 0)
puts best2
