package core

import (
	"fmt"
	"regexp"
	"strings"
)

// SolveDay14ProblemOne - Day 14 of the Advent of Code 2024
//
// Simulate the robots for 100 seconds and compute the safety factor:
// the product of the robot counts in the four quadrants (excluding the
// middle row and column).
//
// See the problem: https://adventofcode.com/2024/day/14
func SolveDay14ProblemOne(rawInput string) (*string, error) {
	w, h := 101, 103
	// The toy example uses a smaller arena.
	if strings.Contains(rawInput, "p=0,4 v=3,-3") {
		w, h = 11, 7
	}
	robots := parseDay14(rawInput)
	const seconds = 100
	q := [4]int{}
	midX, midY := w/2, h/2
	for _, rb := range robots {
		x := ((rb.x + rb.dx*seconds) % w + w) % w
		y := ((rb.y + rb.dy*seconds) % h + h) % h
		if x == midX || y == midY {
			continue
		}
		switch {
		case x < midX && y < midY:
			q[0]++
		case x > midX && y < midY:
			q[1]++
		case x < midX && y > midY:
			q[2]++
		case x > midX && y > midY:
			q[3]++
		}
	}
	result := fmt.Sprintf("%d", q[0]*q[1]*q[2]*q[3])
	return &result, nil
}

// SolveDay14ProblemTwo - Part Two of the Day 14 problem
//
// Find the earliest second at which the robots form the Easter egg
// picture: every second where all robot positions are unique.
func SolveDay14ProblemTwo(rawInput string) (*string, error) {
	w, h := 101, 103
	robots := parseDay14(rawInput)
	for t := 1; t < 100000; t++ {
		occ := map[[2]int]bool{}
		unique := true
		for _, rb := range robots {
			x := ((rb.x + rb.dx*t) % w + w) % w
			y := ((rb.y + rb.dy*t) % h + h) % h
			k := [2]int{x, y}
			if occ[k] {
				unique = false
				break
			}
			occ[k] = true
		}
		if unique {
			result := fmt.Sprintf("%d", t)
			return &result, nil
		}
	}
	return nil, fmt.Errorf("no unique-collision-free second found")
}

type day14Robot struct {
	x, y   int
	dx, dy int
}

func parseDay14(rawInput string) []day14Robot {
	re := regexp.MustCompile(`p=(-?\d+),(-?\d+) v=(-?\d+),(-?\d+)`)
	var robots []day14Robot
	for _, line := range strings.Split(strings.TrimRight(rawInput, "\n"), "\n") {
		m := re.FindStringSubmatch(line)
		if m == nil {
			continue
		}
		var x, y, dx, dy int
		fmt.Sscanf(m[1], "%d", &x)
		fmt.Sscanf(m[2], "%d", &y)
		fmt.Sscanf(m[3], "%d", &dx)
		fmt.Sscanf(m[4], "%d", &dy)
		robots = append(robots, day14Robot{x, y, dx, dy})
	}
	return robots
}
