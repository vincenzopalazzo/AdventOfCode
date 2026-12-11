module dayfifteen

import utils

struct Pt {
	x int
	y int
}

struct Unit {
mut:
	kind u8
	x    int
	y    int
	hp   int
}

struct Fight {
mut:
	grid  []string
	w     int
	units []Unit
}

const moves = [Pt{0, -1}, Pt{-1, 0}, Pt{1, 0}, Pt{0, 1}]

fn parse(input_path string) Fight {
	lines := utils.get_input_from_file(input_path)
	mut grid := []string{}
	mut units := []Unit{}
	w := lines[0].len
	for y, line in lines {
		mut row := ''
		for x := 0; x < line.len; x++ {
			ch := line[x]
			if ch == `G` || ch == `E` {
				units << Unit{
					kind: ch
					x:    x
					y:    y
					hp:   200
				}
				row += '.'
			} else {
				row += line[x..x + 1]
			}
		}
		grid << row
	}
	return Fight{
		grid:  grid
		w:     w
		units: units
	}
}

fn reading_order(a Unit, b Unit) int {
	if a.y < b.y {
		return -1
	}
	if a.y > b.y {
		return 1
	}
	if a.x < b.x {
		return -1
	}
	if a.x > b.x {
		return 1
	}
	return 0
}

fn iabs(n int) int {
	if n < 0 {
		return -n
	}
	return n
}

fn walkable(fight Fight, x int, y int, srcx int, srcy int) bool {
	if y < 0 || y >= fight.grid.len || x < 0 || x >= fight.w {
		return false
	}
	if fight.grid[y][x] == `#` {
		return false
	}
	for u in fight.units {
		if u.hp > 0 && u.x == x && u.y == y && !(u.x == srcx && u.y == srcy) {
			return false
		}
	}
	return true
}

fn bfs_dist(fight Fight, srcx int, srcy int, exemp_x int, exemp_y int) []int {
	w := fight.w
	h := fight.grid.len
	mut dist := []int{len: w * h, init: -1}
	mut queue := []Pt{}
	dist[srcy * w + srcx] = 0
	queue << Pt{srcx, srcy}
	mut head := 0
	for head < queue.len {
		cx := queue[head].x
		cy := queue[head].y
		head++
		d := dist[cy * w + cx]
		for m in moves {
			nx := cx + m.x
			ny := cy + m.y
			if !walkable(fight, nx, ny, exemp_x, exemp_y) {
				continue
			}
			if dist[ny * w + nx] != -1 {
				continue
			}
			dist[ny * w + nx] = d + 1
			queue << Pt{nx, ny}
		}
	}
	return dist
}

fn in_range_squares(fight Fight, u Unit) []Pt {
	mut out := []Pt{}
	mut seen := map[string]bool{}
	for e in fight.units {
		if e.hp <= 0 || e.kind == u.kind {
			continue
		}
		for m in moves {
			nx := e.x + m.x
			ny := e.y + m.y
			if ny < 0 || ny >= fight.grid.len || nx < 0 || nx >= fight.w {
				continue
			}
			if fight.grid[ny][nx] == `#` {
				continue
			}
			key := nx.str() + ',' + ny.str()
			if seen[key] {
				continue
			}
			mut blocked := false
			for other in fight.units {
				if other.hp > 0 && other.x == nx && other.y == ny {
					blocked = true
					break
				}
			}
			if blocked {
				continue
			}
			seen[key] = true
			out << Pt{nx, ny}
		}
	}
	return out
}

