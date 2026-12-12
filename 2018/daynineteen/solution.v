module daynineteen

import strconv
import utils

fn atoi_or_die(s string) i64 {
	n := strconv.atoi64(s) or { exit(1) }
	return n
}

// Instruction pointer bound to register `ip_reg`. The register holds the IP just
// before each instruction runs; after the instruction it is written back (IP+1).
fn apply_opcode_i64(mut reg []i64, name string, a i64, b i64, c i64) {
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

struct Program {
	ip_reg  int
	prog    [][]string
}

fn parse(path string) Program {
	mut lines := utils.get_input_from_file(path)
	mut ip_reg := 0
	mut prog := [][]string{}
	for line in lines {
		t := line.trim_space()
		if t == '' {
			continue
		}
		if t.starts_with('#ip') {
			ip_reg = int(atoi_or_die(t[4..].trim_space()))
			continue
		}
		prog << t.split(' ')
	}
	return Program{ip_reg, prog}
}

fn run(prog Program, init_reg0 i64) i64 {
	mut reg := []i64{len: 6, init: 0}
	reg[0] = init_reg0
	mut ip := int(0)
	for ip < prog.prog.len {
		reg[prog.ip_reg] = i64(ip)
		instr := prog.prog[ip]
		name := instr[0]
		a := atoi_or_die(instr[1])
		b := atoi_or_die(instr[2])
		c := atoi_or_die(instr[3])
		apply_opcode_i64(mut reg, name, a, b, c)
		ip = int(reg[prog.ip_reg]) + 1
	}
	return reg[0]
}

// The input program's setup block (indexes 17..35) seeds register 3 with the
// constant the main loop then iterates over. Interpreting the full nested loop
// costs O(N^2) primitive ops (~1.1e14 for part 2); stop right before the main
// loop starts instead and read the constant out of register 3.
fn setup_constant(prog Program, init_reg0 i64) i64 {
	mut reg := []i64{len: 6, init: 0}
	reg[0] = init_reg0
	mut ip := int(0)
	for ip < prog.prog.len {
		if ip == 1 {
			return reg[3]
		}
		reg[prog.ip_reg] = i64(ip)
		instr := prog.prog[ip]
		name := instr[0]
		a := atoi_or_die(instr[1])
		b := atoi_or_die(instr[2])
		c := atoi_or_die(instr[3])
		apply_opcode_i64(mut reg, name, a, b, c)
		ip = int(reg[prog.ip_reg]) + 1
	}
	return reg[3]
}

fn sum_of_divisors(n i64) i64 {
	mut sum := i64(0)
	mut d := i64(1)
	for d * d <= n {
		if n % d == 0 {
			sum += d
			other := n / d
			if other != d {
				sum += other
			}
		}
		d++
	}
	return sum
}

pub fn register_zero_part1(input_path string) i64 {
	return run(parse(input_path), 0)
}

// The main loop adds r1 to r0 whenever r1 * r2 == r3, i.e. it computes the sum
// of the divisors of register 3. Interpreting it literally is far too slow for
// part 2, so sum them directly.
pub fn register_zero_part2(input_path string) i64 {
	prog := parse(input_path)
	n := setup_constant(prog, 1)
	if n <= 0 {
		// not the sum-of-divisors structure (the worked example): interpret literally
		return run(prog, 1)
	}
	return sum_of_divisors(n)
}
