module daythree

import strconv
import utils

struct Claim {
	id     int
	left   int
	top    int
	width  int
	height int
}

fn parse_claim(line string) Claim {
	// #123 @ 3,2: 5x4
	s := line.replace('#', '').split(' @ ')
	id := strconv.atoi(s[0]) or {
		println('$line: bad id')
		exit(1)
	}
	placement := s[1].split(': ')
	coords := placement[0].split(',')
	size := placement[1].split('x')
	left := strconv.atoi(coords[0]) or { exit(1) }
	top := strconv.atoi(coords[1]) or { exit(1) }
	width := strconv.atoi(size[0]) or { exit(1) }
	height := strconv.atoi(size[1]) or { exit(1) }
	return Claim{
		id: id
		left: left
		top: top
		width: width
		height: height
	}
}

fn parse_claims(input_path string) []Claim {
	lines := utils.get_input_from_file(input_path)
	mut claims := []Claim{}
	for line in lines {
		if line.len > 0 {
			claims << parse_claim(line)
		}
	}
	return claims
}

fn cell_key(x int, y int) u64 {
	return u64(y) * u64(1 << 32) + u64(x)
}

/// Day 3 part 1: square inches claimed by at least two claims.
pub fn overlapping_inches(input_path string) int {
	claims := parse_claims(input_path)
	mut counts := map[u64]int{}
	for claim in claims {
		for y in claim.top .. claim.top + claim.height {
			for x in claim.left .. claim.left + claim.width {
				key := cell_key(x, y)
				counts[key] = counts[key] + 1
			}
		}
	}
	mut overlapping := 0
	for _, count in counts {
		if count >= 2 {
			overlapping++
		}
	}
	return overlapping
}

/// Day 3 part 2: ID of the only claim that overlaps no other claim.
pub fn intact_claim(input_path string) int {
	claims := parse_claims(input_path)
	mut counts := map[u64]int{}
	for claim in claims {
		for y in claim.top .. claim.top + claim.height {
			for x in claim.left .. claim.left + claim.width {
				key := cell_key(x, y)
				counts[key] = counts[key] + 1
			}
		}
	}
	for claim in claims {
		mut intact := true
		for y in claim.top .. claim.top + claim.height {
			for x in claim.left .. claim.left + claim.width {
				if counts[cell_key(x, y)] != 1 {
					intact = false
					break
				}
			}
			if !intact {
				break
			}
		}
		if intact {
			return claim.id
		}
	}
	return -1
}
