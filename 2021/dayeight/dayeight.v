module dayeight

import utils
import strconv

const digits = {
	'abcefg': '0'
	'cf': '1'
	'acdeg': '2'
	'acdfg': '3'
	'bcdf': '4'
	'abdfg': '5'
	'abdefg': '6'
	'acf': '7'
	'abcdefg': '8'
	'abcdfg': '9'
}

fn sorted_join(s string) string {
	mut arr := s.split('')
	arr.sort()
	return arr.join('')
}

struct SplitLine {
	patterns []string
	outputs   []string
}

fn parse_line(line string) SplitLine {
	parts := line.trim_space().split('|')
	mut pats := []string{}
	mut outs := []string{}
	for tok in parts[0].trim_space().split(' ') {
		if tok.trim_space().len > 0 {
			pats << sorted_join(tok.trim_space())
		}
	}
	for tok in parts[1].trim_space().split(' ') {
		if tok.trim_space().len > 0 {
			outs << sorted_join(tok.trim_space())
		}
	}
	return SplitLine{pats, outs}
}

fn easy_outputs(outs []string) i64 {
	mut n := i64(0)
	for o in outs {
		if o.len == 2 || o.len == 3 || o.len == 4 || o.len == 7 {
			n += 1
		}
	}
	return n
}

fn decode_with_perm(perm []string, pats []string) ?map[string]string {
	mut letter_to_pos := map[string]string{}
	for i in 0 .. 7 {
		letter_to_pos[perm[i]] = 'abcdefg'[i..i + 1]
	}
	mut dec := map[string]string{}
	mut used := map[string]bool{}
	for p in pats {
		mut d := []string{}
		for c in p.split('') {
			d << letter_to_pos[c]
		}
		d.sort()
		ds := d.join('')
		dg := digits[ds]
		if ds !in digits {
			return none
		}
		dec[p] = dg
		used[dg] = true
	}
	if used.len != 10 {
		return none
	}
	return dec
}

fn find_mapping(pats []string, depth int, perm []string, used []bool) ?map[string]string {
	if depth == 7 {
		return decode_with_perm(perm, pats)
	}
	for i in 0 .. 7 {
		if used[i] {
			continue
		}
		ch := 'abcdefg'[i..i + 1]
		mut new_perm := []string{cap: 7}
		for j in 0 .. depth {
			new_perm << perm[j]
		}
		new_perm << ch
		mut new_used := []bool{len: 7}
		for j in 0 .. 7 {
			new_used[j] = used[j]
		}
		new_used[i] = true
		if m := find_mapping(pats, depth + 1, new_perm, new_used) {
			return m
		}
	}
	return none
}

fn output_value(line string) i64 {
	l := parse_line(line)
	mapping := find_mapping(l.patterns, 0, []string{}, []bool{len: 7})
	mut num := ''
	if m := mapping {
		for o in l.outputs {
			num += m[o]
		}
	} else {
		println('no mapping for line')
		exit(1)
	}
	return i64(strconv.atoi(num) or { 0 })
}

/// Part 1: count outputs of digits 1, 7, 4, 8.
pub fn count_easy(path string) i64 {
	lines := utils.get_input_from_file(path)
	mut total := i64(0)
	for line in lines {
		if line.trim_space().len == 0 {
			continue
		}
		total += easy_outputs(parse_line(line).outputs)
	}
	return total
}

/// Part 2: sum of the four-digit outputs.
pub fn sum_outputs(path string) i64 {
	lines := utils.get_input_from_file(path)
	mut total := i64(0)
	for line in lines {
		if line.trim_space().len == 0 {
			continue
		}
		total += output_value(line)
	}
	return total
}
