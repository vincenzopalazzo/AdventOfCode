module daytwentytwo

import strconv
import utils

const mod_num = 20183

struct Cave {
	depth   int
	tax     int
	tay     int
	grid_w  int
	grid_h  int
	erosion [][]int
}

fn build_cave(depth int, tax int, tay int, margin int) Cave {
	size := if tax > tay { tax } else { tay } + 1 + margin
	mut g := [][]int{len: size, init: []int{len: size, init: 0}}
	for y in 0..size {
		for x in 0..size {
			varidx := if (x == 0 && y == 0) || (x == tax && y == tay) {
				0
			} else if y == 0 {
				x * 16807
			} else if x == 0 {
				y * 48271
			} else {
				g[y - 1][x] * g[y][x - 1]
			}
			g[y][x] = (varidx + depth) % mod_num
		}
	}
	return Cave{depth, tax, tay, size, size, g}
}

fn region_type(g [][]int, x int, y int) int {
	return g[y][x] % 3
}

fn parse(input_path string) (int, int, int) {
	raw := utils.get_input_from_file_raw(input_path).trim_space()
	lines := raw.split_into_lines()
	depth := strconv.atoi(lines[0].all_after('depth: ')) or { exit(1) }
	coords := lines[1].all_after('target: ').split(',')
	tpx := strconv.atoi(coords[0]) or { exit(1) }
	tpy := strconv.atoi(coords[1]) or { exit(1) }
	return depth, tpx, tpy
}

pub fn total_risk(input_path string) int {
	depth, tx, ty := parse(input_path)
	cave := build_cave(depth, tx, ty, 0)
	mut total := 0
	for y in 0..(ty + 1) {
		for x in 0..(tx + 1) {
			total += region_type(cave.erosion, x, y)
		}
	}
	return total
}

// tools: 0 = neither, 1 = torch, 2 = climbing
fn tool_allowed(region int, tool int) bool {
	match region {
		0 { return tool != 0 } // rocky: torch or climbing
		1 { return tool != 1 } // wet: climbing or neither
		2 { return tool != 2 } // narrow: torch or neither
		else { return false }
	}
}

fn other_tool(region int, tool int) int {
	for t in [0, 1, 2] {
		if t != tool && tool_allowed(region, t) {
			return t
		}
	}
	return -1
}

fn encode_key(x int, y int, tool int) i64 {
	return (i64(x) * 1000000 + i64(y)) * 3 + i64(tool)
}

struct State {
	cost int
	x    int
	y    int
	tool int
}

fn heap_push(mut heap []State, s State) {
	heap << s
	mut i := heap.len - 1
	for i > 0 {
		p := (i - 1) / 2
		if heap[p].cost > heap[i].cost {
			tmp := heap[p]
			heap[p] = heap[i]
			heap[i] = tmp
			i = p
		} else {
			break
		}
	}
}

fn heap_pop(mut heap []State) State {
	top := heap[0]
	last := heap.len - 1
	heap[0] = heap[last]
	heap.delete_last()
	mut i := 0
	for true {
		l := 2 * i + 1
		r := l + 1
		mut smallest := i
		if l < heap.len && heap[l].cost < heap[smallest].cost {
			smallest = l
		}
		if r < heap.len && heap[r].cost < heap[smallest].cost {
			smallest = r
		}
		if smallest == i {
			break
		}
		tmp := heap[i]
		heap[i] = heap[smallest]
		heap[smallest] = tmp
		i = smallest
	}
	return top
}

fn push_state(mut dist map[i64]int, mut heap []State, cost int, x int, y int, tool int) {
	k := encode_key(x, y, tool)
	if d := dist[k] or { 1 << 30 } {
		if cost >= d {
			return
		}
	}
	dist[k] = cost
	heap_push(mut heap, State{cost, x, y, tool})
}

pub fn fastest_path(input_path string) int {
	depth, tx, ty := parse(input_path)
	cave := build_cave(depth, tx, ty, 60)
	mut dist := map[i64]int{}
	mut heap := []State{}
	start := encode_key(0, 0, 1)
	dist[start] = 0
	heap_push(mut heap, State{0, 0, 0, 1})
	dirs := [[0, -1], [0, 1], [-1, 0], [1, 0]]
	for heap.len > 0 {
		node := heap_pop(mut heap)
		ck := encode_key(node.x, node.y, node.tool)
		d := dist[ck] or { 1 << 30 }
		if node.cost > d {
			continue
		}
		if node.x == tx && node.y == ty && node.tool == 1 {
			return node.cost
		}
		nreg := region_type(cave.erosion, node.x, node.y)
		for ddelta in dirs {
			nx := node.x + ddelta[0]
			ny := node.y + ddelta[1]
			if nx < 0 || ny < 0 || nx >= cave.grid_w || ny >= cave.grid_h {
				continue
			}
			nreg2 := region_type(cave.erosion, nx, ny)
			if tool_allowed(nreg2, node.tool) {
				push_state(mut dist, mut heap, node.cost + 1, nx, ny, node.tool)
			}
		}
		nt := other_tool(nreg, node.tool)
		if nt != -1 {
			push_state(mut dist, mut heap, node.cost + 7, node.x, node.y, nt)
		}
	}
	return -1
}
