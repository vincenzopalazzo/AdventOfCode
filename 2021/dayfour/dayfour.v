module dayfour

import utils
import strconv

struct Board {
mut:
	cells  []int
	marked []bool
}

fn parse_draws(line string) []int {
	mut draws := []int{}
	for token in line.split(',') {
		draws << strconv.atoi(token) or {
			println('cannot parse draw $token')
			exit(1)
		}
	}
	return draws
}

fn parse_boards(lines []string) []Board {
	mut boards := []Board{}
	mut cells := []int{}
	for line in lines {
		trimmed := line.trim_space()
		if trimmed.len == 0 {
			cells = []int{}
			continue
		}
		if cells.len == 0 {
			// skip the draws line (starts with digit, no spaces) is not possible because boards start with a space
			if !trimmed.starts_with(' ') && trimmed.split(' ').len == 1 {
				continue
			}
		}
		for token in trimmed.split(' ') {
			if token.len == 0 {
				continue
			}
			cells << strconv.atoi(token) or {
				println('cannot parse cell $token')
				exit(1)
			}
		}
		if cells.len == 25 {
			boards << Board{
				cells:  cells.clone()
				marked: []bool{len: 25, init: false}
			}
			cells = []int{}
		}
	}
	return boards
}

fn board_wins(marked []bool) bool {
	for r in 0 .. 5 {
		mut all_marked := true
		for c in 0 .. 5 {
			if !marked[r * 5 + c] {
				all_marked = false
			}
		}
		if all_marked {
			return true
		}
	}
	for c in 0 .. 5 {
		mut all_marked := true
		for r in 0 .. 5 {
			if !marked[r * 5 + c] {
				all_marked = false
			}
		}
		if all_marked {
			return true
		}
	}
	return false
}

fn play_boards(path string) (int, int) {
	lines := utils.get_input_from_file(path)
	if lines.len == 0 {
		return 0, 0
	}
	draws := parse_draws(lines[0])
	mut boards := parse_boards(lines)
	mut won := []bool{len: boards.len, init: false}
	mut remaining_wins := boards.len
	mut first_score := 0
	mut last_score := 0
	for draw in draws {
		for bi in 0 .. boards.len {
			if won[bi] {
				continue
			}
			for i in 0 .. 25 {
				if !boards[bi].marked[i] && boards[bi].cells[i] == draw {
					boards[bi].marked[i] = true
				}
			}
			if board_wins(boards[bi].marked) {
				won[bi] = true
				mut remaining := 0
				for i in 0 .. 25 {
					if !boards[bi].marked[i] {
						remaining += boards[bi].cells[i]
					}
				}
				score := remaining * draw
				if remaining_wins == boards.len {
					first_score = score
				}
				last_score = score
				remaining_wins--
				_ = remaining_wins
			}
		}
	}
	return first_score, last_score
}

/// Part 1: the score of the first board to win.
pub fn bingo_first_score(path string) int {
	first, _ := play_boards(path)
	return first
}

/// Part 2: the score of the last board to win.
pub fn bingo_last_score(path string) int {
	_, last := play_boards(path)
	return last
}
