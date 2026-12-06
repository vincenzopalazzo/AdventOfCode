module dayeleven

import utils

struct Grid {
mut:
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
		for i in 0 .. s.len {
			row << int(s[i]) - int(`0`)
		}
		vals << row
	}
	return Grid{
		vals: vals
		rows: vals.len
		cols: vals[0].len
	}
}

fn simulate_step(mut g Grid) int {
	mut flashed := map[int]bool{}
	for r in 0 .. g.rows {
		for c in 0 .. g.cols {
			g.vals[r][c]++
		}
	}
	for {
		mut changed := false
		for r in 0 .. g.rows {
			for c in 0 .. g.cols {
				key := r * g.cols + c
				if g.vals[r][c] > 9 && !flashed[key] {
					flashed[key] = true
					changed = true
					for dr in [-1, 0, 1] {
						for dc in [-1, 0, 1] {
							if dr == 0 && dc == 0 {
								continue
							}
							nr := r + dr
							nc := c + dc
							if nr >= 0 && nr < g.rows && nc >= 0 && nc < g.cols {
								g.vals[nr][nc]++
							}
						}
					}
				}
			}
		}
		if !changed {
			break
		}
	}
	for key, _ in flashed {
		r := key / g.cols
		c := key % g.cols
		g.vals[r][c] = 0
	}
	return flashed.len
}

pub fn flashes_after_100(path string) int {
	mut g := load_grid(path)
	mut total := 0
	for _ in 0 .. 100 {
		total += simulate_step(mut g)
	}
	return total
}

pub fn first_sync_step(path string) int {
	mut g := load_grid(path)
	for step in 1 .. 1000 {
		n := simulate_step(mut g)
		if n == g.rows * g.cols {
			return step
		}
	}
	return -1
}
