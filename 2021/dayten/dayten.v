module dayten

import utils

fn matching_close(open u8) u8 {
	return match open {
		`(` { u8(`)`) }
		`[` { u8(`]`) }
		`{` { u8(`}`) }
		`<` { u8(`>`) }
		else { u8(`?`) }
	}
}

fn syntax_points(ch u8) int {
	return match ch {
		`)` { 3 }
		`]` { 57 }
		`}` { 1197 }
		`>` { 25137 }
		else { 0 }
	}
}

fn autocomplete_points(ch u8) i64 {
	return match ch {
		`)` { 1 }
		`]` { 2 }
		`}` { 3 }
		`>` { 4 }
		else { 0 }
	}
}

pub fn syntax_error_score(path string) int {
	lines := utils.get_input_from_file(path)
	mut total := 0
	for raw in lines {
		line := raw.trim_space()
		if line.len == 0 {
			continue
		}
		mut stack := []u8{}
		mut bad := u8(0)
		for i in 0 .. line.len {
			ch := line[i]
			if ch == `(` || ch == `[` || ch == `{` || ch == `<` {
				stack << ch
				continue
			}
			if stack.len == 0 || matching_close(stack[stack.len - 1]) != ch {
				bad = ch
				break
			}
			stack.pop()
		}
		if bad != 0 {
			total += syntax_points(bad)
		}
	}
	return total
}

pub fn middle_autocomplete_score(path string) i64 {
	lines := utils.get_input_from_file(path)
	mut scores := []i64{}
	for raw in lines {
		line := raw.trim_space()
		if line.len == 0 {
			continue
		}
		mut stack := []u8{}
		mut bad := u8(0)
		for i in 0 .. line.len {
			ch := line[i]
			if ch == `(` || ch == `[` || ch == `{` || ch == `<` {
				stack << ch
				continue
			}
			if stack.len == 0 || matching_close(stack[stack.len - 1]) != ch {
				bad = ch
				break
			}
			stack.pop()
		}
		if bad != 0 {
			continue
		}
		mut s := i64(0)
		for stack.len > 0 {
			s = s * 5 + autocomplete_points(matching_close(stack.pop()))
		}
		scores << s
	}
	scores.sort()
	return scores[scores.len / 2]
}
