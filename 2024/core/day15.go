package core

import (
	"fmt"
	"strings"
)

// SolveDay15ProblemOne - Day 15 of the Advent of Code 2024
//
// Simulate the warehouse robot pushing boxes and compute the sum of the
// GPS coordinates (100*row + col) of every box.
//
// See the problem: https://adventofcode.com/2024/day/15
func SolveDay15ProblemOne(rawInput string) (*string, error) {
	mapStr, moves := day15Split(rawInput)
	rows := strings.Split(mapStr, "\n")
	grid := make([][]byte, len(rows))
	for i, r := range rows {
		grid[i] = []byte(r)
	}
	rr, rc := -1, -1
	for r := range grid {
		for c := range grid[r] {
			if grid[r][c] == '@' {
				rr, rc = r, c
			}
		}
	}
	dirs := map[byte][2]int{'^': {-1, 0}, 'v': {1, 0}, '<': {0, -1}, '>': {0, 1}}
	for i := 0; i < len(moves); i++ {
		d := dirs[moves[i]]
		nr, nc := rr+d[0], rc+d[1]
		switch grid[nr][nc] {
		case '#':
			continue
		case '.':
			grid[rr][rc], grid[nr][nc] = '.', '@'
			rr, rc = nr, nc
		case 'O':
			// Find the end of the box chain.
			lr, lc := nr, nc
			for grid[lr][lc] == 'O' {
				lr, lc = lr+d[0], lc+d[1]
			}
			if grid[lr][lc] != '.' {
				continue
			}
			grid[lr][lc] = 'O'
			grid[nr][nc] = '@'
			grid[rr][rc] = '.'
			rr, rc = nr, nc
		}
	}
	sum := 0
	for r := range grid {
		for c := range grid[r] {
			if grid[r][c] == 'O' {
				sum += 100*r + c
			}
		}
	}
	result := fmt.Sprintf("%d", sum)
	return &result, nil
}

// SolveDay15ProblemTwo - Part Two of the Day 15 problem
//
// The warehouse is twice as wide: # -> ##, O -> [], . -> .., @ -> @.
// Compute the sum of GPS coordinates of the left half of each box.
func SolveDay15ProblemTwo(rawInput string) (*string, error) {
	mapStr, moves := day15Split(rawInput)
	rows := strings.Split(mapStr, "\n")
	grid := make([][]byte, len(rows))
	rr, rc := -1, -1
	for i, r := range rows {
		var sb strings.Builder
		for j := 0; j < len(r); j++ {
			switch r[j] {
			case '#':
				sb.WriteString("##")
			case 'O':
				sb.WriteString("[]")
			case '.':
				sb.WriteString("..")
			case '@':
				sb.WriteString("@.")
			}
		}
		grid[i] = []byte(sb.String())
		for j := 0; j < len(grid[i]); j++ {
			if grid[i][j] == '@' {
				rr, rc = i, j
			}
		}
	}
	dirs := map[byte][2]int{'^': {-1, 0}, 'v': {1, 0}, '<': {0, -1}, '>': {0, 1}}
	for i := 0; i < len(moves); i++ {
		d := dirs[moves[i]]
		rr, rc = day15PushWide(grid, rr, rc, d)
	}
	sum := 0
	for r := range grid {
		for c := range grid[r] {
			if grid[r][c] == '[' {
				sum += 100*r + c
			}
		}
	}
	result := fmt.Sprintf("%d", sum)
	return &result, nil
}

// day15PushWide applies one attempted move of the robot. It returns the
// robot's new coordinates (unchanged if the move is blocked).
func day15PushWide(grid [][]byte, rr, rc int, d [2]int) (int, int) {
	nr, nc := rr+d[0], rc+d[1]
	switch grid[nr][nc] {
	case '#':
		return rr, rc
	case '.':
		grid[rr][rc], grid[nr][nc] = '.', '@'
		return nr, nc
	}
	// A box occupies two cells: '[' and ']'.
	startBox := [2]int{}
	switch grid[nr][nc] {
	case '[':
		startBox = [2]int{nr, nc}
	case ']':
		startBox = [2]int{nr, nc - 1}
	}
	if d[0] != 0 {
		// Vertical push: BFS the set of boxes affected, then move them.
		boxes := map[[2]int]bool{startBox: true}
		queue := [][2]int{startBox}
		for len(queue) > 0 {
			b := queue[0]
			queue = queue[1:]
			tr := b[0] + d[0]
			for _, cc := range []int{b[1], b[1] + 1} {
				c := grid[tr][cc]
				var ob [2]int
				switch c {
				case '[':
					ob = [2]int{tr, cc}
				case ']':
					ob = [2]int{tr, cc - 1}
				default:
					continue
				}
				if !boxes[ob] {
					boxes[ob] = true
					queue = append(queue, ob)
				}
			}
		}
		// Check every cell the boxes would move into is free.
		for b := range boxes {
			tr := b[0] + d[0]
			for _, cc := range []int{b[1], b[1] + 1} {
				if grid[tr][cc] == '#' {
					return rr, rc
				}
				if grid[tr][cc] == '[' || grid[tr][cc] == ']' {
					var ob [2]int
					if grid[tr][cc] == '[' {
						ob = [2]int{tr, cc}
					} else {
						ob = [2]int{tr, cc - 1}
					}
					if !boxes[ob] {
						return rr, rc
					}
				}
			}
		}
		// Clear all moving boxes first, then write them at new positions.
		for b := range boxes {
			grid[b[0]][b[1]], grid[b[0]][b[1]+1] = '.', '.'
		}
		for b := range boxes {
			grid[b[0]+d[0]][b[1]], grid[b[0]+d[0]][b[1]+1] = '[', ']'
		}
		grid[rr][rc] = '.'
		grid[nr][nc] = '@'
		return nr, nc
	}
	// Horizontal push: find chain end like part one.
	nlr, nc2 := nr, nc
	for grid[nlr][nc2] == '[' || grid[nlr][nc2] == ']' {
		nlr, nc2 = nlr+d[0], nc2+d[1]
	}
	if grid[nlr][nc2] != '.' {
		return rr, rc
	}
	// Shift cells from the far end backwards.
	if d[1] == 1 {
		for c := nc2; c > rc; c-- {
			grid[nr][c] = grid[nr][c-1]
		}
	} else {
		for c := nc2; c < rc; c++ {
			grid[nr][c] = grid[nr][c+1]
		}
	}
	grid[rr][rc] = '.'
	grid[nr][nc] = '@'
	return nr, nc
}

func day15Split(rawInput string) (string, string) {
	parts := strings.SplitN(strings.TrimRight(rawInput, "\n"), "\n\n", 2)
	moves := strings.Join(strings.Fields(parts[1]), "")
	return parts[0], moves
}
