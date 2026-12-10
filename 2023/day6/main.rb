lines = ARGF.readlines
times = lines[0].split(":")[1].split.map(&:to_i)
dists = lines[1].split(":")[1].split.map(&:to_i)

def winning_ways(t, d)
  disc = t * t - 4 * d
  return 0 if disc <= 0
  root = Math.sqrt(disc)
  lo = ((t - root) / 2).floor + 1
  hi = ((t + root) / 2).ceil - 1
  hi - lo + 1
end

part1 = times.zip(dists).map { |t, d| winning_ways(t, d) }.reduce(1, :*)
big_t = lines[0].split(":")[1].gsub(/\s/, "").to_i
big_d = lines[1].split(":")[1].gsub(/\s/, "").to_i
part2 = winning_ways(big_t, big_d)

puts part1
puts part2
