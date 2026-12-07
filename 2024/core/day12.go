package core

import (
	"fmt"
	"strings"
)

// SolveDay12ProblemOne - Day 12 of the Advent of Code 2024
//
// Compute the total price of fencing every region on the map, where each
// region's price is its area multiplied by its perimeter.
//
// See the problem: https://adventofcode.com/2024/day/12
func SolveDay12ProblemOne(rawInput string) (*string, error) {
	grid := strings.Split(strings.TrimRight(rawInput, "\n"), "\n")
	seen := make([][]bool, len(grid))
	for i := range seen {
		seen[i] = make([]bool, len(grid[i]))
	}
	total := 0
	for r, row := range grid {
		for c := 0; c < len(row); c++ {
			if seen[r][c] {
				continue
			}
			ch := grid[r][c]
			cells := [][2]int{{r, c}}
			seen[r][c] = true
			for i := 0; i < len(cells); i++ {
				cur := cells[i]
				for _, d := range [][2]int{{-1, 0}, {1, 0}, {0, -1}, {0, 1}} {
					nr, nc := cur[0]+d[0], cur[1]+d[1]
					if nr >= 0 && nr < len(grid) && nc >= 0 && nc < len(grid[nr]) && grid[nr][nc] == ch && !seen[nr][nc] {
						seen[nr][nc] = true
						cells = append(cells, [2]int{nr, nc})
					}
				}
			}
			perimeter := 0
			for _, cell := range cells {
				for _, d := range [][2]int{{-1, 0}, {1, 0}, {0, -1}, {0, 1}} {
					nr, nc := cell[0]+d[0], cell[1]+d[1]
					if nr < 0 || nr >= len(grid) || nc < 0 || nc >= len(grid[nr]) || grid[nr][nc] != ch {
						perimeter++
					}
				}
			}
			total += len(cells) * perimeter
		}
	}
	result := fmt.Sprintf("%d", total)
	return &result, nil
}

// SolveDay12ProblemTwo - Part Two of the Day 12 problem
//
// Compute the total price of fencing every region using the number of
// straight sides instead of the perimeter: each contiguous run of
// boundary edges facing the same direction counts as one side.
func SolveDay12ProblemTwo(rawInput string) (*string, error) {
	grid := strings.Split(strings.TrimRight(rawInput, "\n"), "\n")
	seen := make([][]bool, len(grid))
	for i := range seen {
		seen[i] = make([]bool, len(grid[i]))
	}
	total := 0
	for r, row := range grid {
		for c := 0; c < len(row); c++ {
			if seen[r][c] {
				continue
			}
			ch := grid[r][c]
			cells := [][2]int{{r, c}}
			seen[r][c] = true
			inside := map[[2]int]bool{}
			for i := 0; i < len(cells); i++ {
				cur := cells[i]
				inside[cur] = true
				for _, d := range [][2]int{{-1, 0}, {1, 0}, {0, -1}, {0, 1}} {
					nr, nc := cur[0]+d[0], cur[1]+d[1]
					if nr >= 0 && nr < len(grid) && nc >= 0 && nc < len(grid[nr]) && grid[nr][nc] == ch && !seen[nr][nc] {
						seen[nr][nc] = true
						cells = append(cells, [2]int{nr, nc})
					}
				}
			}
			// Horizontal boundary edges, keyed by line and orientation.
			hLines := map[string][]int{}
			vLines := map[string][]int{}
			for _, cell := range cells {
				cr, cc := cell[0], cell[1]
				if cr == 0 || grid[cr-1][cc] != ch {
					k := fmt.Sprintf("%d,n", cr)
					hLines[k] = append(hLines[k], cc)
				}
				if cr == len(grid)-1 || grid[cr+1][cc] != ch {
					k := fmt.Sprintf("%d,s", cr+1)
					hLines[k] = append(hLines[k], cc)
				}
				if cc == 0 || grid[cr][cc-1] != ch {
					k := fmt.Sprintf("%d,w", cc)
					vLines[k] = append(vLines[k], cr)
				}
				if cc == len(grid[cr])-1 || grid[cr][cc+1] != ch {
					k := fmt.Sprintf("%d,e", cc+1)
					vLines[k] = append(vLines[k], cr)
				}
			}
			countRuns := func(indices []int) int {
				if len(indices) == 0 {
					return 0
				}
				sortInts(indices)
				 runs := 1
				for i := 1; i < len(indices); i++ {
					if indices[i] != indices[i-1]+1 {
						runs++
					}
				}
				return runs
			}
			sides := 0
			for _, xs := range hLines {
				sides += countRuns(xs)
			}
			for _, ys := range vLines {
				sides += countRuns(ys)
			}
			total += len(cells) * sides
		}
	}
	result := fmt.Sprintf("%d", total)
	return &result, nil
}

func sortInts(xs []int) {
	for i := 1; i < len(xs); i++ {
		for j := i; j > 0 && xs[j] < xs[j-1]; j-- {
			xs[j], xs[j-1] = xs[j-1], xs[j]
		}
	}
}
