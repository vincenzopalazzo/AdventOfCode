package core

import (
	"fmt"
	"sort"
	"strings"
)

// SolveDay23ProblemOne - Day 23 of the Advent of Code 2024
//
// Count triangles (3 fully inter-connected computers) where at least one
// computer name starts with 't'.
//
// See the problem: https://adventofcode.com/2024/day/23
func SolveDay23ProblemOne(rawInput string) (*string, error) {
	graph := parseDay23(rawInput)
	nodes := make([]string, 0, len(graph))
	for n := range graph {
		nodes = append(nodes, n)
	}
	sort.Strings(nodes)
	count := 0
	for i := 0; i < len(nodes); i++ {
		for j := i + 1; j < len(nodes); j++ {
			if !graph[nodes[i]][nodes[j]] {
				continue
			}
			for k := j + 1; k < len(nodes); k++ {
				if graph[nodes[i]][nodes[k]] && graph[nodes[j]][nodes[k]] {
					if strings.HasPrefix(nodes[i], "t") || strings.HasPrefix(nodes[j], "t") || strings.HasPrefix(nodes[k], "t") {
						count++
					}
				}
			}
		}
	}
	ans := fmt.Sprint(count)
	return &ans, nil
}

// SolveDay23ProblemTwo - Day 23 of the Advent of Code 2024
//
// Find the largest set of computers in which every computer is connected
// to every other computer (maximum clique) and print the names sorted,
// comma-separated.
//
// See the problem: https://adventofcode.com/2024/day/23
func SolveDay23ProblemTwo(rawInput string) (*string, error) {
	graph := parseDay23(rawInput)
	// Bron-Kerbosch with pivoting: the graph is small (~520 nodes).
	best := []string{}
	r := []string{}
	p := make([]string, 0, len(graph))
	for n := range graph {
		p = append(p, n)
	}
	sort.Strings(p)
	var bronKerbosch func(r []string, p []string, x []string)
	bronKerbosch = func(r []string, p []string, x []string) {
		if len(p) == 0 && len(x) == 0 {
			if len(r) > len(best) {
				best = append([]string{}, r...)
			}
			return
		}
		if len(r)+len(p) <= len(best) {
			return
		}
		// pivot: choose the node with the most connections in p ∪ x
		pivot := ""
		pivotScore := -1
		for _, u := range append(append([]string{}, p...), x...) {
			score := 0
			for _, q := range p {
				if graph[u][q] {
					score++
				}
			}
			if score > pivotScore {
				pivotScore = score
				pivot = u
			}
		}
		notNeighborsOfPivot := []string{}
		for _, v := range p {
			if !graph[pivot][v] {
				notNeighborsOfPivot = append(notNeighborsOfPivot, v)
			}
		}
		for _, v := range notNeighborsOfPivot {
			newR := append(append([]string{}, r...), v)
			newP := []string{}
			newX := []string{}
			for _, q := range p {
				if graph[v][q] {
					newP = append(newP, q)
				}
			}
			for _, q := range x {
				if graph[v][q] {
					newX = append(newX, q)
				}
			}
			bronKerbosch(newR, newP, newX)
			p = removeDay23Node(p, v)
			x = append(x, v)
		}
	}
	bronKerbosch(r, p, []string{})
	sort.Strings(best)
	ans := strings.Join(best, ",")
	return &ans, nil
}

func parseDay23(rawInput string) map[string]map[string]bool {
	graph := map[string]map[string]bool{}
	for _, line := range strings.Fields(rawInput) {
		parts := strings.Split(line, "-")
		if len(parts) != 2 {
			continue
		}
		a, b := parts[0], parts[1]
		if graph[a] == nil {
			graph[a] = map[string]bool{}
		}
		if graph[b] == nil {
			graph[b] = map[string]bool{}
		}
		graph[a][b] = true
		graph[b][a] = true
	}
	return graph
}

func removeDay23Node(nodes []string, v string) []string {
	out := nodes[:0]
	for _, n := range nodes {
		if n != v {
			out = append(out, n)
		}
	}
	return out
}
