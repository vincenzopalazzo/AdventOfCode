sections = ARGF.read.split("\n\n")
workflows = {}
sections[0].lines.each do |line|
  line = line.chomp
  name = line[0...line.index('{')]
  body = line[(name.length + 1)...-1]
  workflows[name] = body.split(',')
end
parts = sections[1].lines.map do |line|
  line = line.chomp[1..-2]
  line.split(',').to_h { |kv| k, v = kv.split('='); [k.to_sym, v.to_i] }
end

def run(workflows, part, wf)
  loop do
    case wf
    when 'A' then return true
    when 'R' then return false
    end
    rules = workflows[wf]
    rules.each_with_index do |rule, i|
      if i == rules.length - 1
        wf = rule
        break
      end
      cond, dest = rule.split(':', 2)
      cat = cond[0].to_sym
      op = cond[1]
      val = cond[2..].to_i
      if op == '<' ? part[cat] < val : part[cat] > val
        wf = dest
        break
      end
    end
  end
end

part1 = parts.sum { |p| run(workflows, p, 'in') ? p.values.sum : 0 }
puts part1

# part 2: count distinct xmas ranges accepted
def count_accepted(workflows, wf, ranges)
  return ranges.values.map { |r| [r[:lo], r[:hi]] }.reduce(1) { |acc, (lo, hi)| acc * (hi - lo + 1) } if wf == 'A'
  return 0 if wf == 'R'
  total = 0
  current = ranges.dup
  workflows[wf].each do |rule|
    if rule.include?(':')
      cond, dest = rule.split(':', 2)
      cat = cond[0].to_sym
      op = cond[1]
      val = cond[2..].to_i

      lo_r = current[cat]
      if op == '<'
        true_lo, true_hi = lo_r[:lo], [lo_r[:hi], val - 1].min
        false_lo, false_hi = [lo_r[:lo], val].max, lo_r[:hi]
      else
        true_lo, true_hi = [lo_r[:lo], val + 1].max, lo_r[:hi]
        false_lo, false_hi = lo_r[:lo], [lo_r[:hi], val].min
      end

      if true_lo <= true_hi
        sub = current.dup
        sub[cat] = { lo: true_lo, hi: true_hi }
        total += count_accepted(workflows, dest, sub)
      end
      if false_lo <= false_hi
        current = current.dup
        current[cat] = { lo: false_lo, hi: false_hi }
      else
        return total
      end
    else
      total += count_accepted(workflows, rule, current)
      return total
    end
  end
  total
end

all = { x: { lo: 1, hi: 4000 }, m: { lo: 1, hi: 4000 }, a: { lo: 1, hi: 4000 }, s: { lo: 1, hi: 4000 } }
puts count_accepted(workflows, 'in', all)
