package core

import (
	"fmt"
	"sort"
	"strconv"
	"strings"
)

type printQueue struct {
	// before[a][b] is true when the rule a|b exists (page a must be printed
	// at some point before page b).
	before  map[int]map[int]bool
	updates [][]int
}

// SolveDay5ProblemOne - Day 5 of the Advent of Code 2024
//
// Identify the updates whose pages are already in the correct order
// according to the X|Y page ordering rules, then sum the middle page
// number of each correctly-ordered update.
//
// See the problem: https://adventofcode.com/2024/day/5
func SolveDay5ProblemOne(rawInput string) (*string, error) {
	pq, err := parsePrintQueue(rawInput)
	if err != nil {
		return nil, err
	}

	sum := 0
	for _, u := range pq.updates {
		if pq.isOrdered(u) {
			sum += u[len(u)/2]
		}
	}

	result := fmt.Sprintf("%d", sum)
	return &result, nil
}

// SolveDay5ProblemTwo - Part Two of the Day 5 problem
//
// Take the updates that are NOT in the correct order, sort them according
// to the page ordering rules, and sum the middle page number of the
// reordered updates.
func SolveDay5ProblemTwo(rawInput string) (*string, error) {
	pq, err := parsePrintQueue(rawInput)
	if err != nil {
		return nil, err
	}

	sum := 0
	for _, u := range pq.updates {
		if pq.isOrdered(u) {
			continue
		}
		sorted := append([]int(nil), u...)
		sort.SliceStable(sorted, func(i, j int) bool {
			return pq.before[sorted[i]][sorted[j]]
		})
		sum += sorted[len(sorted)/2]
	}

	result := fmt.Sprintf("%d", sum)
	return &result, nil
}

func parsePrintQueue(rawInput string) (*printQueue, error) {
	sections := strings.Split(strings.TrimRight(rawInput, "\n"), "\n\n")
	if len(sections) != 2 {
		return nil, fmt.Errorf("expected 2 sections in the input (rules and updates), got %d", len(sections))
	}

	pq := &printQueue{before: map[int]map[int]bool{}}

	for _, line := range strings.Split(strings.TrimSpace(sections[0]), "\n") {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}
		parts := strings.Split(line, "|")
		if len(parts) != 2 {
			return nil, fmt.Errorf("invalid rule line %q", line)
		}
		x, err := strconv.Atoi(strings.TrimSpace(parts[0]))
		if err != nil {
			return nil, fmt.Errorf("invalid page number in rule %q: %w", line, err)
		}
		y, err := strconv.Atoi(strings.TrimSpace(parts[1]))
		if err != nil {
			return nil, fmt.Errorf("invalid page number in rule %q: %w", line, err)
		}
		if pq.before[x] == nil {
			pq.before[x] = map[int]bool{}
		}
		pq.before[x][y] = true
	}

	for _, line := range strings.Split(strings.TrimSpace(sections[1]), "\n") {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}
		fields := strings.Split(line, ",")
		pages := make([]int, len(fields))
		for i, f := range fields {
			update, err := strconv.Atoi(strings.TrimSpace(f))
			if err != nil {
				return nil, fmt.Errorf("invalid page number in update %q: %w", line, err)
			}
			pages[i] = update
		}
		pq.updates = append(pq.updates, pages)
	}

	return pq, nil
}

func (pq *printQueue) isOrdered(update []int) bool {
	position := make(map[int]int, len(update))
	for i, page := range update {
		position[page] = i
	}
	for a, set := range pq.before {
		pa, found := position[a]
		if !found {
			continue
		}
		for b := range set {
			pb, found := position[b]
			if !found {
				continue
			}
			if pa > pb {
				return false
			}
		}
	}
	return true
}
