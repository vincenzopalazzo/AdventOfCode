package core

import (
	"fmt"
	"strconv"
	"strings"
)

// SolveDay11ProblemOne - Day 11 of the Advent of Code 2024
//
// How many stones will the line contain after blinking 25 times?
//
// See the problem: https://adventofcode.com/2024/day/11
func SolveDay11ProblemOne(rawInput string) (*string, error) {
	return day11StonesAfter(rawInput, 25)
}

// SolveDay11ProblemTwo - Part Two of the Day 11 problem
//
// How many stones will the line contain after blinking 75 times?
func SolveDay11ProblemTwo(rawInput string) (*string, error) {
	return day11StonesAfter(rawInput, 75)
}

func day11StonesAfter(rawInput string, blinks int) (*string, error) {
	type key struct{ stone int64; remaining int }
	memo := map[key]int64{}
	var count func(n int64, remaining int) int64
	count = func(n int64, remaining int) int64 {
		if remaining == 0 {
			return 1
		}
		k := key{n, remaining}
		if v, ok := memo[k]; ok {
			return v
		}
		var result int64
		if n == 0 {
			result = count(1, remaining-1)
		} else {
			s := strconv.FormatInt(n, 10)
			if len(s)%2 == 0 {
				mid := len(s) / 2
				left, _ := strconv.ParseInt(s[:mid], 10, 64)
				right, _ := strconv.ParseInt(s[mid:], 10, 64)
				result = count(left, remaining-1) + count(right, remaining-1)
			} else {
				result = count(n*2024, remaining-1)
			}
		}
		memo[k] = result
		return result
	}
	var total int64
	for _, field := range strings.Fields(rawInput) {
		n, err := strconv.ParseInt(field, 10, 64)
		if err != nil {
			return nil, err
		}
		total += count(n, blinks)
	}
	result := fmt.Sprintf("%d", total)
	return &result, nil
}
