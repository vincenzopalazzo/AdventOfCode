module dayeleven

import strconv
import utils

fn parse_serial(input_path string) int {
	lines := utils.get_input_from_file(input_path)
	for line in lines {
		if line.len == 0 {
			continue
		}
		return strconv.atoi(line.trim_space()) or { exit(1) }
	}
	exit(1)
}

fn hundreds_digit(n int) int {
	return (n / 100) % 10
}

fn cell_power(x int, y int, serial int) int {
	rack := x + 10
	mut power := rack * y + serial
	power *= rack
	return hundreds_digit(power) - 5
}

/// Build the 300x300 prefix-sum grid for the given serial number.
fn build_prefix(serial int) [][]int {
	mut prefix := [][]int{}
	for _ in 0 .. 301 {
		prefix << []int{len: 301}
	}
	for y in 1 .. 301 {
		mut row_sum := 0
		for x in 1 .. 301 {
			cell := cell_power(x, y, serial)
			row_sum += cell
			prefix[y][x] = prefix[y - 1][x] + row_sum
		}
	}
	return prefix
}

fn rect_sum(prefix [][]int, x int, y int, size int) int {
	x2 := x + size - 1
	y2 := y + size - 1
	return prefix[y2][x2] - prefix[y - 1][x2] - prefix[y2][x - 1] + prefix[y - 1][x - 1]
}

/// Day 11 part 1: top-left coordinates of the largest 3x3 square.
pub fn best_square(input_path string) string {
	serial := parse_serial(input_path)
	prefix := build_prefix(serial)
	mut best := -1000000
	mut best_x := 0
	mut best_y := 0
	for y in 1 .. 299 {
		for x in 1 .. 299 {
			s := rect_sum(prefix, x, y, 3)
			if s > best {
				best = s
				best_x = x
				best_y = y
			}
		}
	}
	return best_x.str() + ',' + best_y.str()
}

/// Day 11 part 2: top-left coordinates and size of the largest square of any size.
pub fn best_square_any_size(input_path string) string {
	serial := parse_serial(input_path)
	prefix := build_prefix(serial)
	mut best := -1000000
	mut best_x := 0
	mut best_y := 0
	mut best_size := 0
	for size in 1 .. 301 {
		for y in 1 .. 301 - size + 1 {
			for x in 1 .. 301 - size + 1 {
				s := rect_sum(prefix, x, y, size)
				if s > best {
					best = s
					best_x = x
					best_y = y
					best_size = size
				}
			}
		}
	}
	return best_x.str() + ',' + best_y.str() + ',' + best_size.str()
}
