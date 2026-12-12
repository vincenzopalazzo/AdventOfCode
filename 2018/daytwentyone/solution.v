module daytwentyone

import strconv
import utils

fn atoi_or_die(s string) i64 {
	n := strconv.atoi64(s) or { exit(1) }
	return n
}

struct ChronalProg {
	ip_reg   int
	insts    [][]string
	eqrr_idx int
}

fn parse(path string) ChronalProg {
	mut lines := utils.get_input_from_file(path)
	mut ip_reg := 0
	mut insts := [][]string{}
	for line in lines {
		t := line.trim_space()
		if t == '' {
			continue
		}
		if t.starts_with('#ip') {
			ip_reg = int(atoi_or_die(t[4..].trim_space()))
			continue
		}
		insts << t.split(' ')
	}
	mut eqrr_idx := -1
	for i, ins in insts {
		if ins[0] == 'eqrr' && ins[1] == '5' && ins[3] == '1' {
			eqrr_idx = i
		}
	}
	return ChronalProg{ip_reg, insts, eqrr_idx}
}

fn apply(mut reg []i64, name string, a i64, b i64, c i64) {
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

// Walks the program and records register 5 every time the ipe halts-check
// (the eqrr instruction) is about to execute.
fn eqrr_sequence(prog ChronalProg, limit int) []i64 {
	mut reg := []i64{len: 6, init: 0}
	mut seq := []i64{}
	mut ip := int(0)
	for ip >= 0 && ip < prog.insts.len {
		if seq.len >= limit {
			return seq
		}
		reg[prog.ip_reg] = i64(ip)
		ins := prog.insts[ip]
		apply(mut reg, ins[0], atoi_or_die(ins[1]), atoi_or_die(ins[2]), atoi_or_die(ins[3]))
		if ip == prog.eqrr_idx {
			seq << reg[5]
		}
		ip = int(reg[prog.ip_reg]) + 1
	}
	return seq
}

pub fn part1(input_path string) i64 {
	prog := parse(input_path)
	seq := eqrr_sequence(prog, 1)
	if seq.len == 0 {
		return 0
	}
	return seq[0]
}

pub fn part2(input_path string) i64 {
	prog := parse(input_path)
	mut seen := map[i64]bool{}
	mut last := i64(0)
	mut ip := int(0)
	mut reg := []i64{len: 6, init: 0}
	for ip >= 0 && ip < prog.insts.len {
		reg[prog.ip_reg] = i64(ip)
		ins := prog.insts[ip]
		if ip == prog.eqrr_idx {
			v := reg[5]
			if v in seen {
				break
			}
			seen[v] = true
			last = v
		}
		apply(mut reg, ins[0], atoi_or_die(ins[1]), atoi_or_die(ins[2]), atoi_or_die(ins[3]))
		ip = int(reg[prog.ip_reg]) + 1
	}
	return last
}
