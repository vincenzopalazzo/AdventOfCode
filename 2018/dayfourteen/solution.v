module dayfourteen

import strconv
import utils

/// Build the scoreboard until at least `needed` recipes exist.
fn simulate(needed int) []int {
	mut scoreboard := [3, 7]
	mut elf1 := 0
	mut elf2 := 1
	for scoreboard.len < needed {
		a := scoreboard[elf1]
		b := scoreboard[elf2]
		s := a + b
		if s >= 10 {
			scoreboard << s / 10
		}
		scoreboard << s % 10
		elf1 = (elf1 + 1 + scoreboard[elf1]) % scoreboard.len
		elf2 = (elf2 + 1 + scoreboard[elf2]) % scoreboard.len
	}
	return scoreboard
}

/// Search the scoreboard stream for the digit sequence; returns the index where
/// it starts.
fn find_sequence(seq []int) int {
	mut scoreboard := [3, 7]
	mut elf1 := 0
	mut elf2 := 1
	nseq := seq.len
	for {
		a := scoreboard[elf1]
		b := scoreboard[elf2]
		s := a + b
		if s >= 10 {
			scoreboard << s / 10
			if scoreboard.len >= nseq && tail_matches(scoreboard, scoreboard.len - nseq, seq) {
				return scoreboard.len - nseq
			}
		}
		scoreboard << s % 10
		if scoreboard.len >= nseq && tail_matches(scoreboard, scoreboard.len - nseq, seq) {
			return scoreboard.len - nseq
		}
		elf1 = (elf1 + 1 + scoreboard[elf1]) % scoreboard.len
		elf2 = (elf2 + 1 + scoreboard[elf2]) % scoreboard.len
	}
	return 0
}

fn tail_matches(scoreboard []int, start int, seq []int) bool {
	for i := 0; i < seq.len; i++ {
		if scoreboard[start + i] != seq[i] {
			return false
		}
	}
	return true
}

/// Day 14 part 1: the ten recipe scores immediately after the input number of recipes.
pub fn ten_scores(input_path string) string {
	lines := utils.get_input_from_file_raw(input_path)
	n := strconv.atoi(lines.trim_space()) or { exit(1) }
	scoreboard := simulate(n + 10)
	mut out := ''
	for i in n .. n + 10 {
		out += scoreboard[i].str()
	}
	return out
}

/// Day 14 part 2: how many recipes appear before the input's digit string does.
pub fn recipes_before(input_path string) int {
	lines := utils.get_input_from_file_raw(input_path)
	raw := lines.trim_space()
	mut seq := []int{}
	for b in raw.bytes() {
		seq << int(b - 48)
	}
	return find_sequence(seq)
}
