app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

parse_u64 : Str -> U64
parse_u64 = |s| {
    List.fold(s.to_utf8(), 0.U64, |acc, x| if x >= 48 and x <= 57 { acc * 10 + U8.to_u64(x - 48) } else { acc })
}

# the shop is fixed in the puzzle; only the boss stats come from stdin
weapons = [
    { cost: 8.U64, dmg: 4.U64 },
    { cost: 10.U64, dmg: 5.U64 },
    { cost: 25.U64, dmg: 6.U64 },
    { cost: 40.U64, dmg: 7.U64 },
    { cost: 74.U64, dmg: 8.U64 },
]

armors = [
    { cost: 0.U64, armor: 0.U64 },
    { cost: 13.U64, armor: 1.U64 },
    { cost: 31.U64, armor: 2.U64 },
    { cost: 53.U64, armor: 3.U64 },
    { cost: 75.U64, armor: 4.U64 },
    { cost: 102.U64, armor: 5.U64 },
]

rings = [
    { cost: 25.U64, dmg: 1.U64, armor: 0.U64 },
    { cost: 50.U64, dmg: 2.U64, armor: 0.U64 },
    { cost: 100.U64, dmg: 3.U64, armor: 0.U64 },
    { cost: 20.U64, dmg: 0.U64, armor: 1.U64 },
    { cost: 40.U64, dmg: 0.U64, armor: 2.U64 },
    { cost: 80.U64, dmg: 0.U64, armor: 3.U64 },
]

# ring loadout indices: none, one, or two *distinct* rings
ring_combos : List(List(U64))
ring_combos = [
    [],
    [0], [1], [2], [3], [4], [5],
    [0, 1], [0, 2], [0, 3], [0, 4], [0, 5],
    [1, 2], [1, 3], [1, 4], [1, 5],
    [2, 3], [2, 4], [2, 5],
    [3, 4], [3, 5],
    [4, 5],
]

combos : List({ cost: U64, p_dmg: U64, p_armor: U64 })
combos = List.fold(weapons, [], |accW, w| {
    List.fold(armors, accW, |accA, a| {
        List.fold(ring_combos, accA, |accR, combo| {
            ring_stats = List.fold(combo, { cost: 0.U64, dmg: 0.U64, armor: 0.U64 }, |st, i| {
                r = List.get(rings, i) ?? { cost: 0.U64, dmg: 0.U64, armor: 0.U64 }
                { cost: st.cost + r.cost, dmg: st.dmg + r.dmg, armor: st.armor + r.armor }
            })
            List.append(accR, { cost: w.cost + a.cost + ring_stats.cost, p_dmg: w.dmg + ring_stats.dmg, p_armor: a.armor + ring_stats.armor })
        })
    })
})

simulate : U64, U64, U64, U64, U64, U64 -> Bool
simulate = |boss_hp, player_hp, p_deal, b_deal, boss_dmg, p_armor| {
    boss_hp1 = if boss_hp > p_deal { boss_hp - p_deal } else { 0.U64 }
    if boss_hp1 == 0 {
        True
    } else {
        player_hp1 = if player_hp > b_deal { player_hp - b_deal } else { 0.U64 }
        if player_hp1 == 0 {
            False
        } else {
            simulate(boss_hp1, player_hp1, p_deal, b_deal, boss_dmg, p_armor)
        }
    }
}

beats_boss : U64, U64, U64, U64, U64 -> Bool
beats_boss = |boss_hp, boss_dmg, boss_armor, p_dmg, p_armor| {
    p_deal = if p_dmg > boss_armor { p_dmg - boss_armor } else { 1.U64 }
    b_deal = if boss_dmg > p_armor { boss_dmg - p_armor } else { 1.U64 }
    simulate(boss_hp, 100.U64, p_deal, b_deal, boss_dmg, p_armor)
}

line_value : List(Str), Str -> U64
line_value = |lines, label| {
    target = List.keep_if(lines, |l| {
        parts = Str.split_on(Str.trim(l), ": ")
        (List.get(parts, 0) ?? "") == label
    })
    l = List.get(target, 0) ?? ""
    parts = Str.split_on(Str.trim(l), ": ")
    parse_u64(List.get(parts, List.len(parts) - 1) ?? "0")
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    lines = List.keep_if(input.split_on("\n"), |l| !l.is_empty())
    boss_hp = line_value(lines, "Hit Points")
    boss_dmg = line_value(lines, "Damage")
    boss_armor = line_value(lines, "Armor")

    min_win = List.fold(combos, 1000000.U64, |acc, c| {
        if beats_boss(boss_hp, boss_dmg, boss_armor, c.p_dmg, c.p_armor) {
            if c.cost < acc { c.cost } else { acc }
        } else {
            acc
        }
    })
    max_loss = List.fold(combos, 0.U64, |acc, c| {
        if beats_boss(boss_hp, boss_dmg, boss_armor, c.p_dmg, c.p_armor) {
            acc
        } else {
            if c.cost > acc { c.cost } else { acc }
        }
    })

    _ = Stdout.line!("part1 ${min_win.to_str()}")
    _ = Stdout.line!("part2 ${max_loss.to_str()}")
    Ok({})
}
