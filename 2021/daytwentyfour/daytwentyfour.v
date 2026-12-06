module daytwentyfour

import utils

struct State {
	mut:
	w int
	x int
	y int
	z int
}

fn set_var(name string, v int, mut st State) {
	if name == 'w' {
		st.w = v
	} else if name == 'x' {
		st.x = v
	} else if name == 'y' {
		st.y = v
	} else if name == 'z' {
		st.z = v
	}
}

fn get_var(name string, st State) int {
	if name == 'w' {
		return st.w
	} else if name == 'x' {
		return st.x
	} else if name == 'y' {
		return st.y
	}
	return st.z
}

fn operand(tok string, st State) int {
	// token can be a variable name or a (possibly negative) integer literal
	if tok == 'w' || tok == 'x' || tok == 'y' || tok == 'z' {
		return get_var(tok, st)
	}
	return tok.int()
}

fn trunc_div(a int, b int) int {
	// truncate toward zero
	q, r := a / b, a % b
	_ = r
	return q
}

fn apply_block(block [][]string, mut st State, digit int) {
	for parts in block {
		op := parts[0]
		if op == 'inp' {
			set_var(parts[1], digit, mut st)
		} else {
			a := parts[1]
			bval := operand(parts[2], st)
			cur := get_var(a, st)
			if op == 'add' {
				set_var(a, cur + bval, mut st)
			} else if op == 'mul' {
				set_var(a, cur * bval, mut st)
			} else if op == 'div' {
				set_var(a, trunc_div(cur, bval), mut st)
			} else if op == 'mod' {
				m := cur % bval
				set_var(a, m, mut st)
			} else if op == 'eql' {
				if cur == bval {
					set_var(a, 1, mut st)
				} else {
					set_var(a, 0, mut st)
				}
			}
		}
	}
}

fn parse_blocks(path string) [][][]string {
	lines := utils.get_input_from_file(path)
	mut blocks := [][][]string{}
	mut cur := [][]string{}
	for line in lines {
		s := line.trim_space()
		if s.len == 0 {
			continue
		}
		parts := s.split(' ')
		if parts[0] == 'inp' && cur.len > 0 {
			blocks << cur
			cur = [][]string{}
		}
		cur << parts
	}
	if cur.len > 0 {
		blocks << cur
	}
	return blocks
}

fn run_model(blocks [][][]string, model string) int {
	mut st := State{}
	for i, block in blocks {
		d := int(model[i]) - 48
		apply_block(block, mut st, d)
	}
	return st.z
}

fn best_suffix(blocks [][][]string, pos int, z int, want_max bool, mut memo map[string]string) (bool, string) {
	if pos == blocks.len {
		return z == 0, ''
	}
	key := "${pos}:${z}"
	if key in memo {
		cached := memo[key]
		if cached == '' {
			return false, ''
		}
		return true, cached
	}
	digits := if want_max {
		[9, 8, 7, 6, 5, 4, 3, 2, 1]
	} else {
		[1, 2, 3, 4, 5, 6, 7, 8, 9]
	}
	for d in digits {
		mut st := State{z: z}
		apply_block(blocks[pos], mut st, d)
		sres, suf := best_suffix(blocks, pos + 1, st.z, want_max, mut memo)
		if sres {
			val := "${d}${suf}"
			memo[key] = val
			return true, val
		}
	}
	memo[key] = ''
	return false, ''
}

pub fn largest_model(path string) string {
	blocks := parse_blocks(path)
	mut memo := map[string]string{}
	ok, s := best_suffix(blocks, 0, 0, true, mut memo)
	if !ok {
		return ''
	}
	// sanity check: the number must actually run MONAD to z == 0
	if run_model(blocks, s) != 0 {
		return ''
	}
	return s
}

pub fn smallest_model(path string) string {
	blocks := parse_blocks(path)
	mut memo := map[string]string{}
	ok, s := best_suffix(blocks, 0, 0, false, mut memo)
	if !ok {
		return ''
	}
	if run_model(blocks, s) != 0 {
		return ''
	}
	return s
}
