package core

import (
	"fmt"
	"strings"
)

// SolveDay19ProblemOne - Day 19 of the Advent of Code 2024
//
// Count how many towel designs can be stitched from the available
// stripe-towel patterns.
//
// See the problem: https://adventofcode.com/2024/day/19
func SolveDay19ProblemOne(rawInput string) (*string, error) {
	patterns, designs := parseDay19(rawInput)
	count := 0
	for _, d := range designs {
		if day19Ways(d, patterns) > 0 {
			count++
		}
	}
	ans := fmt.Sprint(count)
	return &ans, nil
}

// SolveDay19ProblemTwo - Day 19 of the Advent of Code 2024
//
// Sum over all designs of the number of distinct ways they can be
// formed from the available patterns.
//
// See the problem: https://adventofcode.com/2024/day/19
func SolveDay19ProblemTwo(rawInput string) (*string, error) {
	patterns, designs := parseDay19(rawInput)
	var total uint64
	for _, d := range designs {
		total += day19Ways(d, patterns)
	}
	ans := fmt.Sprint(total)
	return &ans, nil
}

func parseDay19(raw string) (patterns []string, designs []string) {
	blocks := strings.Split(strings.ReplaceAll(raw, "\r\n", "\n"), "\n\n")
	patternLine := strings.TrimSpace(blocks[0])
	for _, p := range strings.Split(patternLine, ",") {
		p = strings.TrimSpace(p)
		if p != "" {
			patterns = append(patterns, p)
		}
	}
	if len(blocks) > 1 {
		for _, ln := range strings.Split(blocks[1], "\n") {
			ln = strings.TrimSpace(ln)
			if ln != "" {
				designs = append(designs, ln)
			}
		}
	}
	return patterns, designs
}

func day19Ways(design string, patterns []string) uint64 {
	memo := map[string]uint64{}
	var ways func(string) uint64
	ways = func(rest string) uint64 {
		if rest == "" {
			return 1
		}
		if v, ok := memo[rest]; ok {
			return v
		}
		var sum uint64
		for _, p := range patterns {
			if strings.HasPrefix(rest, p) {
				sum += ways(rest[len(p):])
			}
		}
		memo[rest] = sum
		return sum
	}
	return ways(design)
}
