LIMITS = { 'red' => 12, 'green' => 13, 'blue' => 14 }.freeze

one = two = 0
ARGF.readlines.each do |line|
  m = line.match(/Game (\d+): (.*)/)
  id = m[1].to_i
  max = Hash.new(0)
  m[2].split(';').each do |set|
    set.scan(/(\d+) (red|green|blue)/).each { |n, c| max[c] = [max[c], n.to_i].max }
  end
  one += id if LIMITS.all? { |c, l| max[c] <= l }
  two += max['red'] * max['green'] * max['blue']
end
puts one
puts two
