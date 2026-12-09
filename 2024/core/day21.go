package core

import (
	"fmt"
	"strconv"
	"strings"
)

// SolveDay21ProblemOne - Day 21 of the Advent of Code 2024
//
// Keypad Conundrum: typing door codes through a chain of directional
// keypads controlled by robots, down to the numeric keypad. Complexity
// of a code is the length of the shortest sequence needed to type it
// multiplied by its numeric part.
//
// Part 1 chains one directional keypad (you) + two directional
// keypads (robots) above the numeric keypad.
//
// See the problem: https://adventofcode.com/2024/day/21
func SolveDay21ProblemOne(rawInput string) (*string, error) {
	return solveDay21(rawInput, 2)
}

// SolveDay21ProblemTwo - Day 21 of the Advent of Code 2024
//
// Same as problem one, but the chain has 25 robot directional keypads
// above the numeric keypad instead of 2.
//
// See the problem: https://adventofcode.com/2024/day/21
func SolveDay21ProblemTwo(rawInput string) (*string, error) {
	return solveDay21(rawInput, 25)
}

type day21Keypad struct {
	pos map[byte][2]int
	gap [2]int
}

var day21Numeric = day21Keypad{
	pos: map[byte][2]int{
		'7': {0, 0}, '8': {0, 1}, '9': {0, 2},
		'4': {1, 0}, '5': {1, 1}, '6': {1, 2},
		'1': {2, 0}, '2': {2, 1}, '3': {2, 2},
		'0': {3, 1}, 'A': {3, 2},
	},
	gap: [2]int{3, 0},
}

var day21Directional = day21Keypad{
	pos: map[byte][2]int{
		'^': {0, 1}, 'A': {0, 2},
		'<': {1, 0}, 'v': {1, 1}, '>': {1, 2},
	},
	gap: [2]int{0, 0},
}

var day21Directions = []struct {
	dr, dc int
	key    byte
}{
	{-1, 0, '^'},
	{1, 0, 'v'},
	{0, -1, '<'},
	{0, 1, '>'},
}

// shortestPaths returns every path of manhattan-length between a and b
// on the keypad that never steps on the gap. All such paths are
// shortest possible; callers must pick the cheapest one.
func shortestPaths(kp day21Keypad, a, b byte) []string {
	start, okA := kp.pos[a]
	end, okB := kp.pos[b]
	if !okA || !okB {
		return nil
	}
	dist := abs(start[0]-end[0]) + abs(start[1]-end[1])
	results := []string{}
	var collect func(r, c, remaining int, path string)
	collect = func(r, c, remaining int, path string) {
		if remaining == 0 {
			if r == end[0] && c == end[1] {
				results = append(results, path)
			}
			return
		}
		for _, d := range day21Directions {
			nr, nc := r+d.dr, c+d.dc
			if [2]int{nr, nc} == kp.gap {
				continue
			}
			if !day21OnKeypad(kp, nr, nc) {
				continue
			}
			collect(nr, nc, remaining-1, path+string(d.key))
		}
	}
	collect(start[0], start[1], dist, "")
	return results
}

func day21OnKeypad(kp day21Keypad, r, c int) bool {
	for _, p := range kp.pos {
		if p[0] == r && p[1] == c {
			return true
		}
	}
	return false
}

type day21MemoKey struct {
	depth int
	seq   string
}

type day21Memo map[day21MemoKey]int64

func day21Cost(seq string, depth int, robotDirs int, memo day21Memo) int64 {
	if depth == 0 {
		// Human presses each key once.
		return int64(len(seq))
	}
	key := day21MemoKey{depth, seq}
	if v, ok := memo[key]; ok {
		return v
	}
	kp := day21Directional
	if depth == robotDirs+1 {
		kp = day21Numeric
	}
	total := int64(0)
	prev := byte('A')
	for i := 0; i < len(seq); i++ {
		c := seq[i]
		best := int64(-1)
		for _, p := range shortestPaths(kp, prev, c) {
			cost := day21Cost(p+"A", depth-1, robotDirs, memo)
			if best == -1 || cost < best {
				best = cost
			}
		}
		if best == -1 {
			// No valid path; treat as invalid input.
			return 0
		}
		total += best
		prev = c
	}
	memo[key] = total
	return total
}

func solveDay21(rawInput string, robotDirs int) (*string, error) {
	lines := strings.Split(strings.ReplaceAll(rawInput, "\r\n", "\n"), "\n")
	sum := int64(0)
	for _, ln := range lines {
		code := strings.TrimSpace(ln)
		if code == "" {
			continue
		}
		memo := day21Memo{}
		presses := day21Cost(code, robotDirs+1, robotDirs, memo)
		numPart, err := strconv.ParseInt(strings.TrimSuffix(code, "A"), 10, 64)
		if err != nil {
			return nil, fmt.Errorf("code %q is not numeric: %w", code, err)
		}
		sum += presses * numPart
	}
	ans := fmt.Sprint(sum)
	return &ans, nil
}
