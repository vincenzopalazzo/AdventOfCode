module daytwenty

import utils

struct Span {
	s int
	e int
}

fn key(y int, x int) int {
	return y * 1000000 + x
}

struct MapGraph {
mut:
	start     int
	adj       map[int][]int
}

fn regex_tokens(regex string) []u8 {
	mut out := []u8{}
	for i := 0; i < regex.len; i++ {
		match regex[i] {
			`^`, `$` { continue }
			`N`, `S`, `E`, `W`, `|`, `(`, `)` { out << regex[i] }
			else {}
		}
	}
	return out
}

fn dir_delta(d u8) (int, int) {
	match d {
		`N` { return -1, 0 }
		`S` { return 1, 0 }
		`E` { return 0, 1 }
		`W` { return 0, -1 }
		else { return 0, 0 }
	}
}

// Processes tokens[start..end) starting from every room in `current`,
// recording every room and door touched in `graph`. Returns the rooms active
// after the span.
fn walk_span(tokens []u8, start int, end int,
	current map[int]bool,
	mut graph MapGraph,
) map[int]bool {
	mut cur := current.clone()
	mut i := start
	for i < end {
		t := tokens[i]
		if t == `(` {
			mut depth := 0
			mut j := i
			for ; j < end; j++ {
				if tokens[j] == `(` {
					depth++
				} else if tokens[j] == `)` {
					depth--
					if depth == 0 {
						break
					}
				}
			}
			// split the paren body on top-level '|'
			mut options := []Span{}
			mut depth2 := 0
			mut opt_start := i + 1
			for k := i + 1; k < j; k++ {
				if tokens[k] == `(` {
					depth2++
				} else if tokens[k] == `)` {
					depth2--
				} else if tokens[k] == `|` && depth2 == 0 {
					options << Span{opt_start, k}
					opt_start = k + 1
				}
			}
			options << Span{opt_start, j}
			mut merged := map[int]bool{}
			for opt in options {
				sub := walk_span(tokens, opt.s, opt.e, cur, mut graph)
				for p, _ in sub {
					merged[p] = true
				}
			}
			cur = merged.clone()
			i = j + 1
			continue
		}
		dy, dx := dir_delta(t)
		mut nxt := map[int]bool{}
		for p, _ in cur {
			py := p / 1000000
			px := p % 1000000
			qy := py + dy
			qx := px + dx
			q := key(qy, qx)
			mut la := if p in graph.adj { graph.adj[p] } else { []int{} }
			la << q
			graph.adj[p] = la
			mut lb := if q in graph.adj { graph.adj[q] } else { []int{} }
			lb << p
			graph.adj[q] = lb
			nxt[q] = true
		}
		cur = nxt.clone()
		i++
	}
	return cur
}

fn parse(regex string) MapGraph {
	mut graph := MapGraph{adj: map[int][]int{}}
	graph.start = key(0, 0)
	tokens := regex_tokens(regex)
	mut current := map[int]bool{}
	current[key(0, 0)] = true
	walk_span(tokens, 0, tokens.len, current, mut graph)
	return graph
}

fn bfs(graph MapGraph) map[int]int {
	mut dist := map[int]int{}
	mut queue := []int{}
	dist[graph.start] = 0
	queue << graph.start
	for queue.len > 0 {
		mut nq := []int{}
		for p in queue {
			for q in graph.adj[p] {
				if q in dist {
					continue
				}
				dist[q] = dist[p] + 1
				nq << q
			}
		}
		queue = nq.clone()
	}
	return dist
}

pub fn furthest_doors(input_path string) int {
	regex := utils.get_input_from_file_raw(input_path).trim_space()
	graph := parse(regex)
	dist := bfs(graph)
	mut maxd := 0
	for _, d in dist {
		if d > maxd {
			maxd = d
		}
	}
	return maxd
}

pub fn rooms_1000_doors_or_more(input_path string) int {
	regex := utils.get_input_from_file_raw(input_path).trim_space()
	graph := parse(regex)
	dist := bfs(graph)
	mut count := 0
	for _, d in dist {
		if d >= 1000 {
			count++
		}
	}
	return count
}
