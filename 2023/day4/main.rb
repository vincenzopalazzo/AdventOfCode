require 'set'

cards = ARGF.readlines.map(&:chomp).reject(&:empty?).map do |line|
  m = line.match(/Card\s+\d+: (.*) \| (.*)/)
  winning = m[1].split.map(&:to_i).to_set
  m[2].split.map(&:to_i).count { |n| winning.include?(n) }
end

part1 = cards.sum { |w| w.zero? ? 0 : 1 << (w - 1) }

copies = Array.new(cards.length, 1)
cards.each_with_index do |w, i|
  (1..w).each { |k| copies[i + k] += copies[i] if i + k < cards.length }
end
part2 = copies.sum

puts part1
puts part2
