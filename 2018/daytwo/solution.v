module daytwo

import utils

/// Day 2 part 1: count IDs with a letter appearing exactly twice, and IDs
/// with a letter appearing exactly three times; multiply the counts.
pub fn checksum(input_path string) int {
	ids := utils.get_input_from_file(input_path)
	mut twos := 0
	mut threes := 0
	for id in ids {
		if id.len == 0 {
			continue
		}
		mut counts := map[rune]int{}
		for ch in id {
			counts[ch]++
		}
		mut has_two := false
		mut has_three := false
		for _, count in counts {
			if count == 2 {
				has_two = true
			}
			if count == 3 {
				has_three = true
			}
		}
		if has_two {
			twos++
		}
		if has_three {
			threes++
		}
	}
	return twos * threes
}

/// Day 2 part 2: the two box IDs that differ by exactly one character share
/// these letters.
pub fn common_letters(input_path string) string {
	ids := utils.get_input_from_file(input_path)
	mut clean := []string{}
	for id in ids {
		if id.len > 0 {
			clean << id
		}
	}
	for i in 0 .. clean.len {
		for j in i + 1 .. clean.len {
			a := clean[i]
			b := clean[j]
			if a.len != b.len {
				continue
			}
			mut diff := -1
			for k in 0 .. a.len {
				if a[k] != b[k] {
					if diff >= 0 {
						diff = -2
						break
					}
					diff = k
				}
			}
			if diff >= 0 {
				return a[..diff] + a[diff + 1..]
			}
		}
	}
	return ''
}
