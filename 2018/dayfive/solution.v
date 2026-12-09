module dayfive

import utils

// Same letter, opposite polarity (case).
fn reacts(a u8, b u8) bool {
	return (a | 32) == (b | 32) && (a & 32) != (b & 32)
}

fn react_bytes(input []u8) []u8 {
	mut stack := []u8{cap: input.len}
	for c in input {
		if stack.len > 0 && reacts(stack[stack.len - 1], c) {
			stack.delete_last()
			continue
		}
		stack << c
	}
	return stack
}

fn load_polymer(input_path string) string {
	raw := utils.get_input_from_file_raw(input_path)
	return raw.trim_right('\n')
}

/// Day 5 part 1: number of units after all reactions.
pub fn reacted_length(input_path string) int {
	polymer := load_polymer(input_path)
	return react_bytes(polymer.bytes()).len
}

/// Day 5 part 2: remove one unit type entirely (both polarities), react,
/// return the length of the shortest result.
pub fn shortest_removal(input_path string) int {
	polymer := load_polymer(input_path).bytes()
	mut best := polymer.len
	for letter in 'abcdefghijklmnopqrstuvwxyz'.bytes() {
		upper := letter - 32
		mut filtered := []u8{cap: polymer.len}
		for c in polymer {
			if c != letter && c != upper {
				filtered << c
			}
		}
		size := react_bytes(filtered).len
		if size < best {
			best = size
		}
	}
	return best
}
