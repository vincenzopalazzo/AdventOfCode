package core

import (
	"fmt"
	"strconv"
	"strings"
)

// SolveDay7ProblemOne - Day 7 of the Advent of Code 2024
//
// The engineers lost the operators from their calibration equations.
// Determine which test values could possibly be produced by placing any
// combination of operators into their calibration equations (add + and
// multiply *, evaluated strictly left-to-right), and return the sum of the
// test values of the equations that could possibly be true.
//
// See the problem: https://adventofcode.com/2024/day/7
func SolveDay7ProblemOne(rawInput string) (*string, error) {
	return solveDay7(rawInput, false)
}

// SolveDay7ProblemTwo - Part Two of the Day 7 problem
//
// The elephants were holding a third operator: concatenation (||), which
// joins the digits of its two operands into a single number. Compute the
// total calibration result again allowing +, * and ||.
func SolveDay7ProblemTwo(rawInput string) (*string, error) {
	return solveDay7(rawInput, true)
}

func solveDay7(rawInput string, allowConcat bool) (*string, error) {
	var total int64
	for _, line := range strings.Split(strings.TrimRight(rawInput, "\n"), "\n") {
		if strings.TrimSpace(line) == "" {
			continue
		}
		parts := strings.Split(line, ": ")
		if len(parts) != 2 {
			return nil, fmt.Errorf("malformed line %q", line)
		}
		test, err := strconv.ParseInt(parts[0], 10, 64)
		if err != nil {
			return nil, err
		}
		var operands []int64
		for _, field := range strings.Fields(parts[1]) {
			n, err := strconv.ParseInt(field, 10, 64)
			if err != nil {
				return nil, err
			}
			operands = append(operands, n)
		}
		if day7Reachable(operands, test, operands[0], allowConcat) {
			total += test
		}
	}
	result := fmt.Sprintf("%d", total)
	return &result, nil
}

// day7Reachable reports whether test can be produced by combining the
// remaining operands with operators, evaluating left-to-right.
func day7Reachable(operands []int64, test, current int64, allowConcat bool) bool {
	if len(operands) == 1 {
		return current == test
	}
	rest := operands[1:]
	mul := current * rest[0]
	if current <= test && mul <= test && day7Reachable(rest, test, mul, allowConcat) {
		return true
	}
	add := current + rest[0]
	if current <= test && add <= test && day7Reachable(rest, test, add, allowConcat) {
		return true
	}
	if allowConcat {
		concat := concatInts(current, rest[0])
		if current <= test && concat <= test && day7Reachable(rest, test, concat, allowConcat) {
			return true
		}
	}
	return false
}

func concatInts(a, b int64) int64 {
	mult := int64(10)
	for b0 := b; b0 >= 10; b0 /= 10 {
		mult *= 10
	}
	return a*mult + b
}
