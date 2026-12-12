module daytwentyfour

import strconv
import utils

struct Group {
	mut:
	units     int
	hp        int
	dmg       int
	atk_type  string
	init      int
	weak      []string
	immune    []string
	army      int // 0 = immune, 1 = infection
}

fn parse_group_line(line string, army int) Group {
	units_part := line.split(' units each with ')
	units := strconv.atoi(units_part[0]) or {
		println('bad units in $line')
		exit(1)
	}
	rest := units_part[1]
	hp_part := rest.split(' hit points')
	hp := strconv.atoi(hp_part[0]) or {
		println('bad hp in $line')
		exit(1)
	}
	rest2 := hp_part[1]
	mut weak := []string{}
	mut immune := []string{}
	pstart := rest2.index('(') or { -1 }
	pend := rest2.index(')') or { -1 }
	if pstart >= 0 && pend > pstart {
		inside := rest2[pstart + 1..pend]
		for piece in inside.split(';') {
			piece2 := piece.trim_space()
			if piece2.starts_with('weak to ') {
				weak = piece2.all_after('weak to ').split(',').map(it.trim_space())
			} else if piece2.starts_with('immune to ') {
				immune = piece2.all_after('immune to ').split(',').map(it.trim_space())
			}
		}
	}
	dmg_part := rest2.all_after('with an attack that does ').split(' damage at initiative ')
	dmg_fields := dmg_part[0].split(' ')
	dmg := strconv.atoi(dmg_fields[0]) or {
		println('bad dmg in $line')
		exit(1)
	}
	atk_type := dmg_fields[1]
	init := strconv.atoi(dmg_part[1].trim_space()) or {
		println('bad init in $line')
		exit(1)
	}
	return Group{units, hp, dmg, atk_type, init, weak, immune, army}
}

fn parse_input(input_path string) []Group {
	raw := utils.get_input_from_file_raw(input_path)
	mut groups := []Group{}
	mut army := -1
	for line in raw.split_into_lines() {
		trimmed := line.trim_space()
		if trimmed == 'Immune System:' {
			army = 0
			continue
		}
		if trimmed == 'Infection:' {
			army = 1
			continue
		}
		if trimmed == '' {
			continue
		}
		groups << parse_group_line(trimmed, army)
	}
	return groups
}

fn effective_power(g Group) int {
	return g.units * g.dmg
}

fn damage_to(attacker Group, defender Group) int {
	base := effective_power(attacker)
	for t in defender.immune {
		if t == attacker.atk_type {
			return 0
		}
	}
	for t in defender.weak {
		if t == attacker.atk_type {
			return base * 2
		}
	}
	return base
}

/// Descending effective power; tie -> higher initiative. Returns -1 if a before b.
fn cmp_target_order(gs []Group, a int, b int) int {
	pa := effective_power(gs[a])
	pb := effective_power(gs[b])
	if pa > pb {
		return -1
	}
	if pa < pb {
		return 1
	}
	if gs[a].init > gs[b].init {
		return -1
	}
	if gs[a].init < gs[b].init {
		return 1
	}
	return 0
}

fn cmp_attack_order(gs []Group, a int, b int) int {
	if gs[a].init > gs[b].init {
		return -1
	}
	if gs[a].init < gs[b].init {
		return 1
	}
	return 0
}

fn sort_indices(mut order []int, gs []Group, kind int) {
	// simple insertion sort; groups are few (< 40)
	for i in 1 .. order.len {
		mut j := i
		for j > 0 {
			c := if kind == 0 { cmp_target_order(gs, order[j], order[j - 1]) } else { cmp_attack_order(gs, order[j], order[j - 1]) }
			if c < 0 {
				tmp := order[j]
				order[j] = order[j - 1]
				order[j - 1] = tmp
				j -= 1
			} else {
				break
			}
		}
	}
}

/// Simulate combat with a boost added to immune attack damage.
/// Returns (winner_units, immune_won).
fn simulate(groups []Group, boost int) (int, bool) {
	mut gs := []Group{}
	for g in groups {
		gs << Group{
			units: g.units
			hp: g.hp
			dmg: if g.army == 0 { g.dmg + boost } else { g.dmg }
			atk_type: g.atk_type
			init: g.init
			weak: g.weak.clone()
			immune: g.immune.clone()
			army: g.army
		}
	}
	for {
		mut immune_alive := 0
		mut infection_alive := 0
		for g in gs {
			if g.units > 0 {
				if g.army == 0 {
					immune_alive += g.units
				} else {
					infection_alive += g.units
				}
			}
		}
		if immune_alive == 0 || infection_alive == 0 {
			if immune_alive > 0 {
				return immune_alive, true
			}
			return infection_alive, false
		}

		// Target selection
		mut selection_order := []int{}
		for i in 0 .. gs.len {
			if gs[i].units > 0 {
				selection_order << i
			}
		}
		sort_indices(mut selection_order, gs, 0)

		mut targets := map[int]int{}
		mut claimed := map[int]bool{}
		for attacker in selection_order {
			attacker_army := gs[attacker].army
			mut best_damage := 0
			mut best_power := 0
			mut best_init := 0
			mut chosen := -1
			for defender in 0 .. gs.len {
				if gs[defender].units <= 0 || gs[defender].army == attacker_army {
					continue
				}
				if defender in claimed {
					continue
				}
				d := damage_to(gs[attacker], gs[defender])
				if d <= 0 {
					continue
				}
				dp := effective_power(gs[defender])
				if d > best_damage
					|| (d == best_damage && dp > best_power)
					|| (d == best_damage && dp == best_power && gs[defender].init > best_init) {
					best_damage = d
					best_power = dp
					best_init = gs[defender].init
					chosen = defender
				}
			}
			if chosen >= 0 {
				targets[attacker] = chosen
				claimed[chosen] = true
			}
		}

		// Attacking phase
		mut attack_order := []int{}
		for i in 0 .. gs.len {
			if gs[i].units > 0 {
				attack_order << i
			}
		}
		sort_indices(mut attack_order, gs, 1)

		mut killed_any := false
		for attacker in attack_order {
			if gs[attacker].units <= 0 {
				continue
			}
			if attacker !in targets {
				continue
			}
			defender := targets[attacker]
			if gs[defender].units <= 0 {
				continue // killed earlier this round; still attacks if not dead? puzzle: dead groups don't attack
			}
			d := damage_to(gs[attacker], gs[defender])
			mut kills := d / gs[defender].hp
			if kills > gs[defender].units {
				kills = gs[defender].units
			}
			if kills > 0 {
				gs[defender].units -= kills
				killed_any = true
			}
		}
		if !killed_any {
			// stalemate: nobody dies, fight never ends
			break
		}
	}
	// stalemate (no unit died and both armies remain) or resolved above
	mut immune_alive := 0
	mut infection_alive := 0
	for g in gs {
		if g.army == 0 {
			immune_alive += g.units
		} else {
			infection_alive += g.units
		}
	}
	if infection_alive == 0 {
		return immune_alive, true
	}
	return infection_alive, false
}

/// Day 24 part 1: units of the winning army without a boost.
pub fn winning_army_units(input_path string) int {
	groups := parse_input(input_path)
	units, _ := simulate(groups, 0)
	return units
}

/// Day 24 part 2: fewest immune boost for the immune system to win; units left.
pub fn immune_win_with_boost(input_path string) int {
	groups := parse_input(input_path)
	for boost in 1 .. 1000000 {
		units, won := simulate(groups, boost)
		if won {
			return units
		}
	}
	return -1
}
