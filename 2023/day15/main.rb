seq = ARGF.read.chomp

def hash(s)
  cur = 0
  s.each_byte do |b|
    cur = ((cur + b) * 17) % 256
  end
  cur
end

steps = seq.split(',')
puts steps.sum { |s| hash(s) }

boxes = Hash.new { |h, k| h[k] = [] }
steps.each do |step|
  if step.end_with?('-')
    label = step[0..-2]
    box = boxes[hash(label)]
    idx = box.index { |e| e[0] == label }
    box.delete_at(idx) if idx
  else
    label, focal = step.split('=')
    focal = focal.to_i
    box = boxes[hash(label)]
    idx = box.index { |e| e[0] == label }
    if idx
      box[idx] = [label, focal]
    else
      box << [label, focal]
    end
  end
end

focusing = boxes.sum do |b, entries|
  entries.each_with_index.sum { |(label, focal), i| (b + 1) * (i + 1) * focal }
end
puts focusing
