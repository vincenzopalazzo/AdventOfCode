package core

import (
	"fmt"
	"strconv"
	"strings"
)

// SolveDay22ProblemOne - Day 22 of the Advent of Code 2024
//
// For every buyer (initial secret number per line), simulate 2000
// evolutions of the secret number and sum the 2000th secret.
// Part 1 of the example expects 37327623.
//
// See the problem: https://adventofcode.com/2024/day/22
func SolveDay22ProblemOne(rawInput string) (*string, error) {
	sum := 0
	for _, line := range strings.Fields(rawInput) {
		secret, err := strconv.Atoi(strings.TrimSpace(line))
		if err != nil {
			return nil, fmt.Errorf("bad secret %q: %w", line, err)
		}
		for i := 0; i < 2000; i++ {
			secret = day22Evolve(secret)
		}
		sum += secret
	}
	ans := fmt.Sprint(sum)
	return &ans, nil
}

// SolveDay22ProblemTwo - Day 22 of the Advent of Code 2024
//
// For every buyer, record the price (secret % 10) at each of the 2000
// evolutions, build buyer-specific best price for every 4-change
// sequence observed for the first time, and sum across buyers. Answer is
// the maximum total bananas obtainable.
//
// See the problem: https://adventofcode.com/2024/day/22
func SolveDay22ProblemTwo(rawInput string) (*string, error) {
	totals := map[int]int{} // packed 4-change sequence -> bananas
	for _, line := range strings.Fields(rawInput) {
		secret, err := strconv.Atoi(strings.TrimSpace(line))
		if err != nil {
			return nil, fmt.Errorf("bad secret %q: %w", line, err)
		}
		prices := make([]int, 0, 2001)
		prices = append(prices, secret%10)
		for i := 0; i < 2000; i++ {
			secret = day22Evolve(secret)
			prices = append(prices, secret%10)
		}
		seen := map[int]bool{}
		for i := 4; i <= 2000; i++ {
			// sequence of the 4 price changes ending at price index i
			c1 := prices[i-3] - prices[i-4]
			c2 := prices[i-2] - prices[i-3]
			c3 := prices[i-1] - prices[i-2]
			c4 := prices[i] - prices[i-1]
			// each change is in [-9, 9]; pack into a single int
			packed := packPriceChanges(c1, c2, c3, c4)
			if seen[packed] {
				continue
			}
			seen[packed] = true
			totals[packed] += prices[i]
		}
	}
	best := 0
	for _, v := range totals {
		if v > best {
			best = v
		}
	}
	ans := fmt.Sprint(best)
	return &ans, nil
}

func day22Evolve(secret int) int {
	mixPrune := func(v int) {
		secret = (secret ^ v) % 16777216
	}
	mixPrune(secret * 64)
	mixPrune(secret / 32)
	mixPrune(secret * 2048)
	return secret
}

func packPriceChanges(c1, c2, c3, c4 int) int {
	return (((c1+9)*19+(c2+9))*19+(c3+9))*19 + (c4 + 9)
}
