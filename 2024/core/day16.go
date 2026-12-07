package core

import (
	"container/heap"
	"fmt"
	"strings"
)

// SolveDay16ProblemOne - Day 16 of the Advent of Code 2024
//
// Dijkstra over (pos, facing) states. Stepping forward costs 1, turning
// 90 degrees costs 1000. The lowest score from S (facing East) to E is
// required.
//
// See the problem: https://adventofcode.com/2024/day/16
func SolveDay16ProblemOne(rawInput string) (*string, error) {
	grid := day16Grid(rawInput)
	ds := day16DijkstraStart(grid)
	best := day16Best(grid, ds)
	ans := fmt.Sprint(best)
	return &ans, nil
}

// SolveDay16ProblemTwo - Day 16 of the Advent of Code 2024
//
// Count the distinct tiles that appear on any least-cost path. States
// that lie on some optimal path satisfy ds[t] + de[t] == best.
//
// See the problem: https://adventofcode.com/2024/day/16
func SolveDay16ProblemTwo(rawInput string) (*string, error) {
	grid := day16Grid(rawInput)
	ds := day16DijkstraStart(grid)
	best := day16Best(grid, ds)
	de := day16DijkstraEnd(grid)
	seen := map[[2]int]bool{}
	for s, d := range ds {
		if d+de[s] == best {
			seen[[2]int{day16Row(s), day16Col(s)}] = true
		}
	}
	ans := fmt.Sprint(len(seen))
	return &ans, nil
}

func day16Grid(rawInput string) [][]byte {
	rows := strings.Split(strings.TrimRight(rawInput, "\n"), "\n")
	grid := make([][]byte, len(rows))
	for i, r := range rows {
		grid[i] = []byte(r)
	}
	return grid
}

// state encodes (row, col, dir). dirs: 0=East, 1=South, 2=West, 3=North.
func day16State(r, c, d int) int {
	return (r<<9 | c) << 2 | d
}
func day16Row(s int) int  { return s >> 11 }
func day16Col(s int) int  { return (s >> 2) & 0x1ff }
func day16Dir(s int) int  { return s & 3 }

var day16Dirs = [4][2]int{{0, 1}, {1, 0}, {0, -1}, {-1, 0}}

type day16Item struct{ pri, s int }
type day16PQ []day16Item

func (p day16PQ) Len() int            { return len(p) }
func (p day16PQ) Less(i, j int) bool  { return p[i].pri < p[j].pri }
func (p day16PQ) Swap(i, j int)       { p[i], p[j] = p[j], p[i] }
func (p *day16PQ) Push(x interface{}) { *p = append(*p, x.(day16Item)) }
func (p *day16PQ) Pop() interface{} {
	old := *p
	n := len(old)
	it := old[n-1]
	*p = old[:n-1]
	return it
}

func day16StartEnd(grid [][]byte) (sr, sc, er, ec int) {
	for r := range grid {
		for c := range grid[r] {
			switch grid[r][c] {
			case 'S':
				sr, sc = r, c
			case 'E':
				er, ec = r, c
			}
		}
	}
	return
}

func day16DijkstraStart(grid [][]byte) map[int]int {
	sr, sc, _, _ := day16StartEnd(grid)
	dist := map[int]int{}
	dir := 0 // East, per the puzzle
	s := day16State(sr, sc, dir)
	dist[s] = 0
	pq := &day16PQ{{0, s}}
	heap.Init(pq)
	for pq.Len() > 0 {
		cur := heap.Pop(pq).(day16Item)
		if cur.pri > dist[cur.s] {
			continue
		}
		r, c, d := day16Row(cur.s), day16Col(cur.s), day16Dir(cur.s)
		// Forward
		nr, nc := r+day16Dirs[d][0], c+day16Dirs[d][1]
		if nr >= 0 && nr < len(grid) && nc >= 0 && nc < len(grid[0]) && grid[nr][nc] != '#' {
			ns := day16State(nr, nc, d)
			nd := cur.pri + 1
			if old, ok := dist[ns]; !ok || nd < old {
				dist[ns] = nd
				heap.Push(pq, day16Item{nd, ns})
			}
		}
		// Turns
		for _, td := range []int{(d + 1) & 3, (d + 3) & 3} {
			ns := day16State(r, c, td)
			nd := cur.pri + 1000
			if old, ok := dist[ns]; !ok || nd < old {
				dist[ns] = nd
				heap.Push(pq, day16Item{nd, ns})
			}
		}
	}
	return dist
}

func day16DijkstraEnd(grid [][]byte) map[int]int {
	_, _, er, ec := day16StartEnd(grid)
	dist := map[int]int{}
	for d := 0; d < 4; d++ {
		s := day16State(er, ec, d)
		dist[s] = 0
	}
	pq := &day16PQ{}
	for d := 0; d < 4; d++ {
		s := day16State(er, ec, d)
		pq.Push(day16Item{0, s})
	}
	heap.Init(pq)
	for pq.Len() > 0 {
		cur := heap.Pop(pq).(day16Item)
		if cur.pri > dist[cur.s] {
			continue
		}
		r, c, d := day16Row(cur.s), day16Col(cur.s), day16Dir(cur.s)
		// Reverse of forward: the previous tile (one cell back, same facing).
		pr, pc := r-day16Dirs[d][0], c-day16Dirs[d][1]
		if pr >= 0 && pr < len(grid) && pc >= 0 && pc < len(grid[0]) && grid[pr][pc] != '#' {
			ns := day16State(pr, pc, d)
			nd := cur.pri + 1
			if old, ok := dist[ns]; !ok || nd < old {
				dist[ns] = nd
				heap.Push(pq, day16Item{nd, ns})
			}
		}
		// Reverse of a turn: same tile, the two rotated facings.
		for _, td := range []int{(d + 1) & 3, (d + 3) & 3} {
			ns := day16State(r, c, td)
			nd := cur.pri + 1000
			if old, ok := dist[ns]; !ok || nd < old {
				dist[ns] = nd
				heap.Push(pq, day16Item{nd, ns})
			}
		}
	}
	return dist
}

func day16Best(grid [][]byte, ds map[int]int) int {
	_, _, er, ec := day16StartEnd(grid)
	best := -1
	for d := 0; d < 4; d++ {
		if v, ok := ds[day16State(er, ec, d)]; ok {
			if best == -1 || v < best {
				best = v
			}
		}
	}
	return best
}
