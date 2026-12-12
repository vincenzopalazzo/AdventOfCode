module daytwentyfive

import strconv
import utils

struct Point {
	x i64
	y i64
	z i64
	w i64
}

fn abs64(v i64) i64 {
	return if v < 0 { -v } else { v }
}

fn mdist(a Point, b Point) i64 {
	return abs64(a.x - b.x) + abs64(a.y - b.y) + abs64(a.z - b.z) + abs64(a.w - b.w)
}

fn parse_input(input_path string) []Point {
	mut points := []Point{}
	for line in utils.get_input_from_file(input_path) {
		trimmed := line.trim_space()
		if trimmed == '' {
			continue
		}
		parts := trimmed.split(',')
		x := strconv.atoi64(parts[0]) or { exit(1) }
		y := strconv.atoi64(parts[1]) or { exit(1) }
		z := strconv.atoi64(parts[2]) or { exit(1) }
		w := strconv.atoi64(parts[3]) or { exit(1) }
		points << Point{x, y, z, w}
	}
	return points
}

fn find(mut parent []int, i int) int {
	mut r := i
	for parent[r] != r {
		r = parent[r]
	}
	mut c := i
	for parent[c] != r {
		n := parent[c]
		parent[c] = r
		c = n
	}
	return r
}

/// Day 25 part 1: number of constellations.
pub fn constellation_count(input_path string) int {
	points := parse_input(input_path)
	mut parent := []int{len: points.len, init: 0}
	for i in 0 .. points.len {
		parent[i] = i
	}
	for i in 0 .. points.len {
		for j in (i + 1) .. points.len {
			if mdist(points[i], points[j]) <= 3 {
				ri := find(mut parent, i)
				rj := find(mut parent, j)
				if ri != rj {
					parent[ri] = rj
				}
			}
		}
	}
	mut roots := map[int]bool{}
	for i in 0 .. points.len {
		roots[find(mut parent, i)] = true
	}
	return roots.len
}
