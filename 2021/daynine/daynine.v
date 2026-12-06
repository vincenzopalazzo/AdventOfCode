module daynine

import utils

struct Grid {
	vals [][]int
	rows int
	cols int
}

fn load_grid(path string) Grid {
	lines := utils.get_input_from_file(path)
	mut vals := [][]int{}
	for line in lines {
		s := line.trim_space()
		if s.len == 0 {
			continue
		}
		mut row := []int{}
		for ch in s {
			// each char is a digit
			d := int(ch) - int(`0`)
			row << d
		}
		vals << row
	}
	cols := if vals.len > 0 { vals[0].len } else { 0 }
	return Grid{
		vals: vals
		rows: vals.len
		cols: cols
	}
}

fn low_points(g Grid) [][]int {
	mut lows := [][]int{}
	for r in 0 .. g.rows {
		for c in 0 .. g.cols {
			v := g.vals[r][c]
			adj := [[r - 1, c], [r + 1, c], [r, c - 1], [r, c + 1]]
			mut low := true
			for a in adj {
				rr := a[0]
				cc := a[1]
				if rr >= 0 && rr < g.rows && cc >= 0 && cc < g.cols {
					if g.vals[rr][cc] <= v {
						low = false
						break
					}
				}
			}
			if low {
				lows << [r, c]
			}
		}
	}
	return lows
}

pub fn risk_level_sum(path string) int {
	g := load_grid(path)
	mut sum := 0
	for p in low_points(g) {
		sum += g.vals[p[0]][p[1]] + 1
	}
	return sum
}

pub fn largest_basins_product(path string) i64 {
	g := load_grid(path)
	mut seen := [][]bool{len: g.rows, init: []bool{len: g.cols}}
	mut sizes := []int{}
	for r in 0 .. g.rows {
		for c in 0 .. g.cols {
			if g.vals[r][c] == 9 || seen[r][c] {
				continue
			}
			mut stack := [[r, c]]
			seen[r][c] = true
			mut size := 0
			for stack.len > 0 {
				cur := stack.pop()
				size += 1
				for d in [[-1, 0], [1, 0], [0, -1], [0, 1]] {
					nr := cur[0] + d[0]
					nc := cur[1] + d[1]
					if nr >= 0 && nr < g.rows && nc >= 0 && nc < g.cols {
						if !seen[nr][nc] && g.vals[nr][nc] != 9 {
							seen[nr][nc] = true
							stack << [nr, nc]
						}
					}
				}
			}
			sizes << size
		}
	}
	sizes.sort()
	n := sizes.len
	return i64(sizes[n - 1]) * i64(sizes[n - 2]) * i64(sizes[n - 3])
}
