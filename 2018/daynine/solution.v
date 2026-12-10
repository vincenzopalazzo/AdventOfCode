module daynine

import strconv
import utils

fn parse_game(input_path string) (int, int) {
	lines := utils.get_input_from_file(input_path)
	for line in lines {
		if line.len == 0 {
			continue
		}
		// "486 players; last marble is worth 70833 points"
		parts := line.split(' ')
		return strconv.atoi(parts[0]) or { exit(1) }, strconv.atoi(parts[6]) or { exit(1) }
	}
	return 0, 0
}

/// Day 9 part 1: highest score anyone can get in the game.
pub fn high_score(input_path string) i64 {
	return winning_score(input_path, 1)
}

/// Day 9 part 2: same thing, but the last marble is worth 100 times more points.
pub fn high_score_hundred_times(input_path string) i64 {
	return winning_score(input_path, 100)
}

fn winning_score(input_path string, multiplier int) i64 {
	players, last_marble := parse_game(input_path)
	total := last_marble * multiplier
	mut scores := []i64{len: players}
	mut node_prev := []int{len: total + 1}
	mut node_next := []int{len: total + 1}
	node_prev[0] = 0
	node_next[0] = 0
	mut current := 0
	for marble := 1; marble <= total; marble++ {
		if marble % 23 == 0 {
			player := (marble - 1) % players
			mut target := current
			for _ in 0 .. 7 {
				target = node_prev[target]
			}
			scores[player] += i64(marble) + i64(target)
			new_prev := node_prev[target]
			new_next := node_next[target]
			node_next[new_prev] = new_next
			node_prev[new_next] = new_prev
			current = new_next
			continue
		}
		after := node_next[current]
		after_next := node_next[after]
		node_prev[marble] = after
		node_next[marble] = after_next
		node_next[after] = marble
		node_prev[after_next] = marble
		current = marble
	}
	mut best := i64(0)
	for s in scores {
		if s > best {
			best = s
		}
	}
	return best
}
