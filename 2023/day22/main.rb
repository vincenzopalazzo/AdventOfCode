bricks = ARGF.readlines.map(&:chomp).reject(&:empty?).map do |l|
  a, b = l.split('~')
  x1, y1, z1 = a.split(',').map(&:to_i)
  x2, y2, z2 = b.split(',').map(&:to_i)
  { x1: [x1, x2].min, x2: [x1, x2].max, y1: [y1, y2].min, y2: [y1, y2].max, z1: [z1, z2].min, z2: [z1, z2].max }
end

bricks.each_with_index do |b, i|
  b[:id] = i
end
bricks.sort_by! { |b| [b[:z1], b[:x1], b[:y1]] }

height = {} # [x,y] => top z
supporting = Array.new(bricks.length) { [] }
supported_by = Array.new(bricks.length) { [] }

bricks.each_with_index do |b, i|
  drop_to = 1
  cells = []
  (b[:x1]..b[:x2]).each do |x|
    (b[:y1]..b[:y2]).each { |y| cells << [x, y] }
  end
  cells.each do |x, y|
    drop_to = [drop_to, (height[[x, y]] || 0) + 1].max
  end
  delta = b[:z1] - drop_to
  b[:z1] -= delta
  b[:z2] -= delta
  cells.each do |x, y|
    if (height[[x, y]] || 0) == b[:z1] - 1 && b[:z1] > 1
      # supported by whatever brick was below
    end
    height[[x, y]] = b[:z2]
  end
end

# compute support relationships on settled stack
top_of = {} # [x,y,z] -> brick id
bricks.each_with_index do |b, i|
  (b[:x1]..b[:x2]).each do |x|
    (b[:y1]..b[:y2]).each do |y|
      (b[:z1]..b[:z2]).each { |z| top_of[[x, y, z]] = i }
    end
  end
end

bricks.each_with_index do |b, i|
  next if b[:z1] == 1
  supporters = []
  (b[:x1]..b[:x2]).each do |x|
    (b[:y1]..b[:y2]).each do |y|
      id = top_of[[x, y, b[:z1] - 1]]
      supporters << id if id
    end
  end
  supporters = supporters.uniq
  supported_by[i] = supporters
  supporters.each do |s|
    supporting[s] << i
  end
end

count1 = 0
bricks.each_with_index do |_b, i|
  safe = supporting[i].all? do |j|
    supported_by[j].length > 1
  end
  count1 += 1 if safe
end
puts count1

count2 = 0
bricks.each_with_index do |_b, i|
  fallen = {}
  falling = supporting[i].dup
  while (j = falling.pop)
    supporters = supported_by[j]
    if supporters.all? { |s| fallen[s] || s == i }
      unless fallen[j]
        fallen[j] = true
        falling.concat(supporting[j])
      end
    end
  end
  count2 += fallen.length
end
puts count2
