module daytwentyfive

import utils

fn move_herd(mut grid [][]u8, dir u8) int {
	// dir: '>' moves east (right), 'v' moves south (down)
	rows := grid.len
	cols := grid[0].len
	mut moves := []int{}
	for r in 0 .. rows {
		for c in 0 .. cols {
			if grid[r][c] != dir {
				continue
			}
			nr := if dir == '>'[0] { r } else { (r + 1) % rows }
			nc := if dir == '>'[0] { (c + 1) % cols } else { c }
			if grid[nr][nc] == '.'[0] {
				moves << r * cols + c
			}
		}
	}
	for m in moves {
		r := m / cols
		c := m % cols
		nr := if dir == '>'[0] { r } else { (r + 1) % rows }
		nc := if dir == '>'[0] { (c + 1) % cols } else { c }
		grid[nr][nc] = dir
		grid[r][c] = '.'[0]
	}
	return moves.len
}

pub fn stop_step(path string) int {
	lines := utils.get_input_from_file(path)
	mut rows := [][]u8{}
	cols := lines[0].len
	for line in lines {
		if line.len == 0 {
			continue
		}
		mut row := []u8{}
		for i in 0 .. cols {
			row << line[i]
		}
		rows << row
	}
	mut grid := rows.clone()
	mut step := 0
	for {
		east := move_herd(mut grid, '>'[0])
		south := move_herd(mut grid, 'v'[0])
		step += 1
		if east == 0 && south == 0 {
			return step
		}
	}
	return step
}
