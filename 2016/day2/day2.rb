# Advent of Code 2016, Day 2 — Bathroom Security
# Reads the instruction lines on stdin, prints the part 1 code
# (standard 1-9 keypad) and part 2 code (diamond keypad) on two lines.

input = STDIN.read.strip
lines = input.lines.map(&:chomp)

# Part 1: 1 2 3 / 4 5 6 / 7 8 9
KEYPAD1 = {
  [0, 0] => "1", [1, 0] => "2", [2, 0] => "3",
  [0, 1] => "4", [1, 1] => "5", [2, 1] => "6",
  [0, 2] => "7", [1, 2] => "8", [2, 2] => "9"
}

# Part 2: diamond keypad
KEYPAD2 = {
  [2, 0] => "1",
  [1, 1] => "2", [2, 1] => "3", [3, 1] => "4",
  [0, 2] => "5", [1, 2] => "6", [2, 2] => "7", [3, 2] => "8", [4, 2] => "9",
  [1, 3] => "A", [2, 3] => "B", [3, 3] => "C",
  [2, 4] => "D"
}

MOVES = { "U" => [0, -1], "D" => [0, 1], "L" => [-1, 0], "R" => [1, 0] }

def walk(lines, keypad, start)
  pos = start
  code = +""
  lines.each do |line|
    line.each_char do |c|
      dx, dy = MOVES[c]
      np = [pos[0] + dx, pos[1] + dy]
      pos = np if keypad.key?(np)
    end
    code << keypad[pos]
  end
  code
end

puts walk(lines, KEYPAD1, [1, 1])
puts walk(lines, KEYPAD2, [0, 2])
