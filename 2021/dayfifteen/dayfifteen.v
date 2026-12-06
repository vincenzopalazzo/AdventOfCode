module dayfifteen

import utils

struct Entry {
mut:
	pos  int
	risk int
}

fn heap_push(mut h []Entry, e Entry) {
	h << e
	i := h.len - 1
	mut j := i
	for j > 0 {
		parent := (j - 1) / 2
		if h[parent].risk <= h[j].risk {
			break
		}
		h[parent], h[j] = h[j], h[parent]
		j = parent
	}
}

fn heap_pop(mut h []Entry) Entry {
	top := h[0]
	last := h[h.len - 1]
	h.delete_last()
	if h.len > 0 {
		h[0] = last
		mut i := 0
		for {
			left := 2 * i + 1
			right := 2 * i + 2
			mut smallest := i
			if left < h.len && h[left].risk < h[smallest].risk {
				smallest = left
			}
			if right < h.len && h[right].risk < h[smallest].risk {
				smallest = right
			}
			if smallest == i {
				break
			}
			h[i], h[smallest] = h[smallest], h[i]
			i = smallest
		}
	}
	return top
}

fn dijkstra(grid [][]int) int {
	r := grid.len
	c := grid[0].len
	mut dist := [][]int{len: r, init: []int{len: c, init: 1 << 30}}
	dist[0][0] = 0
	mut pq := []Entry{}
	heap_push(mut pq, Entry{0, 0})
	dirs := [1, 0, -1, 0, 0, 1, 0, -1]
	for pq.len > 0 {
		cur := heap_pop(mut pq)
		r0 := cur.pos / c
		c0 := cur.pos % c
		if cur.risk != dist[r0][c0] {
			continue
		}
		for i in 0 .. 4 {
			nr := r0 + dirs[i * 2]
			nc := c0 + dirs[i * 2 + 1]
			if nr < 0 || nc < 0 || nr >= r || nc >= c {
				continue
			}
			nd := cur.risk + grid[nr][nc]
			if nd < dist[nr][nc] {
				dist[nr][nc] = nd
				heap_push(mut pq, Entry{nr * c + nc, nd})
			}
		}
	}
	return dist[r - 1][c - 1]
}

fn load_grid(path string) [][]int {
	lines := utils.get_input_from_file(path)
	mut grid := [][]int{}
	for line in lines {
		s := line.trim_space()
		if s.len == 0 {
			continue
		}
		mut row := []int{}
		for ch in s {
			row << int(ch - `0`)
		}
		grid << row
	}
	return grid
}

fn tile5(grid [][]int) [][]int {
	r := grid.len
	c := grid[0].len
	mut big := [][]int{}
	for tr in 0 .. 5 {
		for row in 0 .. r {
			mut brow := []int{}
			for tc in 0 .. 5 {
				for col in 0 .. c {
					v := (grid[row][col] + tr + tc - 1) % 9 + 1
					brow << v
				}
			}
			big << brow
		}
	}
	return big
}

pub fn lowest_risk(path string) int {
	grid := load_grid(path)
	return dijkstra(grid)
}

pub fn lowest_risk_tiled(path string) int {
	grid := load_grid(path)
	big := tile5(grid)
	return dijkstra(big)
}
