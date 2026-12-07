# Advent of Code 2016, Day 4 — Security Through Obscurity
# Reads room entries on stdin, prints part 1 (sum of sector IDs of real rooms)
# and part 2 (sector ID of the room whose decrypted name mentions northpole objects).

rooms = STDIN.read.strip.lines.map(&:strip)

def real?(entry)
  md = entry.match(/\A([a-z-]+)-(\d+)\[([a-z]+)\]\z/)
  enc, checksum = md[1], md[3]
  letters = enc.delete("-")
  counts = Hash.new(0)
  letters.each_char { |c| counts[c] += 1 }
  top = letters.chars.uniq.sort_by { |c| [-counts[c], c] }.first(5).join
  top == checksum
end

part1 = 0
northpole_sector = nil
rooms.each do |entry|
  next unless real?(entry)
  md = entry.match(/\A([a-z-]+)-(\d+)\[/)
  enc, sector = md[1], md[2].to_i
  part1 += sector
  dec = enc.tr("a-z", (("a".."z").to_a * 2)[sector % 26, 26].join)
  northpole_sector = sector if dec.include?("northpole")
end

puts part1
puts northpole_sector
