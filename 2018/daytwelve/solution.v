module daytwelve

import utils

fn parse_input(input_path string) ([]int, map[string]string) {
	lines := utils.get_input_from_file(input_path)
	mut initial := []int{}
	mut rules := map[string]string{}
	for line in lines {
		if line.len == 0 {
			continue
		}
		if line.starts_with('initial state: ') {
			state := line[15..]
			for idx, ch in state {
				if ch == `#` {
					initial << idx
				}
			}
			continue
		}
		if line.contains(' => ') {
			parts := line.split(' => ')
			rules[parts[0]] = parts[1]
		}
	}
	return initial, rules
}

fn generation(alive map[int]bool, rules map[string]string) map[int]bool {
	mut lo := 1 << 30
	mut hi := -(1 << 30)
	for k, _ in alive {
		if k < lo {
			lo = k
		}
		if k > hi {
			hi = k
		}
	}
	mut next := map[int]bool{}
	for i in lo - 2 .. hi + 3 {
		mut pattern := ''
		for j in i - 2 .. i + 3 {
			if alive[j] {
				pattern += '#'
			} else {
				pattern += '.'
			}
		}
		if rules[pattern] == '#' {
			next[i] = true
		}
	}
	return next
}

fn sum_alive(alive map[int]bool) i64 {
	mut sum := i64(0)
	for k, _ in alive {
		sum += i64(k)
	}
	return sum
}

fn alive_set(initial []int) map[int]bool {
	mut m := map[int]bool{}
	for p in initial {
		m[p] = true
	}
	return m
}

/// Day 12 part 1: sum of pot numbers with plants after 20 generations.
pub fn plant_sum_after_twenty(input_path string) string {
	initial, rules := parse_input(input_path)
	mut alive := alive_set(initial)
	for _ in 0 .. 20 {
		alive = generation(alive, rules)
	}
	return sum_alive(alive).str()
}

/// Day 12 part 2: sum of pot numbers with plants after 50 billion generations.
pub fn plant_sum_after_fifty_billion(input_path string) string {
	initial, rules := parse_input(input_path)
	mut alive := alive_set(initial)
	mut prev_sum := sum_alive(alive)
	mut stable_delta := i64(0)
	mut stable_count := 0
	mut generation_index := 0
	for generation_index < 1000 {
		alive = generation(alive, rules)
		current_sum := sum_alive(alive)
		delta := current_sum - prev_sum
		if delta == stable_delta {
			stable_count++
			if stable_count >= 3 {
				remaining := i64(50000000000) - i64(generation_index + 1)
				return (current_sum + remaining * delta).str()
			}
		} else {
			stable_delta = delta
			stable_count = 1
		}
		prev_sum = current_sum
		generation_index++
	}
	return prev_sum.str()
}
