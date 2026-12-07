package core

import (
	"fmt"
	"strings"
)

// SolveDay4ProblemOne - Day 4 of the Advent of Code 2024
//
// Count all occurrences of XMAS in the word search grid. Words may be
// horizontal, vertical, diagonal, or written backwards.
//
// See the problem: https://adventofcode.com/2024/day/4
func SolveDay4ProblemOne(rawInput string) (*string, error) {
	grid := makeGrid(rawInput)

	count := 0
	for r := range grid {
		for c := range grid[r] {
			for _, d := range directions {
				if wordAt(grid, r, c, d[0], d[1], "XMAS") {
					count++
				}
			}
		}
	}

	result := fmt.Sprintf("%d", count)
	return &result, nil
}

// SolveDay4ProblemTwo - Part Two of the Day 4 problem
//
// Count all occurrences of an X-MAS: the letter A centered with the four
// diagonal corners spelling MAS in either direction (M-S / S-M).
func SolveDay4ProblemTwo(rawInput string) (*string, error) {
	grid := makeGrid(rawInput)

	count := 0
	for r := 1; r < len(grid)-1; r++ {
		for c := 1; c < len(grid[r])-1; c++ {
			if grid[r][c] != 'A' {
				continue
			}
			d1 := string([]byte{grid[r-1][c-1], grid[r+1][c+1]})
			d2 := string([]byte{grid[r-1][c+1], grid[r+1][c-1]})
			if isMS(d1) && isMS(d2) {
				count++
			}
		}
	}

	result := fmt.Sprintf("%d", count)
	return &result, nil
}

func makeGrid(rawInput string) [][]byte {
	lines := strings.Split(strings.TrimRight(rawInput, "\n"), "\n")
	grid := make([][]byte, len(lines))
	for i, line := range lines {
		grid[i] = []byte(line)
	}
	return grid
}

var directions = [][2]int{{-1, -1}, {-1, 0}, {-1, 1}, {0, -1}, {0, 1}, {1, -1}, {1, 0}, {1, 1}}

func wordAt(grid [][]byte, r, c, dr, dc int, word string) bool {
	for i := 0; i < len(word); i++ {
		rr, cc := r+dr*i, c+dc*i
		if rr < 0 || rr >= len(grid) || cc < 0 || cc >= len(grid[rr]) {
			return false
		}
		if grid[rr][cc] != word[i] {
			return false
		}
	}
	return true
}

func isMS(pair string) bool {
	return pair == "MS" || pair == "SM"
}
