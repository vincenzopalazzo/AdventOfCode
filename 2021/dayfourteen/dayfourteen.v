module dayfourteen

import utils

struct Parsed {
mut:
	template string
	rules    map[string]string
}

fn parse_input(path string) Parsed {
	lines := utils.get_input_from_file(path)
	template := lines[0].trim_space()
	mut rules := map[string]string{}
	for i in 2 .. lines.len {
		s := lines[i].trim_space()
		if s.len == 0 {
			continue
		}
		parts := s.split(' -> ')
		rules[parts[0]] = parts[1]
	}
	return Parsed{template, rules}
}

fn step_diff(template string, rules map[string]string, steps int) u64 {
	mut pair := map[string]u64{}
	mut chars := map[string]u64{}
	for i in 0 .. template.len - 1 {
		p := template[i .. i + 2]
		pair[p] = (pair[p] or { u64(0) }) + 1
	}
	for i in 0 .. template.len {
		key := template[i .. i + 1]
		chars[key] = (chars[key] or { u64(0) }) + 1
	}
	for _ in 0 .. steps {
		mut next := map[string]u64{}
		for p, n in pair {
			ins := rules[p] or {
				next[p] = (next[p] or { u64(0) }) + n
				continue
			}
			key1 := p[..1] + ins
			key2 := ins + p[1..]
			next[key1] = (next[key1] or { u64(0) }) + n
			next[key2] = (next[key2] or { u64(0) }) + n
			chars[ins] = (chars[ins] or { u64(0) }) + n
		}
		pair = next.clone()
	}
	mut min := u64(1 << 63)
	mut max := u64(0)
	for _, v in chars {
		if v < min {
			min = v
		}
		if v > max {
			max = v
		}
	}
	return max - min
}

pub fn polymer_difference_10(path string) u64 {
	parsed := parse_input(path)
	return step_diff(parsed.template, parsed.rules, 10)
}

pub fn polymer_difference_40(path string) u64 {
	parsed := parse_input(path)
	return step_diff(parsed.template, parsed.rules, 40)
}
