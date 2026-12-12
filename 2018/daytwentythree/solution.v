module daytwentythree

import strconv
import utils

struct Nanobot {
	x i64
	y i64
	z i64
	r i64
}

fn abs64(v i64) i64 {
	return if v < 0 { -v } else { v }
}

fn l1dist(x i64, y i64, z i64, bot Nanobot) i64 {
	return abs64(x - bot.x) + abs64(y - bot.y) + abs64(z - bot.z)
}

/// Parse `pos=<x,y,z>, r=R` lines; coordinates are huge (~1e8).
fn parse_input(input_path string) []Nanobot {
	lines := utils.get_input_from_file(input_path)
	mut bots := []Nanobot{}
	for line in lines {
		parts := line.split('>, r=')
		inside := parts[0][5..]
		coords := inside.split(',')
		x := strconv.atoi64(coords[0]) or {
			println('$coords[0] is not i64')
			exit(1)
		}
		y := strconv.atoi64(coords[1]) or {
			println('$coords[1] is not i64')
			exit(1)
		}
		z := strconv.atoi64(coords[2]) or {
			println('$coords[2] is not i64')
			exit(1)
		}
		r := strconv.atoi64(parts[1]) or {
			println('$parts[1] is not i64')
			exit(1)
		}
		bots << Nanobot{x, y, z, r}
	}
	return bots
}

/// Day 23 part 1: in range of the strongest nanobot (including itself).
pub fn in_range_of_strongest(input_path string) int {
	bots := parse_input(input_path)
	mut strongest := 0
	for i in 1 .. bots.len {
		if bots[i].r > bots[strongest].r {
			strongest = i
		}
	}
	s := bots[strongest]
	mut count := 0
	for bot in bots {
		if l1dist(s.x, s.y, s.z, bot) <= s.r {
			count += 1
		}
	}
	return count
}

struct Node {
	bound i64 // upper bound on how many bots can cover some point in the box
	dmin  i64 // lower bound on |x|+|y|+|z| over the box
	x0    i64
	x1    i64
	y0    i64
	y1    i64
	z0    i64
	z1    i64
}

/// L1 distance from a point to the box (0 when the point is inside).
fn l1_to_box(bx0 i64, bx1 i64, by0 i64, by1 i64, bz0 i64, bz1 i64, bot Nanobot) i64 {
	mut d := i64(0)
	if bot.x < bx0 {
		d += bx0 - bot.x
	} else if bot.x > bx1 {
		d += bot.x - bx1
	}
	if bot.y < by0 {
		d += by0 - bot.y
	} else if bot.y > by1 {
		d += bot.y - by1
	}
	if bot.z < bz0 {
		d += bz0 - bot.z
	} else if bot.z > bz1 {
		d += bot.z - bz1
	}
	return d
}

fn bound_count(bx0 i64, bx1 i64, by0 i64, by1 i64, bz0 i64, bz1 i64, bots []Nanobot) i64 {
	mut n := i64(0)
	for bot in bots {
		if l1_to_box(bx0, bx1, by0, by1, bz0, bz1, bot) <= bot.r {
			n += 1
		}
	}
	return n
}

fn min_abs_in(a i64, b i64) i64 {
	if a > 0 {
		return a
	}
	if b < 0 {
		return -b
	}
	return 0
}

fn origin_dmin(x0 i64, x1 i64, y0 i64, y1 i64, z0 i64, z1 i64) i64 {
	return min_abs_in(x0, x1) + min_abs_in(y0, y1) + min_abs_in(z0, z1)
}

fn better(a Node, b Node) bool {
	if a.bound != b.bound {
		return a.bound > b.bound
	}
	return a.dmin < b.dmin
}

fn heap_push(mut heap []Node, n Node) {
	heap << n
	mut i := heap.len - 1
	for i > 0 {
		p := (i - 1) / 2
		if better(heap[i], heap[p]) {
			tmp := heap[i]
			heap[i] = heap[p]
			heap[p] = tmp
			i = p
		} else {
			break
		}
	}
}

