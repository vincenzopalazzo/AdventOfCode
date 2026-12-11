module daysixteen

import strconv
import utils

struct Sample {
	before []int
	instr  []int
	after  []int
}

const opcode_names = ['addr', 'addi', 'mulr', 'muli', 'banr', 'bani', 'borr', 'bori', 'setr', 'seti',
	'gtir', 'gtri', 'gtrr', 'eqir', 'eqri', 'eqrr']

fn atoi_or_die(s string) int {
	n := strconv.atoi(s) or { exit(1) }
	return n
}

fn parse_bracket_list(line string) []int {
	i := line.index('[') or { exit(1) }
	j := line.index(']') or { exit(1) }
	inner := line[i + 1..j].trim_space()
	if inner == '' {
		return []
	}
	mut out := []int{}
	for tok in inner.split(',') {
		out << atoi_or_die(tok.trim_space())
	}
	return out
}

fn parse_int_list(line string) []int {
	mut out := []int{}
	for tok in line.split(' ') {
		t := tok.trim_space()
		if t != '' {
			out << atoi_or_die(t)
		}
	}
	return out
}

fn parse(path string) ([]Sample, [][]int) {
	lines := utils.get_input_from_file(path)
	mut samples := []Sample{}
	mut program := [][]int{}
	mut i := 0
	for i < lines.len {
		line := lines[i].trim_space()
		if line == '' {
			i++
			continue
		}
		if line.starts_with('Before:') {
			before := parse_bracket_list(line)
			instr := parse_int_list(lines[i + 1].trim_space())
			after := parse_bracket_list(lines[i + 2].trim_space())
			samples << Sample{before, instr, after}
			i += 3
		} else {
			program << parse_int_list(line)
			i++
		}
	}
	return samples, program
}

fn apply_opcode(mut reg []int, name string, a int, b int, c int) {
	match name {
		'addr' { reg[c] = reg[a] + reg[b] }
		'addi' { reg[c] = reg[a] + b }
		'mulr' { reg[c] = reg[a] * reg[b] }
		'muli' { reg[c] = reg[a] * b }
		'banr' { reg[c] = reg[a] & reg[b] }
		'bani' { reg[c] = reg[a] & b }
		'borr' { reg[c] = reg[a] | reg[b] }
		'bori' { reg[c] = reg[a] | b }
		'setr' { reg[c] = reg[a] }
		'seti' { reg[c] = a }
		'gtir' { reg[c] = if a > reg[b] { 1 } else { 0 } }
		'gtri' { reg[c] = if reg[a] > b { 1 } else { 0 } }
		'gtrr' { reg[c] = if reg[a] > reg[b] { 1 } else { 0 } }
		'eqir' { reg[c] = if a == reg[b] { 1 } else { 0 } }
		'eqri' { reg[c] = if reg[a] == b { 1 } else { 0 } }
		'eqrr' { reg[c] = if reg[a] == reg[b] { 1 } else { 0 } }
		else { exit(1) }
	}
}

fn ints_equal(a []int, b []int) bool {
	if a.len != b.len {
		return false
	}
	for i := 0; i < a.len; i++ {
		if a[i] != b[i] {
			return false
		}
	}
	return true
}

fn behaving_opcodes(s Sample) []string {
	mut out := []string{}
	a := s.instr[1]
	b := s.instr[2]
	c := s.instr[3]
	for name in opcode_names {
		mut reg := s.before.clone()
		apply_opcode(mut reg, name, a, b, c)
		if ints_equal(reg, s.after) {
			out << name
		}
	}
	return out
}

/// Day 16 part 1: how many samples behave like three or more opcodes.
pub fn three_plus_opcode_samples(input_path string) int {
	samples, _ := parse(input_path)
	mut count := 0
	for s in samples {
		if behaving_opcodes(s).len >= 3 {
			count++
		}
	}
	return count
}

/// Day 16 part 2: run the test program with the inferred opcode numbers.
pub fn test_program_register_zero(input_path string) int {
	samples, program := parse(input_path)

	mut candidates := map[int]string{}
	for num := 0; num < 16; num++ {
		candidates[num] = opcode_names.join(',')
	}
	// narrow down candidates with each sample
	for s in samples {
		matches := behaving_opcodes(s)
		num := s.instr[0]
		current := candidates[num]
		mut kept := []string{}
		for name in current.split(',') {
			found := matches.contains(name)
			if found {
				kept << name
			}
		}
		candidates[num] = kept.join(',')
	}
	// assign by iterative elimination
	mut assigned := map[int]string{}
	for assigned.len < 16 {
		mut changed := false
		for num := 0; num < 16; num++ {
			if assigned[num] != '' {
				continue
			}
			mut parts := []string{}
			for name in candidates[num].split(',') {
				if name != '' {
					parts << name
				}
			}
			if parts.len == 1 {
				assigned[num] = parts[0]
				changed = true
			}
		}
		// strip already-assigned names from every remaining candidate
		for num := 0; num < 16; num++ {
			if assigned[num] != '' {
				continue
			}
			mut kept := []string{}
			for name in candidates[num].split(',') {
				if name == '' {
					continue
				}
				mut used := false
				for k in 0 .. 16 {
					if assigned[k] == name {
						used = true
						break
					}
				}
				if !used {
					kept << name
				}
			}
			candidates[num] = kept.join(',')
		}
		if !changed {
			break
		}
	}
	if assigned.len != 16 {
		exit(1)
	}

	mut reg := [0, 0, 0, 0]
	for instr in program {
		num := instr[0]
		name := assigned[num]
		apply_opcode(mut reg, name, instr[1], instr[2], instr[3])
	}
	return reg[0]
}
