ORDER1 = %w[A K Q J T 9 8 7 6 5 4 3 2]
ORDER2 = %w[A K Q T 9 8 7 6 5 4 3 2 J]
RANK1 = ORDER1.each_with_index.to_h
RANK2 = ORDER2.each_with_index.to_h

hands = ARGF.readlines.reject { |l| l.strip.empty? }.map do |l|
  h, b = l.split
  [h, b.to_i]
end

def type_rank(hand, joker = false)
  counts = hand.chars.each_with_object(Hash.new(0)) { |c, h| h[c] += 1 }
  if joker && counts['J'].positive? && counts['J'] < 5
    best = counts.reject { |k, _| k == 'J' }.max_by { |_, v| v }
    counts[best[0]] += counts.delete('J')
  end
  freq = counts.values.sort.reverse
  case freq
  when [5] then 6
  when [4, 1] then 5
  when [3, 2] then 4
  when [3, 1, 1] then 3
  when [2, 2, 1] then 2
  when [2, 1, 1, 1] then 1
  else 0
  end
end

# sort_by ascending gives weakest first: type asc, then card order asc (A highest = index 0 strongest), so invert sign.
sorted1 = hands.sort_by { |h, _| [type_rank(h), *h.chars.map { |c| -RANK1[c] }] }
sorted2 = hands.sort_by { |h, _| [type_rank(h, true), *h.chars.map { |c| -RANK2[c] }] }

part1 = sorted1.each_with_index.sum { |(_, bid), i| bid * (i + 1) }
part2 = sorted2.each_with_index.sum { |(_, bid), i| bid * (i + 1) }

puts part1
puts part2
