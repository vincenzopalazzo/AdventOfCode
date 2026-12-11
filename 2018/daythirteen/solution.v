module daythirteen

import utils

struct Cart {
mut:
	id    int
	x     int
	y     int
	dir   u8
	turn  int
}

fn char_at(grid []string, y int, x int) u8 {
	if y < 0 || y >= grid.len {
		return ` `
	}
	line := grid[y]
	if x < 0 || x >= line.len {
		return ` `
	}
	return line[x]
}

fn parse_tracks(input_path string) ([]string, []Cart) {
	lines := utils.get_input_from_file(input_path)
	// First pass: identify carts, mask them in the grid.
	mut grid := []string{}
	mut carts := []Cart{}
	for y, line in lines {
		mut row := []u8{}
		for x := 0; x < line.len; x++ {
			ch := line[x]
			match ch {
				`^`, `v`, `<`, `>` {
					mut dir := `E`
					match ch {
						`^` { dir = `N` }
						`v` { dir = `S` }
						`<` { dir = `W` }
						else {}
					}
					carts << Cart{
						id: carts.len
						x: x
						y: y
						dir: dir
					}
					// AoC rule: the track under each cart is a straight path
					// matching the direction the cart is facing.
					if dir == `N` || dir == `S` {
						row << `|`
					} else {
						row << `-`
					}
				}
				else {
					row << ch
				}
			}
		}
		grid << row.bytestr()
	}
	return grid, carts
}

fn step(dir u8) (int, int) {
	match dir {
		`N` { return 0, -1 }
		`S` { return 0, 1 }
		`W` { return -1, 0 }
		`E` { return 1, 0 }
		else { return 0, 0 }
	}
}

fn turn_left(dir u8) u8 {
	match dir {
		`N` { return `W` }
		`W` { return `S` }
		`S` { return `E` }
		`E` { return `N` }
		else { return dir }
	}
}

fn turn_right(dir u8) u8 {
	match dir {
		`N` { return `E` }
		`E` { return `S` }
		`S` { return `W` }
		`W` { return `N` }
		else { return dir }
	}
}

fn apply_corner(dir u8, corner u8) u8 {
	if corner == `/` {
		match dir {
			`N` { return `E` }
			`E` { return `N` }
			`S` { return `W` }
			`W` { return `S` }
			else { return dir }
			}
		}
		match dir {
			`N` { return `W` }
			`W` { return `N` }
			`S` { return `E` }
			`E` { return `S` }
			else { return dir }
		}
	}

fn sort_carts(mut carts []Cart) {
	for i in 0 .. carts.len {
		for j in i + 1 .. carts.len {
			a := carts[i]
			b := carts[j]
			if b.y < a.y || (b.y == a.y && b.x < a.x) {
				carts[i] = b
				carts[j] = a
			}
		}
	}
}

fn simulate(input_path string, stop_on_first_crash bool) string {
	grid, carts := parse_tracks(input_path)
	mut alive := []Cart{}
	for cart in carts {
		alive << cart
	}
	mut first_crash_pos := ''
	mut tick := 0
	for true {
		tick++
		if tick > 200000 {
			mut out := ''
			for c in alive {
				out += '(' + c.x.str() + ',' + c.y.str() + ',' + c.dir.ascii_str() + ',t' + c.turn.str() + ') '
			}
			eprintln('tick=' + tick.str() + ' alive=' + alive.len.str() + ' ' + out)
			break
		}
		sort_carts(mut alive)
		mut crashed := []bool{len: alive.len}
		mut crash_count := 0
		for i in 0 .. alive.len {
			if crashed[i] {
				continue
			}
			dx, dy := step(alive[i].dir)
			alive[i].x += dx
			alive[i].y += dy
			under := char_at(grid, alive[i].y, alive[i].x)
			match under {
				`+` {
					match alive[i].turn % 3 {
						0 { alive[i].dir = turn_left(alive[i].dir) }
						1 {}
						2 { alive[i].dir = turn_right(alive[i].dir) }
						else {}
					}
					alive[i].turn++
				}
				`/`, `\\` {
					alive[i].dir = apply_corner(alive[i].dir, under)
				}
				else {}
			}
			for j in 0 .. alive.len {
				if i == j || crashed[j] {
					continue
				}
				if alive[j].x == alive[i].x && alive[j].y == alive[i].y {
					crashed[i] = true
					crashed[j] = true
					crash_count++
					if first_crash_pos == '' {
						first_crash_pos = alive[i].x.str() + ',' + alive[i].y.str()
					}
				}
			}
		}
		if stop_on_first_crash && crash_count > 0 {
			return first_crash_pos
		}
		mut remaining := []Cart{}
		for i in 0 .. alive.len {
			if !crashed[i] {
				remaining << alive[i]
			}
		}
		alive = remaining.clone()
		if alive.len <= 1 {
			if alive.len == 1 {
				return alive[0].x.str() + ',' + alive[0].y.str()
			}
			return first_crash_pos
		}
	}
	return ''
}

/// Day 13 part 1: location of the first crash, formatted x,y.
pub fn first_crash(input_path string) string {
	return simulate(input_path, true)
}

/// Day 13 part 2: location of the last surviving cart, formatted x,y.
pub fn last_cart_standing(input_path string) string {
	return simulate(input_path, false)
}
