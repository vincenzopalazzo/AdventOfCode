module dayseventeen

import strconv
import utils

struct Grid {
mut:
	tile map[int]u8 // key: y*100000 + x, ' ' sand, '#' clay, '|' flowing, '~' settled
	x0   int
	x1   int
	y1   int
}

fn key(y int, x int) int {
	return y * 1000000 + x
}

fn atoi_or_die(s string) int {
	n := strconv.atoi(s) or { exit(1) }
	return n
}

const ch_sand = u8(46)   // '.'
const ch_clay = u8(35)   // '#'
const ch_flow = u8(124)  // '|'
const ch_setl = u8(126)  // '~'

fn parse(path string) (map[int]bool, int, int, int, int) {
	lines := utils.get_input_from_file(path)
	mut clay := map[int]bool{}
	mut min_y := 1000000
	mut max_y := 0
	mut min_x := 1000000
	mut max_x := 0
	for line in lines {
		l := line.trim_space()
		if l == '' {
			continue
		}
		if l.starts_with('x=') {
			// x=495, y=2..7
			colon := l.index(',') or { exit(1) }
			x := atoi_or_die(l[2..colon].trim_space())
			ypart := l[colon + 1..].trim_space()
			yspec := ypart.split('=')[1].trim_space()
			range := yspec.split('..')
			if range.len == 1 {
				y := atoi_or_die(range[0])
				clay[key(y, x)] = true
				if y < min_y { min_y = y }
				if y > max_y { max_y = y }
			} else {
				y0 := atoi_or_die(range[0])
				y1 := atoi_or_die(range[1])
				for y := y0; y <= y1; y++ {
					clay[key(y, x)] = true
					if y < min_y { min_y = y }
					if y > max_y { max_y = y }
				}
			}
			if x < min_x { min_x = x }
			if x > max_x { max_x = x }
		} else if l.starts_with('y=') {
			colon := l.index(',') or { exit(1) }
			y := atoi_or_die(l[2..colon].trim_space())
			xpart := l[colon + 1..].trim_space()
			xspec := xpart.split('=')[1].trim_space()
			range := xspec.split('..')
			if range.len == 1 {
				x := atoi_or_die(range[0])
				clay[key(y, x)] = true
				if x < min_x { min_x = x }
				if x > max_x { max_x = x }
			} else {
				x0 := atoi_or_die(range[0])
				x1 := atoi_or_die(range[1])
				for x := x0; x <= x1; x++ {
					clay[key(y, x)] = true
					if x < min_x { min_x = x }
					if x > max_x { max_x = x }
				}
			}
			if y < min_y { min_y = y }
			if y > max_y { max_y = y }
		}
	}
	return clay, min_y, max_y, min_x, max_x
}

fn cell(grid Grid, y int, x int) u8 {
	k := key(y, x)
	if k in grid.tile {
		return grid.tile[k]
	}
	return ch_sand
}

fn is_clay(clay map[int]bool, y int, x int) bool {
	return key(y, x) in clay
}

fn below_blocked(grid Grid, clay map[int]bool, y int, x int) bool {
	if is_clay(clay, y + 1, x) {
		return true
	}
	return cell(grid, y + 1, x) == ch_setl
}

fn set_flow(mut grid Grid, y int, x int) bool {
	k := key(y, x)
	v := grid.tile[k] or { ch_sand }
	if v == ch_setl || v == ch_flow {
		return false
	}
	if is_clay(map[int]bool{}, y, x) {
		return false
	}
	grid.tile[k] = ch_flow
	return true
}

pub fn water_counts(input_path string) (int, int) {
	clay, min_y, max_y, min_x, max_x := parse(input_path)
	mut grid := Grid{
		tile: map[int]u8{}
		x0:   min_x
		x1:   max_x
		y1:   max_y
	}
	x_lo := min_x - 2
	x_hi := max_x + 2
	y_lo := -2
	y_hi := max_y + 2
	for iter := 0; iter < 10000; iter++ {
		mut changed := false
		// 1: pour from the spring down column x=500
		mut cy := 0
		for cy <= max_y + 2 {
			c := cell(grid, cy, 500)
			if c == ch_clay || c == ch_setl {
				break
			}
			if c != ch_flow {
				grid.tile[key(cy, 500)] = ch_flow
				changed = true
			}
			if below_blocked(grid, clay, cy, 500) {
				break
			}
			cy++
		}
		// 2: cascade — a flowing tile wets the tile below if it is not blocked
		for y := y_lo; y <= y_hi; y++ {
			for x := x_lo; x <= x_hi; x++ {
				if cell(grid, y, x) != ch_flow {
					continue
				}
				if !below_blocked(grid, clay, y, x) {
					if set_flow(mut grid, y + 1, x) {
						changed = true
					}
				}
			}
		}
		// 3: horizontal spread on blocked rows
		for y := y_lo; y <= y_hi; y++ {
			for x := x_lo; x <= x_hi; x++ {
				if cell(grid, y, x) != ch_flow {
					continue
				}
				if !below_blocked(grid, clay, y, x) {
					continue
				}
				// left
				mut lx := x
				for {
					t := lx - 1
					if is_clay(clay, y, t) {
						break
					}
					if cell(grid, y, t) == ch_setl {
						break
					}
					if !below_blocked(grid, clay, y, t) {
						if cell(grid, y, t) != ch_flow {
							grid.tile[key(y, t)] = ch_flow
							changed = true
						}
						break
					}
					if cell(grid, y, t) != ch_flow {
						grid.tile[key(y, t)] = ch_flow
						changed = true
					}
					lx = t
				}
				// right
				mut rx := x
				for {
					t := rx + 1
					if is_clay(clay, y, t) {
						break
					}
					if cell(grid, y, t) == ch_setl {
						break
					}
					if !below_blocked(grid, clay, y, t) {
						if cell(grid, y, t) != ch_flow {
							grid.tile[key(y, t)] = ch_flow
							changed = true
						}
						break
					}
					if cell(grid, y, t) != ch_flow {
						grid.tile[key(y, t)] = ch_flow
						changed = true
					}
					rx = t
				}
				// settle maximal run bounded by clay on both sides
				if is_clay(clay, y, lx - 1) && is_clay(clay, y, rx + 1) {
					for i := lx; i <= rx; i++ {
						if cell(grid, y, i) == ch_flow {
							grid.tile[key(y, i)] = ch_setl
							changed = true
						}
					}
				}
			}
		}
		if !changed {
			break
		}
	}
	// count within y range
	mut reached := 0
	mut settled := 0
	for k, v in grid.tile {
		yy := int(k / 1000000)
		if yy < min_y || yy > max_y {
			continue
		}
		if v == ch_flow || v == ch_setl {
			reached++
		}
		if v == ch_setl {
			settled++
		}
	}
	return reached, settled
}

pub fn tiles_reached(input_path string) int {
	reached, _ := water_counts(input_path)
	return reached
}

/// Day 17 part 2: how many tiles contain settled water (~).
pub fn settled_count(input_path string) int {
	_, settled := water_counts(input_path)
	return settled
}
