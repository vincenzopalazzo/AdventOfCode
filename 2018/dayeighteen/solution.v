module dayeighteen

import utils

struct Forest {
mut:
	grid [][]u8 // '.' open, '|' trees, '#' lumberyard
}

fn parse(path string) Forest {
	lines := utils.get_input_from_file(path)
	mut grid := [][]u8{}
	for line in lines {
		t := line.trim_space()
		if t == '' {
			continue
		}
		mut row := []u8{}
		for ch in t.bytes() {
			row << ch
		}
		grid << row
	}
	return Forest{grid}
}

fn count_neighbors(grid [][]u8, r int, c int, target u8) int {
	h := grid.len
	w := grid[0].len
	mut n := 0
	for dr in [-1, 0, 1] {
		for dc in [-1, 0, 1] {
			if dr == 0 && dc == 0 {
				continue
			}
			nr := r + dr
			nc := c + dc
			if nr < 0 || nc < 0 || nr >= h || nc >= w {
				continue
			}
			if grid[nr][nc] == target {
				n++
			}
		}
	}
	return n
}

fn step(grid [][]u8) [][]u8 {
	h := grid.len
	w := grid[0].len
	mut next := [][]u8{}
	for r in 0 .. h {
		mut row := []u8{}
		for c in 0 .. w {
			mut ch := grid[r][c]
			match ch {
				`.` {
					if count_neighbors(grid, r, c, `|`) >= 3 {
						ch = `|`
					}
				}
				`|` {
					if count_neighbors(grid, r, c, `#`) >= 3 {
						ch = `#`
					}
				}
				`#` {
					if count_neighbors(grid, r, c, `#`) == 0 || count_neighbors(grid, r, c, `|`) == 0 {
						ch = `.`
					}
				}
				else {}
			}
			row << ch
		}
		next << row
	}
	return next
}

fn resource_value(grid [][]u8) int {
	mut trees := 0
	mut yards := 0
	for row in grid {
		for ch in row {
			match ch {
				`|` { trees++ }
				`#` { yards++ }
				else {}
			}
		}
	}
	return trees * yards
}

pub fn after_minutes(path string, minutes int) int {
	forest := parse(path)
	mut grid := forest.grid.clone()
	for i in 0 .. minutes {
		_ = i
		grid = step(grid)
	}
	return resource_value(grid)
}

fn grid_key(grid [][]u8) string {
	mut sb := []u8{}
	for row in grid {
		for ch in row {
			sb << ch
		}
		sb << `\n`
	}
	return sb.bytestr()
}

pub fn after_minutes_cycle(path string, limit int) int {
	forest := parse(path)
	mut grid := forest.grid.clone()
	mut seen := map[string]int{}
	mut minute := 0
	for minute < limit {
		k := grid_key(grid)
		if p := seen[k] {
			cycle := minute - p
			remain := (limit - p) % cycle
			for i in 0 .. remain {
				_ = i
				grid = step(grid)
			}
			break
		}
		seen[k] = minute
		grid = step(grid)
		minute++
	}
	return resource_value(grid)
}

pub fn after_ten_minutes(path string) int {
	return after_minutes(path, 10)
}

pub fn after_billion_minutes(path string) int {
	return after_minutes_cycle(path, 1000000000)
}
