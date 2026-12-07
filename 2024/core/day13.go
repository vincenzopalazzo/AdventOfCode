package core

import (
	"fmt"
	"regexp"
	"strings"
)

// SolveDay13ProblemOne - Day 13 of the Advent of Code 2024
//
// Solve each claw machine's linear system and sum the token cost (3 per
// A press, 1 per B press) of the machines that can be won.
//
// See the problem: https://adventofcode.com/2024/day/13
func SolveDay13ProblemOne(rawInput string) (*string, error) {
	return day13Solve(rawInput, 0, true)
}

// SolveDay13ProblemTwo - Part Two of the Day 13 problem
//
// Same as part one, but the prize coordinates are each offset by
// 10000000000000 and there is no limit on presses.
func SolveDay13ProblemTwo(rawInput string) (*string, error) {
	return day13Solve(rawInput, 10000000000000, false)
}

func day13Solve(rawInput string, offset int64, limit bool) (*string, error) {
	re := regexp.MustCompile(`X[+=](\d+)[^Y]*Y[+=](\d+)`)
	prizeRe := regexp.MustCompile(`X=(\d+)[^Y]*Y=(\d+)`)
	var tokens int64
	for _, block := range strings.Split(strings.TrimRight(rawInput, "\n"), "\n\n") {
		mLines := strings.Split(block, "\n")
		var btns []int64
		for _, line := range mLines {
			m := re.FindStringSubmatch(line)
			if m == nil {
				m = prizeRe.FindStringSubmatch(line)
			}
			if m == nil {
				continue
			}
			var x, y int64
			fmt.Sscanf(m[1], "%d", &x)
			fmt.Sscanf(m[2], "%d", &y)
			btns = append(btns, x, y)
		}
		if len(btns) != 6 {
			return nil, fmt.Errorf("expected 6 numbers per machine, got %d", len(btns))
		}
		ax, ay, bx, by, px, py := btns[0], btns[1], btns[2], btns[3], btns[4]+offset, btns[5]+offset
		det := ax*by - bx*ay
		if det == 0 {
			continue
		}
		numA := px*by - bx*py
		numB := ax*py - px*ay
		if numA%det != 0 || numB%det != 0 {
			continue
		}
		a := numA / det
		b := numB / det
		if a < 0 || b < 0 {
			continue
		}
		if limit && (a > 100 || b > 100) {
			continue
		}
		tokens += 3*a + b
	}
	result := fmt.Sprintf("%d", tokens)
	return &result, nil
}
