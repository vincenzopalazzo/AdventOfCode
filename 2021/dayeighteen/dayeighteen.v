module dayeighteen

import utils

@[heap]
struct Node {
mut:
	is_num bool
	val    u64
	left   &Node = unsafe { nil }
	right  &Node = unsafe { nil }
}

struct Ref {
mut:
	n     &Node
	depth int
}

struct Parser {
mut:
	s string
	i int
}

fn (mut p Parser) parse_node() &Node {
	if p.s[p.i] == `[` {
		p.i += 1
		l := p.parse_node()
		p.i += 1 // ','
		r := p.parse_node()
		p.i += 1 // ']'
		mut n := Node{
			is_num: false
		}
		n.left = l
		n.right = r
		return &n
	}
	mut v := u64(0)
	for p.i < p.s.len && p.s[p.i] >= `0` && p.s[p.i] <= `9` {
		v = v * 10 + u64(p.s[p.i] - `0`)
		p.i += 1
	}
	mut n := Node{
		is_num: true
		val:    v
	}
	return &n
}

fn parse(s string) &Node {
	mut p := Parser{
		s: s
		i: 0
	}
	return p.parse_node()
}

fn collect(n &Node, depth int, mut out []Ref) {
	out << Ref{n, depth}
	if !n.is_num {
		collect(n.left, depth + 1, mut out)
		collect(n.right, depth + 1, mut out)
	}
}

fn tree_size(n &Node) int {
	if n.is_num {
		return 1
	}
	return 1 + tree_size(n.left) + tree_size(n.right)
}

fn do_explode(root &Node) bool {
	mut out := []Ref{}
	collect(root, 1, mut out)
	for i in 0 .. out.len {
		mut r := out[i]
		if !r.n.is_num && r.depth >= 5 {
			a := i64(r.n.left.val)
			b := i64(r.n.right.val)
			end := i + tree_size(r.n)
			for j := i - 1; j >= 0; j-- {
				if out[j].n.is_num {
					out[j].n.val = u64(i64(out[j].n.val) + a)
					break
				}
			}
			for j := end; j < out.len; j++ {
				if out[j].n.is_num {
					out[j].n.val = u64(i64(out[j].n.val) + b)
					break
				}
			}
			r.n.is_num = true
			r.n.val = 0
			return true
		}
	}
	return false
}

fn do_split(root &Node) bool {
	mut out := []Ref{}
	collect(root, 1, mut out)
	for mut r in out {
		if r.n.is_num && r.n.val >= 10 {
			v := r.n.val
			mut l := Node{
				is_num: true
				val:    v / 2
			}
			mut rr := Node{
				is_num: true
				val:    v - v / 2
			}
			r.n.is_num = false
			r.n.val = 0
			r.n.left = &l
			r.n.right = &rr
			return true
		}
	}
	return false
}

fn reduce(root &Node) {
	for {
		if do_explode(root) {
			continue
		}
		if do_split(root) {
			continue
		}
		return
	}
}

fn add_nodes(a &Node, b &Node) &Node {
	mut n := Node{
		is_num: false
	}
	n.left = a
	n.right = b
	return &n
}

fn magnitude(n &Node) u64 {
	if n.is_num {
		return n.val
	}
	return 3 * magnitude(n.left) + 2 * magnitude(n.right)
}

pub fn sum_magnitude(path string) u64 {
	lines := utils.get_input_from_file(path)
	mut total := ?&Node(none)
	for raw in lines {
		s := raw.trim_space()
		if s.len == 0 {
			continue
		}
		mut n := parse(s)
		if t := total {
			mut new_total := add_nodes(t, n)
			reduce(new_total)
			total = new_total
		} else {
			total = n
		}
	}
	if t := total {
		return magnitude(t)
	}
	return 0
}

pub fn max_magnitude(path string) u64 {
	lines := utils.get_input_from_file(path)
	mut exprs := []string{}
	for raw in lines {
		s := raw.trim_space()
		if s.len == 0 {
			continue
		}
		exprs << s
	}
	mut best := u64(0)
	for i in 0 .. exprs.len {
		for j in 0 .. exprs.len {
			if i == j {
				continue
			}
			mut r := add_nodes(parse(exprs[i]), parse(exprs[j]))
			reduce(r)
			m := magnitude(r)
			if m > best {
				best = m
			}
		}
	}
	return best
}
