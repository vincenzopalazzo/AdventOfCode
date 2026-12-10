modules = {}
destinations = {}
ARGF.readlines.each do |line|
  line = line.chomp
  name, dests = line.split(' -> ')
  type = :plain
  case name[0]
  when '%' then type = :flip; name = name[1..]
  when '&' then type = :conj; name = name[1..]
  end
  type = :broadcaster if name == 'broadcaster'
  modules[name] = type
  destinations[name] = dests.split(', ')
end

inputs = Hash.new { |h, k| h[k] = [] }
destinations.each do |src, dests|
  dests.each { |d| inputs[d] << src }
end

flip_state = {}
conj_state = {}
modules.each do |n, t|
  if t == :flip then flip_state[n] = false
  elsif t == :conj then conj_state[n] = {}
  end
end
inputs.each do |n, ins|
  if conj_state.key?(n)
    ins.each { |i| conj_state[n][i] = false }
  end
end

feeder = destinations.select { |_, v| v.include?('rx') }.keys[0]
feeder_inputs = inputs[feeder] || []

low_total = 0
high_total = 0
press = 0
seen = {}

loop do
  press += 1
  count_turn = press <= 1000
  low_total += 1 if count_turn # button -> broadcaster
  queue = [['button', 'broadcaster', false]]
  until queue.empty?
    src, dst, is_high = queue.shift
    emit = ->(out) {
      if count_turn
        out ? high_total += 1 : low_total += 1
      end
    }
    case modules[dst]
    when :broadcaster, :plain
      (destinations[dst] || []).each do |d|
        queue << [dst, d, is_high]
        emit.call(is_high)
      end
    when :flip
      if !is_high
        flip_state[dst] = !flip_state[dst]
        out = flip_state[dst]
        (destinations[dst] || []).each do |d|
          queue << [dst, d, out]
          emit.call(out)
        end
      end
    when :conj
      conj_state[dst][src] = is_high
      out = conj_state[dst].values.all? ? false : true
      (destinations[dst] || []).each do |d|
        queue << [dst, d, out]
        emit.call(out)
      end
    end
    if dst == feeder && is_high
      seen[src] = press unless seen[src]
    end
  end
  break if (feeder_inputs.empty? || feeder_inputs.all? { |f| seen[f] }) && press > 1000
  break if press > 200_000
end

puts low_total * high_total
if feeder_inputs.any? && feeder_inputs.all? { |f| seen[f] }
  puts seen.values.reduce(1) { |acc, v| acc / acc.gcd(v) * v }
else
  puts 'unsolved'
end
