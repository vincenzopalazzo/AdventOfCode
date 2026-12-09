module dayfour

import strconv
import utils

// Parse "[1518-11-01 00:05] ..." into (guard_id or -1, action, minute).
struct Record {
	minute     int
	guard      int // guard id for begins-shift records, else -1
	asleep     bool // true = falls asleep, false = wakes up
	is_begin   bool
}

fn parse_record(line string) Record {
	// line: #123 @ or falls/wakes
	minute_str := line.substr(15, 17)
	minute := strconv.atoi(minute_str) or { exit(1) }
	rest := line.substr(19, line.len)
	if rest.starts_with('Guard #') {
		parts := rest.split(' ')
		id := strconv.atoi(parts[1].trim_left('#')) or { exit(1) }
		return Record{
			minute: minute
			guard: id
			asleep: false
			is_begin: true
		}
	}
	if rest.starts_with('falls asleep') {
		return Record{
			minute: minute
			guard: -1
			asleep: true
			is_begin: false
		}
	}
	return Record{
		minute: minute
		guard: -1
		asleep: false
		is_begin: false
	}
}

// Build per-guard per-minute sleep counts from the raw (unordered) log lines.
fn sleep_counts(input_path string) map[int][]int {
	lines := utils.get_input_from_file(input_path)
	mut clean := []string{}
	for line in lines {
		if line.len > 0 {
			clean << line
		}
	}
	clean.sort()
	mut counts := map[int][]int{}
	mut current_guard := -1
	mut sleep_start := 0
	for line in clean {
		rec := parse_record(line)
		if rec.is_begin {
			if rec.guard !in counts {
				counts[rec.guard] = []int{len: 60, cap: 60, init: 0}
			}
			current_guard = rec.guard
			continue
		}
		if current_guard == -1 {
			continue
		}
		if rec.asleep {
			sleep_start = rec.minute
		} else {
			mut minutes := counts[current_guard]
			for m in sleep_start .. rec.minute {
				minutes[m]++
			}
			counts[current_guard] = minutes
		}
	}
	return counts
}

/// Day 4 part 1: strategy 1 — guard with most total asleep minutes × their
/// most slept minute.
pub fn sleepiest_guard_minute(input_path string) int {
	counts := sleep_counts(input_path)
	mut best_guard := -1
	mut best_total := -1
	for guard, minutes in counts {
		mut total := 0
		for m in minutes {
			total += m
		}
		if total > best_total {
			best_total = total
			best_guard = guard
		}
	}
	minutes := counts[best_guard]
	mut best_minute := 0
	mut best_count := -1
	for i, m in minutes {
		if m > best_count {
			best_count = m
			best_minute = i
		}
	}
	return best_guard * best_minute
}

/// Day 4 part 2: strategy 2 — the (guard, minute) pair with the highest
/// single-minute sleep frequency.
pub fn most_frequent_sleep_minute(input_path string) int {
	counts := sleep_counts(input_path)
	mut best_guard := -1
	mut best_minute := 0
	mut best_count := -1
	for guard, minutes in counts {
		for i, m in minutes {
			if m > best_count {
				best_count = m
				best_minute = i
				best_guard = guard
			}
		}
	}
	return best_guard * best_minute
}
