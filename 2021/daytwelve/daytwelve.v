module daytwelve

import utils

fn is_small(n string) bool {
	return n.len > 0 && n[0] >= `a` && n[0] <= `z`
}

fn build_graph(path string) map[string][]string {
	lines := utils.get_input_from_file(path)
	mut graph := map[string][]string{}
	for line in lines {
		s := line.trim_space()
		if s.len == 0 {
			continue
		}
		parts := s.split('-')
		a, b := parts[0], parts[1]
		graph[a] = graph[a] or { []string{} }
		graph[b] = graph[b] or { []string{} }
		graph[a] << b
		graph[b] << a
	}
	return graph
}

fn count_from(node string, dest string, graph map[string][]string, mut smalls map[string]int, used2 bool, double bool) int {
	if node == dest {
		return 1
	}
	mut total := 0
	for nx in graph[node] or { []string{} } {
		if nx == 'start' {
			continue
		}
		n := smalls[nx] or { 0 }
		limit := if double && !used2 { 2 } else { 1 }
		if is_small(nx) && n >= limit {
			continue
		}
		mut ns := smalls.clone()
		if is_small(nx) {
			ns[nx] = n + 1
		}
		nused2 := used2 || (is_small(nx) && ns[nx] or { 0 } == 2)
		total += count_from(nx, dest, graph, mut ns, nused2, double)
	}
	return total
}

pub fn count_paths_once(path string) int {
	graph := build_graph(path)
	mut smalls := map[string]int{}
	return count_from('start', 'end', graph, mut smalls, true, false)
}

pub fn count_paths_twice(path string) int {
	graph := build_graph(path)
	mut smalls := map[string]int{}
	return count_from('start', 'end', graph, mut smalls, false, true)
}
