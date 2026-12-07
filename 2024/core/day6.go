package core

import (
	"fmt"
	"strings"
)

// SolveDay6ProblemOne - Day 6 of the Advent of Code 2024
//
// Predict the guard's patrol path on the map and count the distinct
// positions visited (including the starting position) before she leaves
// the mapped area.
//
// See the problem: https://adventofcode.com/2024/day/6
func SolveDay6ProblemOne(rawInput string) (*string, error) {
	grid := strings.Split(strings.TrimRight(rawInput, "\n"), "\n")
	r, c, dir := findGuard(grid)

	visited := map[[2]int]bool{}
	for {
		if r < 0 || r >= len(grid) || c < 0 || c >= len(grid[r]) {
			break
		}
		visited[[2]int{r, c}] = true
		dr, dc := guardDeltas[dir][0], guardDeltas[dir][1]
		nr, nc := r+dr, c+dc
		if nr >= 0 && nr < len(grid) && nc >= 0 && nc < len(grid[nr]) && grid[nr][nc] == '#' {
			dir = (dir + 1) % 4
			continue
		}
		r, c = nr, nc
	}

	result := fmt.Sprintf("%d", len(visited))
	return &result, nil
}

// SolveDay6ProblemTwo - Part Two of the Day 6 problem
//
// Find how many positions could hold a single additional obstacle so that
// the guard gets stuck in a loop, and never leaves the mapped area.
func SolveDay6ProblemTwo(rawInput string) (*string, error) {
	grid := strings.Split(strings.TrimRight(rawInput, "\n"), "\n")
	r, c, dir := findGuard(grid)

	startR, startC := r, c
	candidate := map[[2]int]bool{}

	// First walk the patrol and remember every step position (excluding the start).
	cr, cc := r, c
	ddir := dir
	for {
		if cr < 0 || cr >= len(grid) || cc < 0 || cc >= len(grid[cr]) {
			break
		}
		dr, dc := guardDeltas[ddir][0], guardDeltas[ddir][1]
		nr, nc := cr+dr, cc+dc
		if nr >= 0 && nr < len(grid) && nc >= 0 && nc < len(grid[nr]) && grid[nr][nc] == '#' {
			ddir = (ddir + 1) % 4
			continue
		}
		if nr < 0 || nr >= len(grid) || nc < 0 || nc >= len(grid[cr]) {
			// Steps leading off the map are not valid obstacle positions.
			break
		}
		candidate[[2]int{nr, nc}] = true
		cr, cc = nr, nc
	}
	delete(candidate, [2]int{startR, startC})

	count := 0
	for pos := range candidate {
		if causesLoop(grid, startR, startC, dir, pos[0], pos[1]) {
			count++
		}
	}

	result := fmt.Sprintf("%d", count)
	return &result, nil
}

func findGuard(grid []string) (int, int, int) {
	for r, row := range grid {
		for c, cell := range row {
			switch cell {
			case '^':
				return r, c, 0
			case '>':
				return r, c, 1
			case 'v':
				return r, c, 2
			case '<':
				return r, c, 3
			}
		}
	}
	panic("no guard found in the map")
}

func causesLoop(grid []string, r, c, dir, obsR, obsC int) bool {
	// (position, direction) pairs seen; a repeat means the guard loops forever.
	seen := map[[3]int]bool{}
	for {
		if r < 0 || r >= len(grid) || c < 0 || c >= len(grid[r]) {
			return false
		}
		key := [3]int{r, c, dir}
		if seen[key] {
			return true
		}
		seen[key] = true

		dr, dc := guardDeltas[dir][0], guardDeltas[dir][1]
		nr, nc := r+dr, c+dc
		if nr >= 0 && nr < len(grid) && nc >= 0 && nc < len(grid[nr]) && ((nr == obsR && nc == obsC) || grid[nr][nc] == '#') {
			dir = (dir + 1) % 4
			continue
		}
		r, c = nr, nc
	}
}

// Directions ordered clockwise starting from up: up, right, down, left.
var guardDeltas = [][2]int{{-1, 0}, {0, 1}, {1, 0}, {0, -1}}
