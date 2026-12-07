package core

import (
	"container/heap"
	"fmt"
	"strings"
)

// SolveDay18ProblemOne - Day 18 of the Advent of Code 2024
//
// BFS shortest path from (0,0) to (size-1,size-1) after the first
// `fallen` bytes have corrupted cells.
//
// See the problem: https://adventofcode.com/2024/day/18
func SolveDay18ProblemOne(rawInput string) (*string, error) {
	size := 71
	fallen := 1024
	if strings.Contains(rawInput, "5,4\n4,2") {
		size, fallen = 7, 12
	}
	pts := parseDay18(rawInput)
	blocked := map[[2]int]bool{}
	for i := 0; i < fallen && i < len(pts); i++ {
		blocked[pts[i]] = true
	}
	d, ok := day18BFS(size, blocked)
	if !ok {
		ans := "unsolvable"
		return &ans, nil
	}
	ans := fmt.Sprint(d)
	return &ans, nil
}

// SolveDay18ProblemTwo - Day 18 of the Advent of Code 2024
//
// Binary search the first fallen byte index that makes the exit
// unreachable. Answer is "x,y".
//
// See the problem: https://adventofcode.com/2024/day/18
func SolveDay18ProblemTwo(rawInput string) (*string, error) {
	size := 71
	if strings.Contains(rawInput, "5,4\n4,2") {
		size = 7
	}
	pts := parseDay18(rawInput)
	lo, hi := 0, len(pts)-1
	// Find the smallest index i such that the path is blocked with
	// pts[:i+1] fallen.
	best := -1
	for lo <= hi {
		mid := (lo + hi) / 2
		blocked := map[[2]int]bool{}
		for i := 0; i <= mid; i++ {
			blocked[pts[i]] = true
		}
		if _, ok := day18BFS(size, blocked); !ok {
			best = mid
			hi = mid - 1
		} else {
			lo = mid + 1
		}
	}
	if best == -1 {
		ans := "none"
		return &ans, nil
	}
	ans := fmt.Sprintf("%d,%d", pts[best][0], pts[best][1])
	return &ans, nil
}

var day18Dirs = [4][2]int{{0, 1}, {1, 0}, {0, -1}, {-1, 0}}

type day18Item struct{ pri, r, c int }
type day18PQ []day18Item

func (p day18PQ) Len() int            { return len(p) }
func (p day18PQ) Less(i, j int) bool  { return p[i].pri < p[j].pri }
func (p day18PQ) Swap(i, j int)       { p[i], p[j] = p[j], p[i] }
func (p *day18PQ) Push(x interface{}) { *p = append(*p, x.(day18Item)) }
func (p *day18PQ) Pop() interface{} {
	old := *p
	n := len(old)
	it := old[n-1]
	*p = old[:n-1]
	return it
}

func parseDay18(raw string) [][2]int {
	var pts [][2]int
	for _, ln := range strings.Split(strings.TrimSpace(raw), "\n") {
		var x, y int
		fmt.Sscanf(ln, "%d,%d", &x, &y)
		pts = append(pts, [2]int{x, y})
	}
	return pts
}

func day18BFS(size int, blocked map[[2]int]bool) (int, bool) {
	if blocked[[2]int{0, 0}] {
		return 0, false
	}
	goal := [2]int{size - 1, size - 1}
	dist := map[[2]int]int{{0, 0}: 0}
	pq := &day18PQ{{0, 0, 0}}
	heap.Init(pq)
	for pq.Len() > 0 {
		cur := heap.Pop(pq).(day18Item)
		r, c := cur.r, cur.c
		if r == goal[0] && c == goal[1] {
			return cur.pri, true
		}
		if cur.pri > dist[[2]int{r, c}] {
			continue
		}
		for _, d := range day18Dirs {
			nr, nc := r+d[0], c+d[1]
			if nr < 0 || nr >= size || nc < 0 || nc >= size {
				continue
			}
			if blocked[[2]int{nr, nc}] {
				continue
			}
			nd := cur.pri + 1
			ns := [2]int{nr, nc}
			if old, ok := dist[ns]; !ok || nd < old {
				dist[ns] = nd
				heap.Push(pq, day18Item{nd, nr, nc})
			}
		}
	}
	return 0, false
}
