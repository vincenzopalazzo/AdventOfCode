module dayten

import strconv
import utils

struct Star {
	x  int
	y  int
	vx int
	vy int
}

fn parse_stars(input_path string) []Star {
	lines := utils.get_input_from_file(input_path)
	mut stars := []Star{}
	for line in lines {
		if line.len == 0 {
			continue
		}
		mut cleaned := line.replace('=', ' ').replace('<', ' ').replace('>', ' ').replace(',', ' ')
		mut tokens := []string{}
		for token in cleaned.split(' ') {
			if token.len > 0 {
				tokens << token
			}
		}
		if tokens.len != 6 {
			continue
		}
		stars << Star{
			x: strconv.atoi(tokens[1]) or { exit(1) }
			y: strconv.atoi(tokens[2]) or { exit(1) }
			vx: strconv.atoi(tokens[4]) or { exit(1) }
			vy: strconv.atoi(tokens[5]) or { exit(1) }
		}
	}
	return stars
}

fn height_at(stars []Star, t int) int {
	mut min_y := stars[0].y + stars[0].vy * t
	mut max_y := stars[0].y + stars[0].vy * t
	for s in stars {
		y := s.y + s.vy * t
		if y < min_y {
			min_y = y
		}
		if y > max_y {
			max_y = y
		}
	}
	return max_y - min_y
}

fn best_time(stars []Star) int {
	mut best_t := 0
	mut best_h := height_at(stars, 0)
	for t in 1 .. 100000 {
		h := height_at(stars, t)
		if h < best_h {
			best_h = h
			best_t = t
		} else {
			break
		}
	}
	return best_t
}

/// Day 10 part 1: the message the stars spell at the moment they align.
pub fn message(input_path string) string {
	stars := parse_stars(input_path)
	t := best_time(stars)
	mut min_x := stars[0].x + stars[0].vx * t
	mut max_x := stars[0].x + stars[0].vx * t
	mut min_y := stars[0].y + stars[0].vy * t
	mut max_y := stars[0].y + stars[0].vy * t
	for s in stars {
		x := s.x + s.vx * t
		y := s.y + s.vy * t
		if x < min_x {
			min_x = x
		}
		if x > max_x {
			max_x = x
		}
		if y < min_y {
			min_y = y
		}
		if y > max_y {
			max_y = y
		}
	}
	mut occupied := map[string]bool{}
	for s in stars {
		key := (s.x + s.vx * t).str() + ',' + (s.y + s.vy * t).str()
		occupied[key] = true
	}
	mut grid := []string{}
	for y in min_y .. max_y + 1 {
		mut row := ''
		for x in min_x .. max_x + 1 {
			if occupied[x.str() + ',' + y.str()] {
				row += '#'
			} else {
				row += '.'
			}
		}
		grid << row
	}
	// Segment the grid into letters (columns that are all '.', split by them)
	// and match each letter against the known glyphs.
	n := grid[0].len
	mut is_sep := []bool{len: n, init: true}
	for row in grid {
		for i := 0; i < row.len; i++ {
			if row[i] != `.` {
				is_sep[i] = false
			}
		}
	}
	mut word := ''
	mut col := 0
	for col < n {
		if is_sep[col] {
			col++
			continue
		}
		mut end := col
		for end < n && !is_sep[end] {
			end++
		}
		mut glyph := ''
		for row in grid {
			glyph += row[col..end] + '\n'
		}
		word += decode_glyph(glyph.trim('\n'))
		col = end
	}
	return word
}

// The font the puzzle uses for the message; matched exactly.
fn decode_glyph(glyph string) string {
	match glyph {
		'######\n#.....\n#.....\n#.....\n#####.\n#.....\n#.....\n#.....\n#.....\n######' {
			return 'E'
		}
		'#....#\n#....#\n#....#\n#....#\n######\n#....#\n#....#\n#....#\n#....#\n#....#' {
			return 'H'
		}
		'#...#\n#...#\n#...#\n#####\n#...#\n#...#\n#...#\n#...#' {
			return 'H'
		}
		'..##..\n.#..#.\n#....#\n#....#\n#....#\n######\n#....#\n#....#\n#....#\n#....#' {
			return 'A'
		}
		'######\n.....#\n.....#\n....#.\n...#..\n..#...\n.#....\n#.....\n#.....\n######' {
			return 'Z'
		}
		'#####.\n#....#\n#....#\n#....#\n#####.\n#.....\n#.....\n#.....\n#.....\n#.....' {
			return 'P'
		}
		'###\n.#.\n.#.\n.#.\n.#.\n.#.\n.#.\n###' {
			return 'I'
		}
		else {
			eprintln('unknown glyph:\n' + glyph)
			exit(1)
		}
	}
}

/// Day 10 part 2: how many seconds it takes for the message to appear.
pub fn seconds_to_message(input_path string) int {
	stars := parse_stars(input_path)
	return best_time(stars)
}
