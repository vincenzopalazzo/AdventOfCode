adj = Hash.new { |h, k| h[k] = {} }
ARGF.readlines.each do |line|
  left, right = line.chomp.split(': ')
  right.split.each do |other|
    adj[left][other] = 1
    adj[other][left] = 1
  end
end

active = adj.keys
members = {}
active.each { |k| members[k] = [k] }

best_weight = Float::INFINITY
best_members = nil

while active.length > 1
  # one phase: grow set A from an arbitrary start
  start = active[0]
  in_a = { start => true }
  weights = {}
  adj[start].each { |k, w| weights[k] = w unless in_a[k] }
  last = start
  second_last = start
  (active.length - 1).times do
    best_v = nil
    best_w = -1
    weights.each do |k, w|
      if !in_a[k] && w > best_w
        best_w = w
        best_v = k
      end
    end
    break if best_v.nil?
    second_last = last
    in_a[best_v] = true
    last = best_v
    adj[best_v].each do |k, w|
      weights[k] = (weights[k] || 0) + w unless in_a[k]
    end
  end
  # cut weight = weight of edges from `last` to A\{last}
  cut = adj[last].sum { |k, w| in_a[k] ? w : 0 }
  if cut < best_weight
    best_weight = cut
    best_members = members[last]
  end
  # merge `last` into `second_last`
  a = second_last
  b = last
  adj[b].each do |k, w|
    next if k == a
    adj[a][k] = (adj[a][k] || 0) + w
    adj[k][a] = (adj[k][a] || 0) + w
    adj[k].delete(b)
  end
  adj[a].delete(b)
  adj[b] = nil
  adj.delete(b)
  members[a] = members[a] + members[b]
  members.delete(b)
  active = active.reject { |k| k == b }
end

total = adj.keys.length # 1 merged component remains
big = members[active[0]]
small = big - best_members
puts (best_members.length) * (big.length - best_members.length)
