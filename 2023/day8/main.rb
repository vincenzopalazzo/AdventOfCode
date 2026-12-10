lines = ARGF.readlines.map(&:chomp).reject { |l| l.strip.empty? }
instructions = lines[0].strip
nodes = lines[1..].each_with_object({}) do |l, h|
  m = l.match(/([A-Z0-9]+) = \(([A-Z0-9]+), ([A-Z0-9]+)\)/)
  h[m[1]] = [m[2], m[3]]
end

def steps(start, instructions, nodes, goal)
  steps = 0
  cur = start
  len = instructions.length
  loop do
    cur = nodes[cur][instructions[steps % len] == 'L' ? 0 : 1]
    steps += 1
    return steps if goal == :any_z ? cur.end_with?('Z') : cur == goal
  end
end

part1 = nodes.key?('AAA') ? steps('AAA', instructions, nodes, 'ZZZ') : nil

def lcm(a, b)
  a / a.gcd(b) * b
end

starts = nodes.keys.select { |k| k.end_with?('A') }
part2 = starts.map { |s| steps(s, instructions, nodes, :any_z) }.reduce(1) { |a, b| lcm(a, b) }

puts part1
puts part2
