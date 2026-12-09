WORDS = {
  'one' => '1', 'two' => '2', 'three' => '3', 'four' => '4', 'five' => '5',
  'six' => '6', 'seven' => '7', 'eight' => '8', 'nine' => '9'
}.freeze

def digits(line, spelled:)
  found = []
  line.chars.each_with_index do |c, i|
    found << c if c =~ /[0-9]/
    next unless spelled

    WORDS.each do |w, d|
      found << d if line[i..].start_with?(w)
    end
  end
  found
end

one = two = 0
ARGF.readlines.each do |line|
  line = line.chomp
  d1 = digits(line, spelled: false)
  one += (d1.first + d1.last).to_i if d1.any?
  d2 = digits(line, spelled: true)
  two += (d2.first + d2.last).to_i
end
puts one
puts two
