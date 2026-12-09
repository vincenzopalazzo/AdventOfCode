package core

import (
	"fmt"
	"strings"
)

// SolveDay20ProblemOne - Day 20 of the Advent of Code 2024
//
// Race track: count cheats, where a cheat is a distinct pair of
// (start, end) track positions, that the program may take by disabling
// collision for at most 2 picoseconds. A cheat saves
//
//	distAlongPath(start, end) - manhattan(start, end)
//
// picoseconds. Count the cheats that save at least 100 picoseconds.
//
// See the problem: https://adventofcode.com/2024/day/20
func SolveDay20ProblemOne(rawInput string) (*string, error) {
	return solveDay20(rawInput, 2, 100)
}

// SolveDay20ProblemTwo - Day 20 of the Advent of Code 2024
//
// Same as problem one, but a cheat may disable collision for at most
// 20 picoseconds instead of 2.
//
// See the problem: https://adventofcode.com/2024/day/20
func SolveDay20ProblemTwo(rawInput string) (*string, error) {
	return solveDay20(rawInput, 20, 100)
}

func solveDay20(rawInput string, cheatTime, threshold int) (*string, error) {
	grid, start, end, rows, cols := parseDay20(rawInput)
	if start == nil || end == nil {
		return nil, fmt.Errorf("start or end position not found in the map")
	}

	// Distance along the unique track path from S to every track cell.
	dist := map[[2]int]int{}
	type point struct{ r, c int }
	cur := point{start[0], start[1]}
	steps := 0
	for {
		dist[[2]int{cur.r, cur.c}] = steps
		if cur.r == end[0] && cur.c == end[1] {
			break
		}
		found := false
		for _, d := range [][2]int{{-1, 0}, {1, 0}, {0, -1}, {0, 1}} {
			nr, nc := cur.r+d[0], cur.c+d[1]
			if nr < 0 || nr >= rows || nc < 0 || nc >= cols {
				continue
			}
			if grid[nr][nc] == '#' {
				continue
			}
			if _, ok := dist[[2]int{nr, nc}]; ok {
				continue // came from there; the path is unique
			}
			cur = point{nr, nc}
			steps++
			found = true
			break
		}
		if !found {
			return nil, fmt.Errorf("track is broken at (%d, %d)", cur.r, cur.c)
		}
	}

	// For every pair of track cells within cheatTime manhattan distance,
	// saving = dist along path - manhattan distance.
	track := make([][2]int, 0, len(dist))
	for p := range dist {
		track = append(track, p)
	}

	cheats := 0
	for _, a := range track {
		da := dist[a]
		for dr := -cheatTime; dr <= cheatTime; dr++ {
			for dc := -cheatTime; dc <= cheatTime; dc++ {
				m := abs(dr) + abs(dc)
				if m < 1 || m > cheatTime {
					continue
				}
				b := [2]int{a[0] + dr, a[1] + dc}
				db, ok := dist[b]
				if !ok {
					continue
				}
				saving := db - da - m
				if saving >= threshold {
					cheats++
				}
			}
		}
	}

	ans := fmt.Sprint(cheats)
	return &ans, nil
}

func abs(v int) int {
	if v < 0 {
		return -v
	}
	return v
}

func parseDay20(raw string) (grid [][]byte, start, end []int, rows, cols int) {
	lines := strings.Split(strings.ReplaceAll(raw, "\r\n", "\n"), "\n")
	for _, ln := range lines {
		ln = strings.TrimRight(ln, "\n")
		if strings.TrimSpace(ln) == "" {
			continue
		}
		grid = append(grid, []byte(ln))
	}
	rows = len(grid)
	if rows > 0 {
		cols = len(grid[0])
	}
	for r, row := range grid {
		for c, ch := range row {
			switch ch {
			case 'S':
				start = []int{r, c}
			case 'E':
				end = []int{r, c}
			}
		}
	}
	return grid, start, end, rows, cols
}
