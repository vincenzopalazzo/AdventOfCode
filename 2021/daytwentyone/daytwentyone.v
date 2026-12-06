module daytwentyone

import utils

fn parse_start(path string) (int, int) {
	lines := utils.get_input_from_file(path)
	mut p1 := 0
	mut p2 := 0
	for line in lines {
		s := line.trim_space()
		if s.starts_with('Player 1') {
			p1 = s.all_after(': ').trim_space().int()
		} else if s.starts_with('Player 2') {
			p2 = s.all_after(': ').trim_space().int()
		}
	}
	return p1, p2
}

pub fn practice_game(path string) i64 {
	p1, p2 := parse_start(path)
	mut pos1 := p1
	mut pos2 := p2
	mut s1 := i64(0)
	mut s2 := i64(0)
	mut die := i64(1)
	mut rolls := i64(0)
	for {
		mut sum := i64(0)
		for _ in 0 .. 3 {
			sum += die
			die = die % 100 + 1
			rolls++
		}
		pos1 = int((i64(pos1) + sum - 1) % 10 + 1)
		s1 += i64(pos1)
		if s1 >= 1000 {
			return s2 * rolls
		}
		sum = 0
		for _ in 0 .. 3 {
			sum += die
			die = die % 100 + 1
			rolls++
		}
		pos2 = int((i64(pos2) + sum - 1) % 10 + 1)
		s2 += i64(pos2)
		if s2 >= 1000 {
			return s1 * rolls
		}
	}
	return 0
}

fn dirac_play(pos1 int, s1 int, pos2 int, s2 int, turn int, mut memo map[string][]i64) []i64 {
	key := '${pos1},${s1},${pos2},${s2},${turn}'
	if key in memo {
		return memo[key]
	}
	sums := [3, 4, 5, 6, 7, 8, 9]
	ways := [i64(1), 3, 6, 7, 6, 3, 1]
	mut w1 := i64(0)
	mut w2 := i64(0)
	if turn == 1 {
		for i in 0 .. 7 {
			np := (pos1 + sums[i] - 1) % 10 + 1
			ns := s1 + np
			if ns >= 21 {
				w1 += ways[i]
			} else {
				r := dirac_play(np, ns, pos2, s2, 2, mut memo)
				w1 += r[0] * ways[i]
				w2 += r[1] * ways[i]
			}
		}
	} else {
		for i in 0 .. 7 {
			np := (pos2 + sums[i] - 1) % 10 + 1
			ns := s2 + np
			if ns >= 21 {
				w2 += ways[i]
			} else {
				r := dirac_play(pos1, s1, np, ns, 1, mut memo)
				w1 += r[0] * ways[i]
				w2 += r[1] * ways[i]
			}
		}
	}
	memo[key] = [w1, w2]
	return [w1, w2]
}

pub fn dirac_dice(path string) i64 {
	p1, p2 := parse_start(path)
	mut memo := map[string][]i64{}
	r := dirac_play(p1, 0, p2, 0, 1, mut memo)
	if r[0] > r[1] {
		return r[0]
	}
	return r[1]
}
