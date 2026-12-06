module dayfive

import utils
import strconv

const grid_size = 1024

struct Segment {
	x1 int
	y1 int
	x2 int
	y2 int
}

fn absv(v int) int {
	if v < 0 {
		return -v
	}
	return v
}

fn imax(a int, b int) int {
	if a > b {
		return a
	}
	return b
}

fn sgn(v int) int {
	if v > 0 {
		return 1
	}
	if v < 0 {
		return -1
	}
	return 0
}

fn parse_segments(lines []string) []Segment {
	mut segs := []Segment{}
	for line in lines {
		trimmed := line.trim_space()
		if trimmed.len == 0 {
			continue
		}
		parts := trimmed.split(' -> ')
		if parts.len != 2 {
			println('bad segment line: $trimmed')
			exit(1)
		}
		a := parts[0].split(',')
		b := parts[1].split(',')
		if a.len != 2 || b.len != 2 {
			println('bad segment endpoints: $trimmed')
			exit(1)
		}
		segs << Segment{
			x1: strconv.atoi(a[0]) or {
				println('bad x1 in $trimmed')
				exit(1)
			}
			y1: strconv.atoi(a[1]) or {
				println('bad y1 in $trimmed')
				exit(1)
			}
			x2: strconv.atoi(b[0]) or {
				println('bad x2 in $trimmed')
				exit(1)
			}
			y2: strconv.atoi(b[1]) or {
				println('bad y2 in $trimmed')
				exit(1)
			}
		}
	}
	return segs
}

fn count_overlap(path string, include_diagonals bool) int {
	lines := utils.get_input_from_file(path)
	segs := parse_segments(lines)
	mut grid := []int{len: grid_size * grid_size, init: 0}
	for seg in segs {
		straight := seg.x1 == seg.x2 || seg.y1 == seg.y2
		if !straight && !include_diagonals {
			continue
		}
		dx := sgn(seg.x2 - seg.x1)
		dy := sgn(seg.y2 - seg.y1)
		steps := imax(absv(seg.x2 - seg.x1), absv(seg.y2 - seg.y1)) + 1
		mut x := seg.x1
		mut y := seg.y1
		for _ in 0 .. steps {
			grid[y * grid_size + x] += 1
			x += dx
			y += dy
		}
	}
	mut count := 0
	for cell in grid {
		if cell >= 2 {
			count++
		}
	}
	return count
}

/// Part 1: overlap count considering only horizontal and vertical lines.
pub fn hydrothermal_overlap_straight(path string) int {
	return count_overlap(path, false)
}

/// Part 2: overlap count considering all lines, including diagonals.
pub fn hydrothermal_overlap_all(path string) int {
	return count_overlap(path, true)
}
