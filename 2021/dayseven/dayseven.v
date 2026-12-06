module dayseven

import utils
import strconv

fn read_positions(path string) []int {
	lines := utils.get_input_from_file(path)
	if lines.len == 0 {
		return []int{}
	}
	mut pos := []int{}
	for token in lines.join('').split(',') {
		if token.trim_space().len == 0 {
			continue
		}
		n := strconv.atoi(token.trim_space()) or {
			println('bad position $token')
			exit(1)
		}
		pos << n
	}
	return pos
}

fn absint(v int) int {
	if v < 0 {
		return -v
	}
	return v
}

fn min_fuel(path string, triangular bool) i64 {
	pos := read_positions(path)
	mut max_p := 0
	for n in pos {
		if n > max_p {
			max_p = n
		}
	}
	mut best := i64(-1)
	for p in 0 .. max_p + 1 {
		mut total := i64(0)
		for n in pos {
			d := absint(p - n)
			if triangular {
				total += i64(d) * i64(d + 1) / 2
			} else {
				total += i64(d)
			}
		}
		if best == i64(-1) || total < best {
			best = total
		}
	}
	return best
}

/// Part 1: cheapest alignment fuel (1 fuel per step).
pub fn align_cheapest(path string) i64 {
	return min_fuel(path, false)
}

/// Part 2: cheapest alignment fuel (n(n+1)/2 fuel for n steps).
pub fn align_cheapest_crab(path string) i64 {
	return min_fuel(path, true)
}
