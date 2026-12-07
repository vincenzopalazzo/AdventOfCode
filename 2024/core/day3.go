package core

import (
	"fmt"
	"regexp"
	"strconv"
)

// SolveDay3ProblemOne - Day 3 of the Advent of Code 2024
//
// The corrupted memory contains many instructions, but only the uncorrupted
// `mul(X,Y)` ones are valid, where X and Y are 1-3 digit numbers. Add up the
// results of all uncorrupted multiplications.
//
// See the problem: https://adventofcode.com/2024/day/3
func SolveDay3ProblemOne(rawInput string) (*string, error) {
	mulRe := regexp.MustCompile(`mul\(([0-9]{1,3}),([0-9]{1,3})\)`)

	sum := 0
	for _, match := range mulRe.FindAllStringSubmatch(rawInput, -1) {
		x, err := strconv.Atoi(match[1])
		if err != nil {
			return nil, err
		}
		y, err := strconv.Atoi(match[2])
		if err != nil {
			return nil, err
		}
		sum += x * y
	}

	result := fmt.Sprintf("%d", sum)
	return &result, nil
}

// SolveDay3ProblemTwo - Part Two of the Day 3 problem
//
// The program also contains `do()` and `don't()` instructions that enable and
// disable subsequent `mul` instructions. Only the enabled `mul` instructions
// should be counted.
func SolveDay3ProblemTwo(rawInput string) (*string, error) {
	tokenRe := regexp.MustCompile(`do\(\)|don't\(\)|mul\(([0-9]{1,3}),([0-9]{1,3})\)`)

	enabled := true
	sum := 0
	for _, loc := range tokenRe.FindAllStringSubmatchIndex(rawInput, -1) {
		token := rawInput[loc[0]:loc[1]]
		switch {
		case token == "do()":
			enabled = true
		case token == "don't()":
			enabled = false
		default:
			if !enabled {
				continue
			}
			x, err := strconv.Atoi(rawInput[loc[2]:loc[3]])
			if err != nil {
				return nil, err
			}
			y, err := strconv.Atoi(rawInput[loc[4]:loc[5]])
			if err != nil {
				return nil, err
			}
			sum += x * y
		}
	}

	result := fmt.Sprintf("%d", sum)
	return &result, nil
}
