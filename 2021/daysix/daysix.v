module daysix

import utils
import strconv

fn lanternfish_after(path string, days int) i64 {
	lines := utils.get_input_from_file(path)
	if lines.len == 0 {
		return 0
	}
	mut counts := []i64{len: 9, init: 0}
	for token in lines[0].trim_space().split(',') {
		if token.len == 0 {
			continue
		}
		age := strconv.atoi(token) or {
			println('bad fish age $token')
			exit(1)
		}
		counts[age] += 1
	}
	for _ in 0 .. days {
		new := counts[0]
		for i in 0 .. 8 {
			counts[i] = counts[i + 1]
		}
		counts[6] += new
		counts[8] = new
	}
	mut total := i64(0)
	for c in counts {
		total += c
	}
	return total
}

/// Part 1: total lanternfish after 80 days.
pub fn lanternfish_80(path string) i64 {
	return lanternfish_after(path, 80)
}

/// Part 2: total lanternfish after 256 days.
pub fn lanternfish_256(path string) i64 {
	return lanternfish_after(path, 256)
}
