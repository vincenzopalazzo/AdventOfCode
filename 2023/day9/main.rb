histories = ARGF.readlines.map { |l| l.split.map(&:to_i) }

def extrapolate(nums, forward)
  rows = [nums]
  until rows.last.all?(&:zero?)
    rows << rows.last.each_cons(2).map { |a, b| b - a }
  end
  rows.reverse_each.reduce(0) do |acc, row|
    next acc if row.empty?
    forward ? row.last + acc : row.first - acc
  end
end

puts histories.sum { |h| extrapolate(h, true) }
puts histories.sum { |h| extrapolate(h, false) }
