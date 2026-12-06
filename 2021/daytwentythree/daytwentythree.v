module daytwentythree

import utils

const doors = [2, 4, 6, 8]
const want = [u8(65), u8(66), u8(67), u8(68)] // A B C D

fn abs(a int) int {
	if a < 0 {
		return -a
	}
	return a
}

fn pod_cost(t u8) i64 {
	if t == u8(65) {
		return 1 // A
	}
	if t == u8(66) {
		return 10 // B
	}
	if t == u8(67) {
		return 100 // C
	}
	return 1000 // D
}

fn room_idx(t u8) int {
	if t == u8(65) {
		return 0
	}
	if t == u8(66) {
		return 1
	}
	if t == u8(67) {
		return 2
	}
	return 3
}

fn path_clear(hall []u8, a int, b int) bool {
	lo := if a < b { a + 1 } else { b + 1 }
	hi := if a < b { b - 1 } else { a - 1 }
	for i in lo .. hi + 1 {
		if hall[i] != u8(46) { // '.'
			return false
		}
	}
	return true
}

struct State {
	mut:
	hall  []u8
	rooms [][]u8
}

fn state_str(s State) string {
	mut b := []u8{}
	b << s.hall
	for r in s.rooms {
		b << r
	}
	return b.bytestr()
}

fn decode(key string, depth int) ([]u8, [][]u8) {
	mut hall := []u8{}
	for i in 0 .. 11 {
		hall << u8(key[i])
	}
	mut rooms := [][]u8{}
	mut p := 11
	for _ in 0 .. 4 {
		mut rr := []u8{}
		for _ in 0 .. depth {
			rr << u8(key[p])
			p += 1
		}
		rooms << rr
	}
	return hall, rooms
}

fn room_settled(rooms [][]u8, ri int) bool {
	// room is completely correct (only its own type, including empty slots)
	for slot in 0 .. rooms[ri].len {
		if rooms[ri][slot] != 0 && rooms[ri][slot] != want[ri] {
			return false
		}
	}
	return true
}

fn room_free_count(rooms [][]u8, ri int) int {
	// number of slots already occupied by the matching type (from bottom)
	mut n := 0
	for slot := rooms[ri].len - 1; slot >= 0; slot-- {
		if rooms[ri][slot] == want[ri] {
			n += 1
		} else {
			break
		}
	}
	return n
}

fn clone_rooms(rooms [][]u8) [][]u8 {
	mut out := [][]u8{}
	for r in rooms {
		out << r.clone()
	}
	return out
}

struct Node {
	c i64
	k string
}

fn solve(path string) i64 {
	lines := utils.get_input_from_file(path)
	mut rows := []string{}
	for line in lines {
		if line.contains('A') || line.contains('B') || line.contains('C') || line.contains('D') {
			rows << line
		}
	}
	depth := rows.len
	// letters are at raw columns 3,5,7,9 of each letter row
	mut rooms := [][]u8{}
	for _ in 0 .. 4 {
		rooms << []u8{}
	}
	for line in rows {
		for ri, col in [3, 5, 7, 9] {
			rooms[ri] << u8(line[col])
		}
	}
	mut hall0 := []u8{}
	for _ in 0 .. 11 {
		hall0 << u8(46) // '.'
	}
	start := State{
		hall: hall0
		rooms: rooms
	}
	start_key := state_str(start)
	// build goal dynamically for depth
	mut gb := []u8{}
	for _ in 0 .. 11 {
		gb << u8(46)
	}
	for ri in 0 .. 4 {
		for _ in 0 .. depth {
			gb << want[ri]
		}
	}
	goal := gb.bytestr()
	mut dist := map[string]i64{}
	dist[start_key] = 0
	mut heap := []Node{}
	heap << Node{0, start_key}
	for heap.len > 0 {
		mut mi := 0
		for i in 1 .. heap.len {
			if heap[i].c < heap[mi].c {
				mi = i
			}
		}
		cur := heap[mi]
		heap.delete(mi)
		best := dist[cur.k] or { i64(0x7fffffffffffffff) }
		if cur.c > best {
			continue
		}
		if cur.k == goal {
			return cur.c
		}
		hall, rcur := decode(cur.k, depth)
		// expand: room -> destination room / hallway
		for ri in 0 .. 4 {
			if room_settled(rcur, ri) {
				continue
			}
			// topmost occupied slot
			mut top := -1
			for slot in 0 .. depth {
				if rcur[ri][slot] != 0 {
					top = slot
					break
				}
			}
			if top == -1 {
				continue
			}
			typ := rcur[ri][top]
			dr := doors[ri]
			// option 1: directly to destination room
			dst := room_idx(typ)
			if dst != ri && path_clear(hall, dr, doors[dst]) {
				kk := room_free_count(rcur, dst)
				if kk < depth {
					// destination must hold only matching pods
					mut okdst := true
					for slot in 0 .. depth {
						if rcur[dst][slot] != 0 && rcur[dst][slot] != want[dst] {
							okdst = false
							break
						}
					}
					if okdst {
						place := depth - kk - 1
						nc := cur.c + pod_cost(typ) * (i64(top + 1) + i64(abs(dr - doors[dst])) + i64(depth - kk))
						mut nr := clone_rooms(rcur)
						nr[ri][top] = 0
						nr[dst][place] = typ
						ns := state_str(State{ hall: hall.clone(), rooms: nr })
						if nc < (dist[ns] or { i64(0x7fffffffffffffff) }) {
							dist[ns] = nc
							heap << Node{nc, ns}
						}
					}
				}
			}
			// option 2: to hallway (not in front of doors)
			for h in 0 .. 11 {
				if h == 2 || h == 4 || h == 6 || h == 8 {
					continue
				}
				if hall[h] != u8(46) {
					continue
				}
				if !path_clear(hall, dr, h) {
					continue
				}
				nc := cur.c + pod_cost(typ) * (i64(top + 1) + i64(abs(dr - h)))
				mut nr := clone_rooms(rcur)
				nr[ri][top] = 0
				mut nh := hall.clone()
				nh[h] = typ
				ns := state_str(State{ hall: nh, rooms: nr })
				if nc < (dist[ns] or { i64(0x7fffffffffffffff) }) {
					dist[ns] = nc
					heap << Node{nc, ns}
				}
			}
		}
		// expand: hallway -> destination room
		for h in 0 .. 11 {
			if hall[h] == u8(46) {
				continue
			}
			typ := hall[h]
			dst := room_idx(typ)
			// room must hold only matching pods
			mut okdst := true
			for slot in 0 .. depth {
				if rcur[dst][slot] != 0 && rcur[dst][slot] != want[dst] {
					okdst = false
					break
				}
			}
			if !okdst {
				continue
			}
			dr := doors[dst]
			if !path_clear(hall, h, dr) {
				continue
			}
			kk := room_free_count(rcur, dst)
			place := depth - kk - 1
			nc := cur.c + pod_cost(typ) * (i64(abs(dr - h)) + i64(depth - kk))
			mut nr := clone_rooms(rcur)
			nr[dst][place] = typ
			mut nh := hall.clone()
			nh[h] = u8(46)
			ns := state_str(State{ hall: nh, rooms: nr })
			if nc < (dist[ns] or { i64(0x7fffffffffffffff) }) {
				dist[ns] = nc
				heap << Node{nc, ns}
			}
		}
	}
	return i64(-1)
}

pub fn min_energy(path string) i64 {
	return solve(path)
}
