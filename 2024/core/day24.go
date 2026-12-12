package core

import (
	"fmt"
	"sort"
	"strconv"
	"strings"
)

// day24Gate - One boolean gate from the device's wiring dump.
type day24Gate struct {
	Op  string
	A   string
	B   string
	Out string
}

type day24Circuit struct {
	Initial map[string]int
	Gates   []day24Gate
}

func parseDay24Circuit(rawInput string) (day24Circuit, error) {
	v := day24Circuit{Initial: map[string]int{}}
	sections := strings.Split(rawInput, "\n\n")
	if len(sections) != 2 {
		return v, fmt.Errorf("unexpected input layout: expected two sections separated by a blank line")
	}
	for _, line := range strings.Split(sections[0], "\n") {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}
		parts := strings.Split(line, ":")
		if len(parts) != 2 {
			return v, fmt.Errorf("bad initial wire line %q", line)
		}
		val, err := strconv.Atoi(strings.TrimSpace(parts[1]))
		if err != nil {
			return v, fmt.Errorf("bad initial wire value in %q", line)
		}
		v.Initial[strings.TrimSpace(parts[0])] = val
	}
	for _, line := range strings.Split(sections[1], "\n") {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}
		fields := strings.Fields(line)
		if len(fields) != 5 || fields[3] != "->" {
			return v, fmt.Errorf("bad gate line %q", line)
		}
		v.Gates = append(v.Gates, day24Gate{Op: fields[1], A: fields[0], B: fields[2], Out: fields[4]})
	}
	return v, nil
}

func evalDay24Circuit(c day24Circuit, swap map[string]string) (map[string]int, error) {
	wires := map[string]int{}
	for k, val := range c.Initial {
		wires[k] = val
	}
	fire := func(g day24Gate) (int, bool) {
		a, okA := wires[g.A]
		b, okB := wires[g.B]
		if !okA || !okB {
			return 0, false
		}
		switch g.Op {
		case "AND":
			return a & b, true
		case "OR":
			return a | b, true
		case "XOR":
			return a ^ b, true
		default:
			return 0, false
		}
	}
	// Gates wait for inputs; iterate until no gate fired in a full pass.
	for pass := 0; pass < len(c.Gates)+2; pass++ {
		progress := false
		for _, g := range c.Gates {
			out := g.Out
			if swap != nil {
				if mapped, ok := swap[g.Out]; ok {
					out = mapped
				}
			}
			if _, done := wires[out]; done {
				continue
			}
			val, ok := fire(g)
			if !ok {
				continue
			}
			wires[out] = val
			progress = true
		}
		if !progress {
			break
		}
	}
	// every gate must have resolved (the circuit is acyclic)
	for _, g := range c.Gates {
		out := g.Out
		if swap != nil {
			if mapped, ok := swap[g.Out]; ok {
				out = mapped
			}
		}
		if _, ok := wires[out]; !ok {
			return nil, fmt.Errorf("gate %s -> %s never resolved", g.Op, g.Out)
		}
	}
	return wires, nil
}

func day24ZNumber(wires map[string]int) uint64 {
	num := uint64(0)
	for w, val := range wires {
		if strings.HasPrefix(w, "z") {
			idx, err := strconv.Atoi(w[1:])
			if err != nil {
				continue
			}
			if val == 1 {
				num |= uint64(1) << uint(idx)
			}
		}
	}
	return num
}

// SolveDay24ProblemOne - Day 24 of the Advent of Code 2024
//
// Simulate the fixed wiring diagram, read the wires starting with 'z' as a
// little-endian binary number and print it in decimal.
//
// See the problem: https://adventofcode.com/2024/day/24
func SolveDay24ProblemOne(rawInput string) (*string, error) {
	circuit, err := parseDay24Circuit(rawInput)
	if err != nil {
		return nil, err
	}
	wires, err := evalDay24Circuit(circuit, nil)
	if err != nil {
		return nil, err
	}
	ans := fmt.Sprint(day24ZNumber(wires))
	return &ans, nil
}

// SolveDay24ProblemTwo - Day 24 of the Advent of Code 2024
//
// The device is a ripple-carry adder for z = x + y with eight gate outputs
// swapped pairwise. Structural invariants of a correct adder flag candidate
// wrong wires; the 8-wire set is then validated by simulating the circuit
// with the wires swapped pairwise and checking it really computes x + y for
// several operands. Answer is the 8 wrong wire names sorted, comma-separated.
//
// See the problem: https://adventofcode.com/2024/day/24
func SolveDay24ProblemTwo(rawInput string) (*string, error) {
	circuit, err := parseDay24Circuit(rawInput)
	if err != nil {
		return nil, err
	}
	wrong := findDay24Swapped(circuit)
	if len(wrong) != 8 {
		return nil, fmt.Errorf("expected 8 candidate wrong wires, found %d: %v", len(wrong), wrong)
	}
	// try every perfect matching of the 8 candidates; accept the one that
	// makes the circuit compute x + y
	matchings := perfectMatchings(wrong)
	for _, matching := range matchings {
		swap := map[string]string{}
		for _, pair := range matching {
			swap[pair[0]], swap[pair[1]] = pair[1], pair[0]
		}
		if circuitComputesAdd(circuit, swap) {
			sort.Strings(wrong)
			ans := strings.Join(wrong, ",")
			return &ans, nil
		}
	}
	return nil, fmt.Errorf("none of the candidate pairings makes the circuit compute x + y; candidates: %v", wrong)
}

