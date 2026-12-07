package core

import (
	"fmt"
	"strconv"
	"strings"
)

// SolveDay2ProblemOne - Day 2 of the Advent of Code 2024
//
// The unusual data ("reports") consists of many reports, one report per line.
// Each report is a list of numbers called levels that are separated by spaces.
//
// A report is considered safe if all levels are either all increasing or all
// decreasing, and adjacent levels differ by at least one and at most three.
//
// See the problem: https://adventofcode.com/2024/day/2
func SolveDay2ProblemOne(rawInput string) (*string, error) {
	reports, err := ParsingReportsInput(rawInput)
	if err != nil {
		return nil, err
	}

	safeCount := 0
	for _, report := range reports {
		if IsSafeReport(report) {
			safeCount++
		}
	}

	result := fmt.Sprintf("%d", safeCount)
	return &result, nil
}

// SolveDay2ProblemTwo - Part Two of the Day 2 problem
//
// The Trouble with Boolean Logic... actually the problem is called the
// "Problem Dampener": tolerate a single bad level in an otherwise safe report.
// A report becomes safe if removing any single level makes it safe.
func SolveDay2ProblemTwo(rawInput string) (*string, error) {
	reports, err := ParsingReportsInput(rawInput)
	if err != nil {
		return nil, err
	}

	safeCount := 0
	for _, report := range reports {
		if IsSafeReportWithDampener(report) {
			safeCount++
		}
	}

	result := fmt.Sprintf("%d", safeCount)
	return &result, nil
}

func ParsingReportsInput(rawInput string) ([][]int, error) {
	reports := [][]int{}

	rawInputLines := strings.Split(rawInput, "\n")
	for _, line := range rawInputLines {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}

		levels := []int{}
		for _, col := range strings.Split(line, " ") {
			if col == "" {
				continue
			}

			level, err := strconv.Atoi(col)
			if err != nil {
				return nil, err
			}
			levels = append(levels, level)
		}
		reports = append(reports, levels)
	}
	return reports, nil
}

func IsSafeReport(report []int) bool {
	if len(report) < 2 {
		return true
	}

	isIncreasing := report[1] > report[0]
	isDecreasing := report[1] < report[0]
	if !isIncreasing && !isDecreasing {
		return false
	}

	for idx := 1; idx < len(report); idx++ {
		diff := report[idx] - report[idx-1]
		if isIncreasing && diff < 1 {
			return false
		}
		if isIncreasing && diff > 3 {
			return false
		}

		if isDecreasing && diff > -1 {
			return false
		}
		if isDecreasing && diff < -3 {
			return false
		}
	}
	return true
}

func IsSafeReportWithDampener(report []int) bool {
	if IsSafeReport(report) {
		return true
	}

	// Try removing a single level, one at a time, and check if the
	// report becomes safe. Cost of this operation is O(n^2) in the number
	// of levels, that is fine for the size of the input problem.
	for skipIdx := range report {
		candidate := make([]int, 0, len(report)-1)
		for idx := range report {
			if idx == skipIdx {
				continue
			}
			candidate = append(candidate, report[idx])
		}

		if IsSafeReport(candidate) {
			return true
		}
	}
	return false
}
