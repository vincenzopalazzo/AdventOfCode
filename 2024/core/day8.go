package core

import (
	"fmt"
	"strings"
)

// SolveDay8ProblemOne - Day 8 of the Advent of Code 2024
//
// Count the unique in-bounds locations that contain an antinode, where an
// antinode occurs when one antenna of a given frequency is twice as far
// away from the other as the other antenna is from the point.
//
// See the problem: https://adventofcode.com/2024/day/8
func SolveDay8ProblemOne(rawInput string) (*string, error) {
	grid := strings.Split(strings.TrimRight(rawInput, "\n"), "\n")
	byFreq := map[byte][][2]int{}
	for r, row := range grid {
		for c := 0; c < len(row); c++ {
			ch := row[c]
			if ch == '.' {
				continue
			}
			byFreq[ch] = append(byFreq[ch], [2]int{r, c})
		}
	}
	inodes := map[[2]int]bool{}
	inBounds := func(r, c int) bool {
		return r >= 0 && r < len(grid) && c >= 0 && c < len(grid[r])
	}
	for _, antennas := range byFreq {
		for i := 0; i < len(antennas); i++ {
			for j := i + 1; j < len(antennas); j++ {
				a, b := antennas[i], antennas[j]
				dr, dc := b[0]-a[0], b[1]-a[1]
				p1, p2 := [2]int{a[0] - dr, a[1] - dc}, [2]int{b[0] + dr, b[1] + dc}
				if inBounds(p1[0], p1[1]) {
					inodes[p1] = true
				}
				if inBounds(p2[0], p2[1]) {
					inodes[p2] = true
				}
			}
		}
	}
	result := fmt.Sprintf("%d", len(inodes))
	return &result, nil
}

// SolveDay8ProblemTwo - Part Two of the Day 8 problem
//
// Count the unique in-bounds locations that contain an antinode when the
// antennas resonate with harmonics: every point in line with two antennas
// of the same frequency is an antinode, including the antennas themselves.
func SolveDay8ProblemTwo(rawInput string) (*string, error) {
	grid := strings.Split(strings.TrimRight(rawInput, "\n"), "\n")
	byFreq := map[byte][][2]int{}
	for r, row := range grid {
		for c := 0; c < len(row); c++ {
			ch := row[c]
			if ch == '.' {
				continue
			}
			byFreq[ch] = append(byFreq[ch], [2]int{r, c})
		}
	}
	inodes := map[[2]int]bool{}
	inBounds := func(r, c int) bool {
		return r >= 0 && r < len(grid) && c >= 0 && c < len(grid[r])
	}
	for _, antennas := range byFreq {
		for i := 0; i < len(antennas); i++ {
			for j := i + 1; j < len(antennas); j++ {
				a, b := antennas[i], antennas[j]
				dr, dc := b[0]-a[0], b[1]-a[1]
				// Walk backward from a.
				for r, c := a[0], a[1]; inBounds(r, c); r, c = r-dr, c-dc {
					inodes[[2]int{r, c}] = true
				}
				// Walk forward from b.
				for r, c := b[0], b[1]; inBounds(r, c); r, c = r+dr, c+dc {
					inodes[[2]int{r, c}] = true
				}
			}
		}
	}
	result := fmt.Sprintf("%d", len(inodes))
	return &result, nil
}
