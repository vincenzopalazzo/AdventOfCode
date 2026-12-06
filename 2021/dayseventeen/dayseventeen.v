module dayseventeen

import utils

struct Target {
mut:
	xmin int
	xmax int
	ymin int
	ymax int
}

fn parse(path string) Target {
	lines := utils.get_input_from_file(path)
	s := if lines.len > 0 { lines[0].trim_space() } else { '' }
	xpart := s.index('x=') or { 0 }
	ypart := s.index('y=') or { 0 }
	xrange := s[xpart + 2 .. ypart - 2]
	yrange := s[ypart + 2 .. s.len]
	xs := xrange.split('..')
	ys := yrange.split('..')
	return Target{xs[0].int(), xs[1].int(), ys[0].int(), ys[1].int()}
}

pub fn max_height(path string) int {
	t := parse(path)
	v := -t.ymin - 1
	return v * (v + 1) / 2
}

fn hits(vx int, vy int, t Target) bool {
	mut x := 0
	mut y := 0
	mut px := vx
	mut py := vy
	for x <= t.xmax && y >= t.ymin {
		x += px
		y += py
		if px > 0 {
			px -= 1
		} else if px < 0 {
			px += 1
		}
		py -= 1
		if x >= t.xmin && x <= t.xmax && y >= t.ymin && y <= t.ymax {
			return true
		}
	}
	return false
}

pub fn velocity_count(path string) int {
	t := parse(path)
	mut count := 0
	for vx in 1 .. t.xmax + 1 {
		for vy in t.ymin .. -t.ymin + 1 {
			if hits(vx, vy, t) {
				count += 1
			}
		}
	}
	return count
}
