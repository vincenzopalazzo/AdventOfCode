module dayseven

import utils

struct Step {
mut:
	name string
	deps []string
}

fn parse_graph(input_path string) map[string]Step {
	lines := utils.get_input_from_file(input_path)
	mut steps := map[string]Step{}
	for line in lines {
		if line.len == 0 {
			continue
		}
		// "Step X must be finished before step Y can begin."
		parts := line.split(' ')
		dep := parts[1]
		needs := parts[7]
		mut needs_step := steps[needs] or {
			Step{name: needs}
		}
		if dep !in steps {
			steps[dep] = Step{name: dep}
		}
		needs_step.deps << dep
		steps[needs] = needs_step
	}
	return steps
}

fn ready_steps(steps map[string]Step, done map[string]bool, busy map[string]bool) []string {
	mut ready := []string{}
	for name, step in steps {
		if name in done || name in busy {
			continue
		}
		mut all := true
		for dep in step.deps {
			if !done[dep] {
				all = false
				break
			}
		}
		if all {
			ready << name
		}
	}
	ready.sort()
	return ready
}

/// Day 7 part 1: order in which steps are completed, breaking ties
/// alphabetically.
pub fn instruction_order(input_path string) string {
	steps := parse_graph(input_path)
	mut done := map[string]bool{}
	mut order := ''
	for done.len < steps.len {
		ready := ready_steps(steps, done, {})
		if ready.len == 0 {
			break
		}
		order += ready[0]
		done[ready[0]] = true
	}
	return order
}

/// Day 7 part 2: total seconds for `workers` workers to finish everything,
/// each step taking `base + (letter - A) + 1` seconds.
pub fn construction_time(input_path string, workers int, base int) int {
	steps := parse_graph(input_path)
	mut done := map[string]bool{}
	mut finish_at := map[string]int{} // worker occupant -> finish second
	mut second := 0
	for done.len < steps.len {
		// free worker slots
		mut free := workers - finish_at.len
		if free > 0 {
			mut busy := map[string]bool{}
			for name, _ in finish_at {
				busy[name] = true
			}
			for name in ready_steps(steps, done, busy) {
				if free == 0 {
					break
				}
				work := base + int(name[0]) - int(`A`) + 1
				finish_at[name] = second + work
				free--
			}
		}
		if finish_at.len == 0 {
			second++
			continue
		}
		mut next_finish := 1 << 30
		for _, f in finish_at {
			if f < next_finish {
				next_finish = f
			}
		}
		mut finished := []string{}
		for name, f in finish_at {
			if f == next_finish {
				done[name] = true
				finished << name
			}
		}
		for name in finished {
			finish_at.delete(name)
		}
		second = next_finish
	}
	return second
}
