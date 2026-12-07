package core

import (
	"fmt"
	"strings"
)

// SolveDay9ProblemOne - Day 9 of the Advent of Code 2024
//
// Compact the hard drive by moving individual file blocks from the end to
// the leftmost free space, then return the filesystem checksum.
//
// See the problem: https://adventofcode.com/2024/day/9
func SolveDay9ProblemOne(rawInput string) (*string, error) {
	disk := strings.TrimSpace(rawInput)
	blocks := []int{} // -1 for free space, file id otherwise
	for i := 0; i < len(disk); i++ {
		n := int(disk[i] - '0')
		id := i / 2
		for j := 0; j < n; j++ {
			if i%2 == 0 {
				blocks = append(blocks, id)
			} else {
				blocks = append(blocks, -1)
			}
		}
	}
	left, right := 0, len(blocks)-1
	for left < right {
		if blocks[left] != -1 {
			left++
			continue
		}
		if blocks[right] == -1 {
			right--
			continue
		}
		blocks[left], blocks[right] = blocks[right], -1
		left++
		right--
	}
	var sum uint64
	for pos, id := range blocks {
		if id >= 0 {
			sum += uint64(pos) * uint64(id)
		}
	}
	result := fmt.Sprintf("%d", sum)
	return &result, nil
}

// SolveDay9ProblemTwo - Part Two of the Day 9 problem
//
// This time compact whole files instead of individual blocks: each file is
// moved exactly once, from the highest file ID down, into the leftmost
// free region that can fit it. Return the filesystem checksum.
func SolveDay9ProblemTwo(rawInput string) (*string, error) {
	disk := strings.TrimSpace(rawInput)
	type file struct{ id, len, pos int }
	type gap struct{ len, pos int }
	files := []file{}
	gaps := []gap{}
	pos := 0
	for i := 0; i < len(disk); i++ {
		n := int(disk[i] - '0')
		if i%2 == 0 {
			files = append(files, file{id: i / 2, len: n, pos: pos})
		} else {
			gaps = append(gaps, gap{len: n, pos: pos})
		}
		pos += n
	}
	for i := len(files) - 1; i >= 0; i-- {
		f := &files[i]
		for j := range gaps {
			g := &gaps[j]
			if g.pos >= f.pos {
				break
			}
			if g.len >= f.len {
				f.pos = g.pos
				g.pos += f.len
				g.len -= f.len
				break
			}
		}
	}
	var sum uint64
	for _, f := range files {
		for off := 0; off < f.len; off++ {
			sum += uint64(f.pos + off) * uint64(f.id)
		}
	}
	result := fmt.Sprintf("%d", sum)
	return &result, nil
}
