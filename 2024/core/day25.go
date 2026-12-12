package core

import (
	"fmt"
	"strings"
)

// SolveDay25ProblemOne - Day 25 of the Advent of Code 2024
//
// Parse lock/key schematics (locks: top row all '#', keys: bottom row all
// '#'), convert each to column heights (count of '#' minus 1 per column),
// and count unique lock/key pairs whose column heights add up to at most 5.
//
// See the problem: https://adventofcode.com/2024/day/25
func SolveDay25ProblemOne(rawInput string) (*string, error) {
	schematics := strings.Split(strings.TrimSpace(rawInput), "\n\n")
	locks := [][]int{}
	keys := [][]int{}
	for _, s := range schematics {
		lines := strings.Split(strings.TrimSpace(s), "\n")
		if len(lines) != 7 {
			return nil, fmt.Errorf("expected 7 rows per schematic, got %d", len(lines))
		}
		heights := make([]int, 0, len(lines[0]))
		for col := 0; col < len(lines[0]); col++ {
			h := 0
			for row := range lines {
				if col < len(lines[row]) && lines[row][col] == '#' {
					h++
				}
			}
			heights = append(heights, h-1)
		}
		if strings.Count(lines[0], "#") == len(lines[0]) {
			locks = append(locks, heights)
		} else {
			keys = append(keys, heights)
		}
	}
	count := 0
	for _, lock := range locks {
		for _, key := range keys {
			fits := true
			for i := range lock {
				if lock[i]+key[i] > 5 {
					fits = false
					break
				}
			}
			if fits {
				count++
			}
		}
	}
	ans := fmt.Sprint(count)
	return &ans, nil
}
