require 'set'

grid = ARGF.readlines.map(&:chomp).reject(&:empty?).map { |line| line.chars.map(&:to_i) }
h = grid.length
w = grid[0].length

DIRS = { 'R' => [0, 1], 'L' => [0, -1], 'U' => [-1, 0], 'D' => [1, 0] }
REV = { 'R' => 'L', 'L' => 'R', 'U' => 'D', 'D' => 'U' }

def dijkstra(grid, h, w, min_run, max_run)
  # state: [r, c, last_dir, consec]
  start_cost = {}
  heap = []
  push = ->(cost, state) {
    heap << [cost, state]
    i = heap.length - 1
    while i > 0
      parent = (i - 1) / 2
      break if heap[parent][0] <= heap[i][0]
      heap[parent], heap[i] = heap[i], heap[parent]
      i = parent
    end
  }
  pop = -> {
    top = heap[0]
    last = heap.pop
    unless heap.empty?
      heap[0] = last
      i = 0
      loop do
        l = 2 * i + 1
        r = l + 1
        smallest = i
        smallest = l if l < heap.length && heap[l][0] < heap[smallest][0]
        smallest = r if r < heap.length && heap[r][0] < heap[smallest][0]
        break if smallest == i
        heap[i], heap[smallest] = heap[smallest], heap[i]
        i = smallest
      end
    end
    top
  }

  push.call(0, [0, 0, nil, 0])
  best = {}
  while heap.length > 0
    cost, (r, c, d, run) = pop.call
    return cost if r == h - 1 && c == w - 1 && (d.nil? || run >= min_run)
    key = [r, c, d, run]
    next if best[key] && best[key] <= cost
    best[key] = cost
    DIRS.each do |nd, (dr, dc)|
      next if d && nd == REV[d]
      nrun = d == nd ? run + 1 : 1
      next if nrun > max_run
      # cannot turn before min_run blocks in the same direction
      next if d && d != nd && run < min_run
      nr = r + dr
      nc = c + dc
      next if nr < 0 || nc < 0 || nr >= h || nc >= w
      push.call(cost + grid[nr][nc], [nr, nc, nd, nrun])
    end
  end
  nil
end

part1 = dijkstra(grid, h, w, 0, 3)
part2 = dijkstra(grid, h, w, 4, 10)
puts part1
puts part2