fn unit_turn(mut fight Fight, idx int, elf_atk int, gob_atk int) bool {
	u := fight.units[idx]
	// Identify targets; if none remain, combat ends.
	mut has_target := false
	for e in fight.units {
		if e.hp > 0 && e.kind != u.kind {
			has_target = true
			break
		}
	}
	if !has_target {
		return true
	}
	// Already in range?
	mut in_range_now := false
	for e in fight.units {
		if e.hp > 0 && e.kind != u.kind && iabs(e.x - u.x) + iabs(e.y - u.y) == 1 {
			in_range_now = true
			break
		}
	}
	// Move if we are not in range.
	if !in_range_now {
		dist := bfs_dist(fight, u.x, u.y, u.x, u.y)
		candidates := in_range_squares(fight, u)
		mut best_d := -1
		mut best_x := 0
		mut best_y := 0
		for sq in candidates {
			d := dist[sq.y * fight.w + sq.x]
			if d == -1 {
				continue
			}
			if best_d == -1 || d < best_d || (d == best_d && (sq.y < best_y || (sq.y == best_y && sq.x < best_x))) {
				best_d = d
				best_x = sq.x
				best_y = sq.y
			}
		}
		if best_d != -1 {
			// Take the first step on a shortest path to the destination,
			// choosing the step first in reading order. Distance field is
			// measured from the chosen square so a step only counts when it
			// really lies on a shortest path to it.
			dist_t := bfs_dist(fight, best_x, best_y, u.x, u.y)
			mut step_x := -1
			mut step_y := -1
			for m in moves {
				nx := u.x + m.x
				ny := u.y + m.y
				if !walkable(fight, nx, ny, u.x, u.y) {
					continue
				}
				if dist_t[ny * fight.w + nx] != best_d - 1 {
					continue
				}
				if step_x == -1 || ny < step_y || (ny == step_y && nx < step_x) {
					step_x = nx
					step_y = ny
				}
			}
			if step_x != -1 {
				mut moved := fight.units[idx]
				moved.x = step_x
				moved.y = step_y
				fight.units[idx] = moved
			}
		}
	}
	// Attack.
	u2 := fight.units[idx]
	mut best := -1
	for j, e in fight.units {
		if e.hp <= 0 || e.kind == u2.kind {
			continue
		}
		if iabs(e.x - u2.x) + iabs(e.y - u2.y) != 1 {
			continue
		}
		if best == -1 {
			best = j
			continue
		}
		cur := fight.units[best]
		if e.hp < cur.hp || (e.hp == cur.hp && reading_order(e, cur) < 0) {
			best = j
		}
	}
	if best == -1 {
		// No targets in range; nothing happens (combat continues).
		return false
	}
	atk := if u2.kind == `E` { elf_atk } else { gob_atk }
	mut target := fight.units[best]
	target.hp -= atk
	fight.units[best] = target
	return false
}

fn outcome(fight Fight, rounds i64) i64 {
	mut hp := i64(0)
	for u in fight.units {
		if u.hp > 0 {
			hp += i64(u.hp)
		}
	}
	return rounds * hp
}

/// Simulate combat with the given elf attack power.
/// Returns (outcome, elves left alive, goblins left alive, initial elf count).
fn simulate(input_path string, elf_atk int) (i64, int, int, i64, int) {
	mut fight := parse(input_path)
	mut init_elves := 0
	for u in fight.units {
		if u.kind == `E` {
			init_elves++
		}
	}
	mut rounds := i64(0)
	for {
		// Reading order of the units still alive at the start of the round.
		mut order := []int{}
		for i, u in fight.units {
			if u.hp > 0 {
				order << i
			}
		}
		// Simple insertion sort by reading order.
		for i := 1; i < order.len; i++ {
			mut j := i
			for j > 0 {
				a := fight.units[order[j - 1]]
				b := fight.units[order[j]]
				if reading_order(a, b) <= 0 {
					break
				}
				t := order[j - 1]
				order[j - 1] = order[j]
				order[j] = t
				j--
			}
		}
		for idx in order {
			if fight.units[idx].hp <= 0 {
				continue
			}
			if unit_turn(mut fight, idx, elf_atk, 3) {
				mut elves_alive := 0
				mut goblins_alive := 0
				for u in fight.units {
					if u.hp > 0 {
						if u.kind == `E` {
							elves_alive++
						} else {
							goblins_alive++
						}
					}
				}
				return outcome(fight, rounds), elves_alive, goblins_alive, rounds, init_elves
			}
		}
		rounds++
	}
	return 0, 0, 0, 0, init_elves
}

/// Day 15 part 1: full rounds completed times the sum of remaining hit points.
pub fn combat_outcome(input_path string) i64 {
	res, _, _, _, _ := simulate(input_path, 3)
	return res
}

/// Day 15 part 2: lowest Elf attack power (>= 4) at which the Elves win
/// with no Elf dying. Goblins always have attack power 3.
pub fn combat_outcome2(input_path string) i64 {
	for atk := 4; atk < 4096; atk++ {
		res, elves_alive, goblins_alive, _, init_elves := simulate(input_path, atk)
		if goblins_alive == 0 && elves_alive == init_elves {
			return res
		}
	}
	return 0
}
