lines = ARGF.readlines.map(&:chomp).reject(&:empty?)
hails = lines.map do |l|
  pos, vel = l.split(' @ ')
  px, py, pz = pos.split(',').map(&:to_i)
  vx, vy, vz = vel.split(',').map(&:to_i)
  { p: [px, py, pz], v: [vx, vy, vz] }
end

lo = (ENV['AREA_LO'] || 200_000_000_000_000).to_i
hi = (ENV['AREA_HI'] || 400_000_000_000_000).to_i

# ---- part 1: 2D path intersections within [lo, hi] ----
count = 0
hails.combination(2) do |a, b|
  ax, ay = a[:p][0], a[:p][1]
  bx, by = b[:p][0], b[:p][1]
  adx, ady = a[:v][0], a[:v][1]
  bdx, bdy = b[:v][0], b[:v][1]
  d = Rational(adx * bdy - ady * bdx)
  next if d.zero?
  t1 = Rational((bx - ax) * bdy - (by - ay) * bdx, d)
  t2 = Rational((bx - ax) * ady - (by - ay) * adx, d)
  next if t1 < 0 || t2 < 0
  ix = ax + t1 * adx
  iy = ay + t1 * ady
  count += 1 if ix >= lo && ix <= hi && iy >= lo && iy <= hi
end
puts count

# ---- part 2: find rock position/velocity ----
p0, p1, p2 = hails[0], hails[1], hails[2]
pairs = [[p0, p1], [p0, p2], [p1, p2]]
equilibrium = lambda do |v, a, b|
  d = [a[:p][0] - b[:p][0], a[:p][1] - b[:p][1], a[:p][2] - b[:p][2]]
  av = [a[:v][0] - v[0], a[:v][1] - v[1], a[:v][2] - v[2]]
  bv = [b[:v][0] - v[0], b[:v][1] - v[1], b[:v][2] - v[2]]
  cx = av[1] * bv[2] - av[2] * bv[1]
  cy = av[2] * bv[0] - av[0] * bv[2]
  cz = av[0] * bv[1] - av[1] * bv[0]
  d[0] * cx + d[1] * cy + d[2] * cz
end

v = [0.0, 0.0, 0.0]
60.times do
  fs = pairs.map { |a, b| equilibrium.call(v, a, b) }
  break if fs.all? { |f| f.abs < 1e-9 }
  j = pairs.each_with_index.map do |(a, b), i|
    (0...3).map do |k|
      eps = 1e-7
      vp, vm = v.dup, v.dup
      vp[k] += eps; vm[k] -= eps
      (equilibrium.call(vp, a, b) - equilibrium.call(vm, a, b)) / (2 * eps)
    end
  end
  # 3x3 gaussian elimination: j.delta = -fs
  a2 = j.map(&:dup)
  b2 = fs.map(&:-@)
  (0...3).each do |col|
    piv = (col...3).max_by { |row| a2[row][col].abs }
    a2[col], a2[piv] = a2[piv], a2[col]
    b2[col], b2[piv] = b2[piv], b2[col]
    (col + 1...3).each do |row|
      fac = a2[row][col] / a2[col][col]
      (col...3).each { |k| a2[row][k] -= fac * a2[col][k] }
      b2[row] -= fac * b2[col]
    end
  end
  delta = Array.new(3, 0.0)
  2.downto(0) do |row|
    s = b2[row] - ((row + 1)...3).sum { |k| a2[row][k] * delta[k] }
    delta[row] = s / a2[row][row]
  end
  v = v.zip(delta).map { |x, d| x + d }
end
vel = v.map(&:round)

# recover exact rock position from the first two hailstones
arm = [vel[0] - p0[:v][0], vel[1] - p0[:v][1], vel[2] - p0[:v][2]]
rel = [p1[:v][0] - p0[:v][0], p1[:v][1] - p0[:v][1], p1[:v][2] - p0[:v][2]]
dd = [p0[:p][0] - p1[:p][0], p0[:p][1] - p1[:p][1], p0[:p][2] - p1[:p][2]]
det = arm[0] * rel[1] - arm[1] * rel[0]
s = Rational(dd[0] * rel[1] - dd[1] * rel[0], det)
t_b = Rational(arm[0] * dd[1] - arm[1] * dd[0], det)
t_a = s + t_b
pos = p0[:p].each_with_index.map { |coord, i| coord - t_a * (vel[i] - p0[:v][i]) }
pos_i = pos.map(&:to_i)
puts pos_i[0] + pos_i[1] + pos_i[2]
