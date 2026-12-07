package core

import (
	"fmt"
	"strings"
)

// SolveDay10ProblemOne - Day 10 of the Advent of Code 2024
//
// Count the sum of the scores of all trailheads. A trailhead's score is
// the number of distinct height-9 positions reachable from it by hiking
// trails that increase by exactly 1 at every step.
//
// See the problem: https://adventofcode.com/2024/day/10
func SolveDay10ProblemOne(rawInput string) (*string, error) {
	grid := strings.Split(strings.TrimRight(rawInput, "\n"), "\n")
	score := 0
	for r, row := range grid {
		for c := 0; c < len(row); c++ {
			if grid[r][c] != '0' {
				continue
			}
			reachable := map[[2]int]bool{}
			var walk func(r, c int)
			walk = func(r, c int) {
				h := grid[r][c]
				if h == '9' {
					reachable[[2]int{r, c}] = true
					return
				}
				for _, d := range [][2]int{{-1, 0}, {1, 0}, {0, -1}, {0, 1}} {
					nr, nc := r+d[0], c+d[1]
					if nr >= 0 && nr < len(grid) && nc >= 0 && nc < len(grid[nr]) && grid[nr][nc] == h+1 {
						walk(nr, nc)
					}
				}
			}
			walk(r, c)
			score += len(reachable)
		}
	}
	result := fmt.Sprintf("%d", score)
	return &result, nil
}

// SolveDay10ProblemTwo - Part Two of the Day 10 problem
//
// A trailhead's rating is the total number of distinct hiking trails from
// it to height 9. Sum the ratings of all trailheads.
func SolveDay10ProblemTwo(rawInput string) (*string, error) {
	grid := strings.Split(strings.TrimRight(rawInput, "\n"), "\n")
	memo := map[[2]int]int{}
	var trails func(r, c int) int
	trails = func(r, c int) int {
		if grid[r][c] == '9' {
			return 1
		}
		key := [2]int{r, c}
		if v, ok := memo[key]; ok {
			return v
		}
		h := grid[r][c]
		total := 0
		for _, d := range [][2]int{{-1, 0}, {1, 0}, {0, -1}, {0, 1}} {
			nr, nc := r+d[0], c+d[1]
			if nr >= 0 && nr < len(grid) && nc >= 0 && nc < len(grid[nr]) && grid[nr][nc] == h+1 {
				total += trails(nr, nc)
			}
		}
		memo[key] = total
		return total
	}
	rating := 0
	for r, row := range grid {
		for c := 0; c < len(row); c++ {
			if grid[r][c] == '0' {
				rating += trails(r, c)
			}
		}
	}
	result := fmt.Sprintf("%d", rating)
	return &result, nil
}
