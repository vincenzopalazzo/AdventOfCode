module daytwenty

import utils

fn read3(g [][]u8, r int, c int, fill u8) int {
	mut idx := 0
	for dr in [-1, 0, 1] {
		for dc in [-1, 0, 1] {
			idx = idx * 2
			nr := r + dr
			nc := c + dc
			mut p := fill
			if nr >= 0 && nr < g.len && nc >= 0 && nc < g[nr].len {
				p = g[nr][nc]
			}
			if p == `#` {
				idx += 1
			}
		}
	}
	return idx
}

fn enhance(g [][]u8, alg string, fill u8) ([][]u8, u8) {
	h := g.len
	w := g[0].len
	mut out := [][]u8{len: h + 2}
	for r in 0 .. h + 2 {
		mut row := []u8{}
		for c in 0 .. w + 2 {
			idx := read3(g, r - 1, c - 1, fill)
			row << alg[idx]
		}
		out[r] = row
	}
	mut fidx := 0
	if fill == `#` {
		fidx = 511
	}
	return out, alg[fidx]
}

fn parse(path string) (string, [][]u8) {
	lines := utils.get_input_from_file(path)
	mut alg := ''
	mut i := 0
	for i < lines.len {
		s := lines[i].trim_space()
		if s.len == 0 {
			i += 1
			break
		}
		alg += s
		i += 1
	}
	mut grid := [][]u8{}
	for i < lines.len {
		s := lines[i].trim_space()
		if s.len > 0 {
			grid << s.bytes()
		}
		i += 1
	}
	return alg, grid
}

fn lit_after(path string, steps int) int {
	alg, mut grid := parse(path)
	mut fill := u8(`.`)
	for _ in 0 .. steps {
		g, f := enhance(grid, alg, fill)
		grid = g.clone()
		fill = f
	}
	mut n := 0
	for row in grid {
		for p in row {
			if p == `#` {
				n += 1
			}
		}
	}
	return n
}

pub fn lit_twice(path string) int {
	return lit_after(path, 2)
}

pub fn lit_fifty(path string) int {
	return lit_after(path, 50)
}
