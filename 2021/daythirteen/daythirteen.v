module daythirteen

import utils

struct Parsed {
mut:
	dots  map[int]bool
	folds []string
}

fn parse_input(path string) Parsed {
	lines := utils.get_input_from_file(path)
	mut dots := map[int]bool{}
	mut folds := []string{}
	for line in lines {
		s := line.trim_space()
		if s.len == 0 {
			continue
		}
		if s.starts_with('fold along') {
			folds << s[11..]
			continue
		}
		parts := s.split(',')
		x := parts[0].int()
		y := parts[1].int()
		dots[y * 100000 + x] = true
	}
	return Parsed{dots, folds}
}

fn apply_fold(mut dots map[int]bool, fold string) {
	parts := fold.split('=')
	axis := parts[0]
	n := parts[1].int()
	mut next := map[int]bool{}
	for key, _ in dots {
		y := key / 100000
		x := key % 100000
		mut nx := x
		mut ny := y
		if axis == 'x' && x > n {
			nx = 2 * n - x
		}
		if axis == 'y' && y > n {
			ny = 2 * n - y
		}
		next[ny * 100000 + nx] = true
	}
	dots.clear()
	for key, _ in next {
		dots[key] = true
	}
}

pub fn count_after_first_fold(path string) int {
	parsed := parse_input(path)
	mut dots := parsed.dots.clone()
	apply_fold(mut dots, parsed.folds[0])
	return dots.len
}

pub fn folded_code(path string) string {
	parsed := parse_input(path)
	mut dots := parsed.dots.clone()
	for fold in parsed.folds {
		apply_fold(mut dots, fold)
	}
	mut max_x := 0
	mut max_y := 0
	for key, _ in dots {
		y := key / 100000
		x := key % 100000
		if x > max_x {
			max_x = x
		}
		if y > max_y {
			max_y = y
		}
	}
	mut rows := []string{}
	for y in 0 .. (max_y + 1) {
		mut row := ''
		for x in 0 .. (max_x + 1) {
			row += if dots[y * 100000 + x] or { false } { '#' } else { '.' }
		}
		rows << row
	}
	return rows.join('\n')
}
