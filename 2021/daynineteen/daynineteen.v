module daynineteen

import utils

struct Scanner {
mut:
	id     int
	points [][]i64
}

fn parse_i64(s string) i64 {
	mut v := i64(0)
	mut neg := false
	mut k := 0
	if s.len > 0 && s[0] == `-` {
		neg = true
		k = 1
	}
	for k < s.len {
		c := s[k]
		if c < `0` || c > `9` {
			break
		}
		v = v * 10 + i64(c - `0`)
		k += 1
	}
	if neg {
		return -v
	}
	return v
}

fn parse_scans(lines []string) []Scanner {
	mut out := []Scanner{}
	mut cur := &Scanner{}
	mut has_cur := false
	for raw in lines {
		s := raw.trim_space()
		if s.len == 0 {
			continue
		}
		if s.starts_with('---') {
			if has_cur {
				out << *cur
			}
			cur = &Scanner{
				id:     out.len
				points: [][]i64{}
			}
			has_cur = true
			continue
		}
		parts := s.split(',')
		if parts.len == 3 {
			cur.points << [parse_i64(parts[0]), parse_i64(parts[1]), parse_i64(parts[2])]
		}
	}
	if has_cur {
		out << *cur
	}
	return out
}

fn rotations() [][]i64 {
	mut out := [][]i64{}
	axes := [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]
	parity := [1, -1, -1, 1, 1, -1]
	for p in 0 .. 6 {
		for mask in 0 .. 8 {
			mut s := [1, 1, 1]
			if mask & 1 != 0 {
				s[0] = -1
			}
			if mask & 2 != 0 {
				s[1] = -1
			}
			if mask & 4 != 0 {
				s[2] = -1
			}
			det := parity[p] * s[0] * s[1] * s[2]
			if det != 1 {
				continue
			}
			mut m := [i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0), i64(0)]
			for i in 0 .. 3 {
				m[3 * i + axes[p][i]] = i64(s[i])
			}
			out << m
		}
	}
	return out
}

fn apply_mat(m []i64, p []i64) []i64 {
	return [
		m[0] * p[0] + m[1] * p[1] + m[2] * p[2],
		m[3] * p[0] + m[4] * p[1] + m[5] * p[2],
		m[6] * p[0] + m[7] * p[1] + m[8] * p[2],
	]
}

fn mul_mat(a []i64, b []i64) []i64 {
	mut c := []i64{len: 9}
	for i in 0 .. 3 {
		for j in 0 .. 3 {
			c[3 * i + j] = a[3 * i + 0] * b[0 * 3 + j] + a[3 * i + 1] * b[1 * 3 + j] + a[3 * i + 2] * b[2 * 3 + j]
		}
	}
	return c
}

fn rotate_points(rot []i64, pts [][]i64) [][]i64 {
	mut out := [][]i64{}
	for p in pts {
		out << apply_mat(rot, p)
	}
	return out
}

fn match_scans(a Scanner, b Scanner, rots [][]i64) ([]i64, []i64, bool) {
	mut identity := [i64(1), i64(0), i64(0), i64(0), i64(1), i64(0), i64(0), i64(0), i64(1)]
	for rot in rots {
		rp := rotate_points(rot, b.points)
		mut cnt := map[string]int{}
		mut best_c := 0
		mut best_k := ''
		for pa in a.points {
			for pb in rp {
				k := '${pa[0] - pb[0]},${pa[1] - pb[1]},${pa[2] - pb[2]}'
				c := cnt[k] + 1
				cnt[k] = c
				if c > best_c {
					best_c = c
					best_k = k
				}
			}
		}
		if best_c >= 12 {
			parts := best_k.split(',')
			delta := [parse_i64(parts[0]), parse_i64(parts[1]), parse_i64(parts[2])]
			_ = identity
			return rot, delta, true
		}
	}
	return []i64{}, []i64{}, false
}

struct Solve {
mut:
	abs_rot [][]i64
	abs_pos [][]i64
	known   []bool
}

fn solve(scans []Scanner) Solve {
	n := scans.len
	mut res := Solve{
		abs_rot: [][]i64{len: n}
		abs_pos: [][]i64{len: n}
		known:   []bool{len: n, cap: n}
	}
	rots := rotations()
	for i in 0 .. n {
		res.known[i] = false
		res.abs_rot[i] = [i64(1), i64(0), i64(0), i64(0), i64(1), i64(0), i64(0), i64(0), i64(1)]
		res.abs_pos[i] = [i64(0), i64(0), i64(0)]
	}
	res.known[0] = true
	mut queue := []int{cap: n}
	queue << 0
	for queue.len > 0 {
		i := queue[0]
		queue.delete(0)
		for j in 0 .. n {
			if res.known[j] {
				continue
			}
			rot, delta, ok := match_scans(scans[i], scans[j], rots)
			if !ok {
				continue
			}
			res.abs_rot[j] = mul_mat(res.abs_rot[i], rot)
			off := apply_mat(res.abs_rot[i], delta)
			res.abs_pos[j] = [
				res.abs_pos[i][0] + off[0],
				res.abs_pos[i][1] + off[1],
				res.abs_pos[i][2] + off[2],
			]
			res.known[j] = true
			queue << j
		}
	}
	return res
}

pub fn beacon_count(path string) int {
	scans := parse_scans(utils.get_input_from_file(path))
	res := solve(scans)
	mut uniq := map[string]bool{}
	for i in 0 .. scans.len {
		if !res.known[i] {
			continue
		}
		for p in scans[i].points {
			apts := apply_mat(res.abs_rot[i], p)
			k := '${apts[0] + res.abs_pos[i][0]},${apts[1] + res.abs_pos[i][1]},${apts[2] + res.abs_pos[i][2]}'
			uniq[k] = true
		}
	}
	return uniq.len
}

pub fn max_manhattan(path string) i64 {
	scans := parse_scans(utils.get_input_from_file(path))
	res := solve(scans)
	mut best := i64(0)
	for i in 0 .. scans.len {
		for j in i + 1 .. scans.len {
			mut dx := res.abs_pos[i][0] - res.abs_pos[j][0]
			mut dy := res.abs_pos[i][1] - res.abs_pos[j][1]
			mut dz := res.abs_pos[i][2] - res.abs_pos[j][2]
			if dx < 0 {
				dx = -dx
			}
			if dy < 0 {
				dy = -dy
			}
			if dz < 0 {
				dz = -dz
			}
			d := dx + dy + dz
			if d > best {
				best = d
			}
		}
	}
	return best
}