func isDay24XY(w string) bool { return isDay24XYNum(w) }

func isDay24XYNum(w string) bool {
	if len(w) < 2 || (w[0] != 'x' && w[0] != 'y') {
		return false
	}
	for i := 1; i < len(w); i++ {
		if w[i] < '0' || w[i] > '9' {
			return false
		}
	}
	return true
}
func isDay24Z(w string) bool { return strings.HasPrefix(w, "z") }

func day24LastZ(gates []day24Gate) string {
	last := -1
	for _, g := range gates {
		if isDay24Z(g.Out) {
			idx, err := strconv.Atoi(g.Out[1:])
			if err == nil && idx > last {
				last = idx
			}
		}
	}
	return fmt.Sprintf("z%02d", last)
}

func findDay24Swapped(circuit day24Circuit) []string {
	maxZ := day24LastZ(circuit.Gates)
	consumers := map[string][]string{} // gate output -> ops of gates consuming it
	for _, g := range circuit.Gates {
		consumers[g.A] = append(consumers[g.A], g.Op)
		consumers[g.B] = append(consumers[g.B], g.Op)
	}
	wrong := map[string]bool{}
	for _, g := range circuit.Gates {
		out := g.Out
		bothXY := isDay24XY(g.A) && isDay24XY(g.B)
		switch g.Op {
		case "XOR":
			if isDay24Z(out) {
				if out == maxZ { // z<last> comes from OR, not XOR
					wrong[out] = true
				}
			} else {
				if !bothXY { // internal XOR (s^carry -> z) must go to a z wire
					wrong[out] = true
				}
			}
			if bothXY { // a/b are xi,yi; this XOR feeds XOR+AND, never OR
				for _, op := range consumers[out] {
					if op == "OR" {
						wrong[out] = true
					}
				}
			}
		case "AND":
			// the AND(x00, y00) gate seeds carry_1 and does not feed an OR
			isRootCarry := (g.A == "x00" && g.B == "y00") || (g.A == "y00" && g.B == "x00")
			if !isRootCarry {
				for _, op := range consumers[out] { // gg_i or t_i must feed an OR
					if op != "OR" {
						wrong[out] = true
					}
				}
			}
			if isDay24Z(out) { // z wires never come from AND
				wrong[out] = true
			}
		case "OR":
			if isDay24Z(out) && out != maxZ {
				wrong[out] = true
			}
			for _, op := range consumers[out] { // carry feeds XOR and AND only
				if op != "XOR" && op != "AND" {
					wrong[out] = true
				}
			}
		}
		// z wires other than the topmost must be XOR outputs
		if isDay24Z(out) && g.Op != "XOR" && out != maxZ {
			wrong[out] = true
		}
	}
	out := make([]string, 0, len(wrong))
	for w := range wrong {
		out = append(out, w)
	}
	sort.Strings(out)
	return out
}

func perfectMatchings(items []string) [][][2]string {
	if len(items) == 0 {
		return [][][2]string{{}}
	}
	var out [][][2]string
	head := items[0]
	for i := 1; i < len(items); i++ {
		pair := [2]string{head, items[i]}
		rest := append(append([]string{}, items[1:i]...), items[i+1:]...)
		for _, sub := range perfectMatchings(rest) {
			out = append(out, append([][2]string{pair}, sub...))
		}
	}
	return out
}

func circuitComputesAdd(circuit day24Circuit, swap map[string]string) bool {
	// determine operand width from x inputs
	maxBit := -1
	for k := range circuit.Initial {
		if isDay24XYNum(k) && k[0] == 'x' {
			idx, err := strconv.Atoi(k[1:])
			if err == nil && idx > maxBit {
				maxBit = idx
			}
		}
	}
	if maxBit < 0 {
		return false
	}
	width := maxBit + 1
	tests := [][2]uint64{{0, 0}, {1, 0}, {0, 1}, {1, 1}, {0xffffffff, 0x55555555}, {0x55555555, 0xaaaaaaaa}}
	// a few pseudo-random operands, deterministic
	seed := uint64(88172645463325252)
	mask := uint64(1)<<uint(width) - 1
	for t := 0; t < 12; t++ {
		seed = seed*6364136223846793005 + 1442695040888963407
		a := seed >> 20
		seed = seed*6364136223846793005 + 1442695040888963407
		b := seed >> 20
		a &= mask
		b &= mask
		tests = append(tests, [2]uint64{a, b})
	}
	for _, tc := range tests {
		x, y := tc[0], tc[1]
		// copy the initial map so x/y bits can be rewritten per test case
		init := make(map[string]int, len(circuit.Initial))
		for k, v := range circuit.Initial {
			init[k] = v
		}
		c := day24Circuit{Initial: init, Gates: circuit.Gates}
		for k := range c.Initial {
			if isDay24XYNum(k) && k[0] == 'x' {
				idx, _ := strconv.Atoi(k[1:])
				c.Initial[k] = int((x >> uint(idx)) & 1)
			} else if isDay24XYNum(k) && k[0] == 'y' {
				idx, _ := strconv.Atoi(k[1:])
				c.Initial[k] = int((y >> uint(idx)) & 1)
			}
		}
		wires, err := evalDay24Circuit(c, swap)
		if err != nil {
			return false
		}
		got := day24ZNumber(wires)
		if got != x+y {
			return false
		}
	}
	return true
}