fn heap_pop(mut heap []Node) Node {
	top := heap[0]
	last := heap.len - 1
	heap[0] = heap[last]
	heap.delete_last()
	mut i := 0
	for {
		l := 2 * i + 1
		r := 2 * i + 2
		mut best := i
		if l < heap.len && better(heap[l], heap[best]) {
			best = l
		}
		if r < heap.len && better(heap[r], heap[best]) {
			best = r
		}
		if best == i {
			break
		}
		tmp := heap[i]
		heap[i] = heap[best]
		heap[best] = tmp
		i = best
	}
	return top
}

/// Day 23 part 2: point in range of the most nanobots, closest to origin.
/// Best-first branch-and-bound over a box tree.
pub fn min_origin_distance(input_path string) i64 {
	bots := parse_input(input_path)
	mut x0 := bots[0].x - bots[0].r
	mut x1 := bots[0].x + bots[0].r
	mut y0 := bots[0].y - bots[0].r
	mut y1 := bots[0].y + bots[0].r
	mut z0 := bots[0].z - bots[0].r
	mut z1 := bots[0].z + bots[0].r
	for bot in bots {
		if bot.x - bot.r < x0 {
			x0 = bot.x - bot.r
		}
		if bot.x + bot.r > x1 {
			x1 = bot.x + bot.r
		}
		if bot.y - bot.r < y0 {
			y0 = bot.y - bot.r
		}
		if bot.y + bot.r > y1 {
			y1 = bot.y + bot.r
		}
		if bot.z - bot.r < z0 {
			z0 = bot.z - bot.r
		}
		if bot.z + bot.r > z1 {
			z1 = bot.z + bot.r
		}
	}

	mut heap := []Node{}
	root := Node{
		bound: bound_count(x0, x1, y0, y1, z0, z1, bots)
		dmin:  origin_dmin(x0, x1, y0, y1, z0, z1)
		x0:    x0
		x1:    x1
		y0:    y0
		y1:    y1
		z0:    z0
		z1:    z1
	}
	heap_push(mut heap, root)

	mut best_count := i64(0)
	mut best_dist := i64(9223372036854775807)

	for heap.len > 0 {
		e := heap_pop(mut heap)
		if e.bound < best_count {
			break
		}
		if e.bound == best_count && e.dmin >= best_dist {
			continue
		}
		if e.x0 == e.x1 && e.y0 == e.y1 && e.z0 == e.z1 {
			mut c := i64(0)
			for bot in bots {
				if l1dist(e.x0, e.y0, e.z0, bot) <= bot.r {
					c += 1
				}
			}
			d := abs64(e.x0) + abs64(e.y0) + abs64(e.z0)
			if c > best_count || (c == best_count && d < best_dist) {
				best_count = c
				best_dist = d
			}
			continue
		}

		dx := e.x1 - e.x0
		dy := e.y1 - e.y0
		dz := e.z1 - e.z0
	
		mut axes := []Node{}
		if dx >= dy && dx >= dz {
			mid := e.x0 + dx / 2
			axes << Node{0, 0, e.x0, mid, e.y0, e.y1, e.z0, e.z1}
			axes << Node{0, 0, mid + 1, e.x1, e.y0, e.y1, e.z0, e.z1}
		} else if dy >= dz {
			mid := e.y0 + dy / 2
			axes << Node{0, 0, e.x0, e.x1, e.y0, mid, e.z0, e.z1}
			axes << Node{0, 0, e.x0, e.x1, mid + 1, e.y1, e.z0, e.z1}
		} else {
			mid := e.z0 + dz / 2
			axes << Node{0, 0, e.x0, e.x1, e.y0, e.y1, e.z0, mid}
			axes << Node{0, 0, e.x0, e.x1, e.y0, e.y1, mid + 1, e.z1}
		}
		for ax in axes {
			bound := bound_count(ax.x0, ax.x1, ax.y0, ax.y1, ax.z0, ax.z1, bots)
			if bound < best_count {
				continue
			}
			dmin := origin_dmin(ax.x0, ax.x1, ax.y0, ax.y1, ax.z0, ax.z1)
			if bound == best_count && dmin >= best_dist {
				continue
			}
			heap_push(mut heap, Node{bound, dmin, ax.x0, ax.x1, ax.y0, ax.y1, ax.z0, ax.z1})
		}
	}
	return best_dist
}
