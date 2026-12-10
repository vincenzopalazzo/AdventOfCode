lines = ARGF.readlines.map(&:chomp).reject(&:empty?)

DIR = { 'R' => [0, 1], 'D' => [1, 0], 'L' => [0, -1], 'U' => [-1, 0] }

def polygon_area(points)
  area = 0
  points.each_with_index do |(x1, y1), i|
    x2, y2 = points[(i + 1) % points.length]
    area += x1 * y2 - x2 * y1
  end
  area.abs / 2.0
end

def solve(steps)
  x = 0
  y = 0
  points = [[x, y]]
  perimeter = 0
  steps.each do |dir, dist|
    dx, dy = DIR[dir]
    x += dx * dist
    y += dy * dist
    perimeter += dist
    points << [x, y]
  end
  polygon_area(points).to_i + perimeter / 2 + 1
end

part1 = solve(lines.map { |l| d, n, _ = l.split(' '); [d, n.to_i] })

DIRMAP = { '0' => 'R', '1' => 'D', '2' => 'L', '3' => 'U' }
part2 = solve(lines.map do |l|
  hex = l.split(' ')[2][2..-2] # strip (# and )
  dist = hex[0..4].to_i(16)
  [DIRMAP[hex[5]], dist]
end)

puts part1
puts part2
