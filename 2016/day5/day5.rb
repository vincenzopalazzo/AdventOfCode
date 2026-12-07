# Advent of Code 2016, Day 5 — How About a Nice Game of Chess?
# Reads the Door ID on stdin, prints part 1 (characters appended in order)
# and part 2 (characters placed at positions given by the 6th hex digit).
require "digest"

door_id = STDIN.read.strip

part1 = +""
p2 = Array.new(8)
filled = 0
i = 0
while part1.length < 8 || filled < 8
  h = Digest::MD5.hexdigest(door_id + i.to_s)
  if h.start_with?("00000")
    if part1.length < 8
      part1 << h[5]
    end
    if filled < 8 && /^[0-7]$/.match?(h[5]) && p2[h[5].to_i].nil?
      p2[h[5].to_i] = h[6]
      filled += 1
    end
  end
  i += 1
end

puts part1
puts p2.join
