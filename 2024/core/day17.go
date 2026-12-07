package core

import (
	"fmt"
	"strconv"
	"strings"
)

// SolveDay17ProblemOne - Day 17 of the Advent of Code 2024
//
// Run the 3-bit debugger VM and join the "out" values with commas.
//
// See the problem: https://adventofcode.com/2024/day/17
func SolveDay17ProblemOne(rawInput string) (*string, error) {
	a, _, _, prog := parseDay17(rawInput)
	out := day17Run(a, 0, 0, prog)
	ans := day17Join(out)
	return &ans, nil
}

// SolveDay17ProblemTwo - Day 17 of the Advent of Code 2024
//
// Find the lowest positive A such that the program outputs itself.
// Built octal digit by digit from the most significant end; each choice
// of digit fixes one output position (the program shifts A right by 3
// every iteration).
//
// See the problem: https://adventofcode.com/2024/day/17
func SolveDay17ProblemTwo(rawInput string) (*string, error) {
	_, _, _, prog := parseDay17(rawInput)
	cands := []int64{0}
	for i := len(prog) - 1; i >= 0; i-- {
		next := []int64{}
		for _, c := range cands {
			for d := int64(0); d < 8; d++ {
				a := (c << 3) | d
				out := day17Run(a, 0, 0, prog)
				if len(out) == len(prog)-i && slicesEqualDay17(out, prog[i:]) {
					next = append(next, a)
				}
			}
		}
		cands = next
	}
	best := cands[0]
	for _, v := range cands {
		if v < best {
			best = v
		}
	}
	ans := fmt.Sprint(best)
	return &ans, nil
}

func parseDay17(raw string) (int64, int64, int64, []int) {
	lines := strings.Split(strings.TrimRight(raw, "\n"), "\n")
	var a, b, c int64
	var prog []int
	for _, ln := range lines {
		ln = strings.TrimSpace(ln)
		if strings.HasPrefix(ln, "Register A:") {
			a = mustAtoiDay17(strings.TrimSpace(strings.TrimPrefix(ln, "Register A:")))
		} else if strings.HasPrefix(ln, "Register B:") {
			b = mustAtoiDay17(strings.TrimSpace(strings.TrimPrefix(ln, "Register B:")))
		} else if strings.HasPrefix(ln, "Register C:") {
			c = mustAtoiDay17(strings.TrimSpace(strings.TrimPrefix(ln, "Register C:")))
		} else if strings.HasPrefix(ln, "Program:") {
			for _, tok := range strings.Split(strings.TrimSpace(strings.TrimPrefix(ln, "Program:")), ",") {
				prog = append(prog, int(mustAtoiDay17(strings.TrimSpace(tok))))
			}
		}
	}
	return a, b, c, prog
}

func mustAtoiDay17(s string) int64 {
	v, err := strconv.ParseInt(s, 10, 64)
	if err != nil {
		panic(err)
	}
	return v
}

func day17Run(a, b, c int64, prog []int) []int {
	var out []int
	ip := 0
	combo := func(op int) int64 {
		switch op {
		case 0, 1, 2, 3:
			return int64(op)
		case 4:
			return a
		case 5:
			return b
		case 6:
			return c
		}
		return 0
	}
	for ip < len(prog) {
		op := prog[ip]
		operand := prog[ip+1]
		switch op {
		case 0: // adv
			den := int64(1) << combo(operand)
			a = a / den
		case 1: // bxl
			b = b ^ int64(operand)
		case 2: // bst
			b = combo(operand) % 8
		case 3: // jnz
			if a != 0 {
				ip = operand
				continue
			}
		case 4: // bxc
			b = b ^ c
		case 5: // out
			out = append(out, int(combo(operand)%8))
		case 6: // bdv
			den := int64(1) << combo(operand)
			b = a / den
		case 7: // cdv
			den := int64(1) << combo(operand)
			c = a / den
		}
		ip += 2
	}
	return out
}

func day17Join(out []int) string {
	parts := make([]string, len(out))
	for i, v := range out {
		parts[i] = strconv.Itoa(v)
	}
	return strings.Join(parts, ",")
}

func slicesEqualDay17(a []int, b []int) bool {
	if len(a) != len(b) {
		return false
	}
	for i := range a {
		if a[i] != b[i] {
			return false
		}
	}
	return true
}
