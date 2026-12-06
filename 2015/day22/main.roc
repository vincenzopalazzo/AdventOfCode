app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

inf_val = 1000000.U64

parse_u64 : Str -> U64
parse_u64 = |s| {
    List.fold(s.to_utf8(), 0.U64, |acc, x| if x >= 48 and x <= 57 { acc * 10 + U8.to_u64(x - 48) } else { acc })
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

sat_sub : U64, U64 -> U64
sat_sub = |a, b| if a > b { a - b } else { 0.U64 }

# effects apply at the start of a turn: tick timers, then expire at 0
tick : { boss: U64, mana: U64, shield: U64, poison: U64, recharge: U64 } -> { boss: U64, mana: U64, shield: U64, poison: U64, recharge: U64, armor: U64 }
tick = |s| {
    boss1 = sat_sub(s.boss, if s.poison > 0 { 3.U64 } else { 0.U64 })
    mana1 = s.mana + if s.recharge > 0 { 101.U64 } else { 0.U64 }
    shield1 = sat_sub(s.shield, 1.U64)
    poison1 = sat_sub(s.poison, 1.U64)
    recharge1 = sat_sub(s.recharge, 1.U64)
    armor1 = if shield1 > 0 { 7.U64 } else { 0.U64 }
    { boss: boss1, mana: mana1, shield: shield1, poison: poison1, recharge: recharge1, armor: armor1 }
}

key_of : U64, U64, U64, U64, U64, U64 -> Str
key_of = |boss_hp, player_hp, mana, shield, poison, recharge| {
    "${boss_hp.to_str()},${player_hp.to_str()},${mana.to_str()},${shield.to_str()},${poison.to_str()},${recharge.to_str()}"
}

play : U64, U64, U64, U64, U64, U64, U64, Bool, U64, Dict(Str, U64) -> (U64, Dict(Str, U64))
play = |boss_hp, player_hp, mana, shield, poison, recharge, boss_dmg, hard, spent, memo| {
    k = key_of(boss_hp, player_hp, mana, shield, poison, recharge)
    prev = Dict.get(memo, k) ?? inf_val
    if spent >= prev {
        (inf_val, memo)
    } else {
        memo1 = Dict.insert(memo, k, spent)

        hp_hard = if hard { sat_sub(player_hp, 1.U64) } else { player_hp }
        if hard and hp_hard == 0 {
            (inf_val, memo1)
        } else {
            t = tick({ boss: boss_hp, mana: mana, shield: shield, poison: poison, recharge: recharge })
            if t.boss == 0 {
                (spent, memo1)
            } else {
                # spell candidates: Magic Missile, Drain, Shield, Poison, Recharge
                base_mana = t.mana
                empty : List({ cost: U64, boss: U64, php: U64, mana: U64, shield: U64, poison: U64, recharge: U64 })
                empty = []
                c1 = if base_mana >= 53.U64 {
                    List.append(empty, { cost: 53.U64, boss: sat_sub(t.boss, 4.U64), php: hp_hard, mana: base_mana - 53.U64, shield: t.shield, poison: t.poison, recharge: t.recharge })
                } else { empty }
                c2 = if base_mana >= 73.U64 {
                    List.append(c1, { cost: 73.U64, boss: sat_sub(t.boss, 2.U64), php: hp_hard + 2.U64, mana: base_mana - 73.U64, shield: t.shield, poison: t.poison, recharge: t.recharge })
                } else { c1 }
                c3 = if base_mana >= 113.U64 and t.shield == 0 {
                    List.append(c2, { cost: 113.U64, boss: t.boss, php: hp_hard, mana: base_mana - 113.U64, shield: 6.U64, poison: t.poison, recharge: t.recharge })
                } else { c2 }
                c4 = if base_mana >= 173.U64 and t.poison == 0 {
                    List.append(c3, { cost: 173.U64, boss: t.boss, php: hp_hard, mana: base_mana - 173.U64, shield: t.shield, poison: 6.U64, recharge: t.recharge })
                } else { c3 }
                candidates = if base_mana >= 229.U64 and t.recharge == 0 {
                    List.append(c4, { cost: 229.U64, boss: t.boss, php: hp_hard, mana: base_mana - 229.U64, shield: t.shield, poison: t.poison, recharge: 5.U64 })
                } else { c4 }

                List.fold(candidates, (inf_val, memo1), |(best, m), c| {
                    (cost, m1) = if c.boss == 0 {
                        (spent + c.cost, m)
                    } else {
                        boss_turn(c.boss, c.php, c.mana, c.shield, c.poison, c.recharge, boss_dmg, hard, spent + c.cost, m)
                    }
                    best2 = if cost < best { cost } else { best }
                    (best2, m1)
                })
            }
        }
    }
}

boss_turn : U64, U64, U64, U64, U64, U64, U64, Bool, U64, Dict(Str, U64) -> (U64, Dict(Str, U64))
boss_turn = |boss_hp, player_hp, mana, shield, poison, recharge, boss_dmg, hard, spent, memo| {
    t = tick({ boss: boss_hp, mana: mana, shield: shield, poison: poison, recharge: recharge })
    if t.boss == 0 {
        (spent, memo)
    } else {
        bd = if boss_dmg > t.armor { boss_dmg - t.armor } else { 1.U64 }
        php1 = sat_sub(player_hp, bd)
        if php1 == 0 {
            (inf_val, memo)
        } else {
            play(t.boss, php1, t.mana, t.shield, t.poison, t.recharge, boss_dmg, hard, spent, memo)
        }
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    raw = Stdin.read_to_end!() ?? []
    input = Str.from_utf8(raw) ?? ""
    lines = List.keep_if(input.split_on("\n"), |l| !l.is_empty())
    boss_hp = line_value(lines, "Hit Points")
    boss_dmg = line_value(lines, "Damage")

    (part1, _) = play(boss_hp, 50.U64, 500.U64, 0.U64, 0.U64, 0.U64, boss_dmg, False, 0.U64, Dict.empty())
    (part2, _) = play(boss_hp, 50.U64, 500.U64, 0.U64, 0.U64, 0.U64, boss_dmg, True, 0.U64, Dict.empty())

    _ = Stdout.line!("part1 ${part1.to_str()}")
    _ = Stdout.line!("part2 ${part2.to_str()}")
    Ok({})
}
