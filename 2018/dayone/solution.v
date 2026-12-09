module dayone

import strconv
import utils

/// Day 1 part 1: sum all the frequency changes.
pub fn frequency_sum(input_path string) int {
	lines := utils.get_input_from_file(input_path)
	mut sum := 0
	for line in lines {
		sum += strconv.atoi(line) or {
			println('$line is not a int value')
			exit(1)
		}
	}
	return sum
}

/// Day 1 part 2: first frequency reached twice while looping the sequence.
pub fn first_duplicate_frequency(input_path string) int {
	lines := utils.get_input_from_file(input_path)
	mut changes := []int{}
	for line in lines {
		changes << strconv.atoi(line) or {
			println('$line is not a int value')
			exit(1)
		}
	}
	mut seen := map[int]bool{}
	mut freq := 0
	seen[0] = true
	for {
		for change in changes {
			freq += change
			if freq in seen {
				return freq
			}
			seen[freq] = true
		}
	}
	return 0
}
