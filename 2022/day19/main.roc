app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

Blueprint : { id: I64, ore_ore: I64, clay_ore: I64, obs_ore: I64, obs_clay: I64, geode_ore: I64, geode_obs: I64, max_ore: I64 }
State : { t: I64, ore_r: I64, clay_r: I64, obs_r: I64, geode_r: I64, ore: I64, clay: I64, obs: I64, geode: I64 }

parse_ints : Str -> List(I64)
parse_ints = |line| {
    bytes = Str.to_utf8(line)
    fin = |st| {
        if st.in_num {
            n2 = List.fold(st.cur, 0, |acc, d| acc * 10 + (I64.from_str(U64.to_str(U8.to_u64(d - 48))) ?? 0))
            List.append(st.nums, n2)
        } else {
            st.nums
        }
    }
    List.fold(bytes, { nums: [], cur: [], in_num: False }, |st, x| {
        if x >= 48 and x <= 57 {
            { nums: st.nums, cur: List.append(st.cur, x), in_num: True }
        } else {
            if st.in_num {
                n2 = List.fold(st.cur, 0, |acc, d| acc * 10 + (I64.from_str(U64.to_str(U8.to_u64(d - 48))) ?? 0))
                { nums: List.append(st.nums, n2), cur: [], in_num: False }
            } else {
                { nums: st.nums, cur: [], in_num: False }
            }
        }
    }) |> fin
}

parse_blueprint : Str -> Blueprint
parse_blueprint = |line| {
    nums = parse_ints(line)
    id = List.get(nums, 0) ?? 0
    ore_ore = List.get(nums, 1) ?? 0
    clay_ore = List.get(nums, 2) ?? 0
    obs_ore = List.get(nums, 3) ?? 0
    obs_clay = List.get(nums, 4) ?? 0
    geode_ore = List.get(nums, 5) ?? 0
    geode_obs = List.get(nums, 6) ?? 0
    max_ore = List.fold([ore_ore, clay_ore, obs_ore, geode_ore], ore_ore, |a, b| if a > b { a } else { b })
    { id: id, ore_ore: ore_ore, clay_ore: clay_ore, obs_ore: obs_ore, obs_clay: obs_clay, geode_ore: geode_ore, geode_obs: geode_obs, max_ore: max_ore }
}

ceil_div : I64, I64 -> I64
ceil_div = |num, den| {
    if num <= 0 {
        0
    } else {
        (num + den - 1) / den
    }
}

max_i64 : I64, I64 -> I64
max_i64 = |a, b| if a > b { a } else { b }

search : Blueprint, State, I64 -> I64
search = |bp, st, best| {
    base = st.geode + st.geode_r * st.t
    b0 = max_i64(best, base)
    upper = base + st.t * (st.t - 1) / 2
    if st.t <= 1 or upper <= b0 {
        b0
    } else {
        # 1. Try building a geode robot next
        b1 = if st.obs_r > 0 {
            w_ore = ceil_div(bp.geode_ore - st.ore, st.ore_r)
            w_obs = ceil_div(bp.geode_obs - st.obs, st.obs_r)
            dt = max_i64(w_ore, w_obs) + 1
            if dt < st.t {
                nxt = {
                    t: st.t - dt,
                    ore_r: st.ore_r,
                    clay_r: st.clay_r,
                    obs_r: st.obs_r,
                    geode_r: st.geode_r + 1,
                    ore: st.ore + st.ore_r * dt - bp.geode_ore,
                    clay: st.clay + st.clay_r * dt,
                    obs: st.obs + st.obs_r * dt - bp.geode_obs,
                    geode: st.geode + st.geode_r * dt,
                }
                search(bp, nxt, b0)
            } else {
                b0
            }
        } else {
            b0
        }

        # 2. Try building an obsidian robot next
        b2 = if st.clay_r > 0 and st.obs_r < bp.geode_obs {
            w_ore = ceil_div(bp.obs_ore - st.ore, st.ore_r)
            w_clay = ceil_div(bp.obs_clay - st.clay, st.clay_r)
            dt = max_i64(w_ore, w_clay) + 1
            if dt < st.t - 1 {
                nxt = {
                    t: st.t - dt,
                    ore_r: st.ore_r,
                    clay_r: st.clay_r,
                    obs_r: st.obs_r + 1,
                    geode_r: st.geode_r,
                    ore: st.ore + st.ore_r * dt - bp.obs_ore,
                    clay: st.clay + st.clay_r * dt - bp.obs_clay,
                    obs: st.obs + st.obs_r * dt,
                    geode: st.geode + st.geode_r * dt,
                }
                search(bp, nxt, b1)
            } else {
                b1
            }
        } else {
            b1
        }

        # 3. Try building a clay robot next
        b3 = if st.clay_r < bp.obs_clay {
            dt = ceil_div(bp.clay_ore - st.ore, st.ore_r) + 1
            if dt < st.t - 2 {
                nxt = {
                    t: st.t - dt,
                    ore_r: st.ore_r,
                    clay_r: st.clay_r + 1,
                    obs_r: st.obs_r,
                    geode_r: st.geode_r,
                    ore: st.ore + st.ore_r * dt - bp.clay_ore,
                    clay: st.clay + st.clay_r * dt,
                    obs: st.obs + st.obs_r * dt,
                    geode: st.geode + st.geode_r * dt,
                }
                search(bp, nxt, b2)
            } else {
                b2
            }
        } else {
            b2
        }

        # 4. Try building an ore robot next
        if st.ore_r < bp.max_ore {
            dt = ceil_div(bp.ore_ore - st.ore, st.ore_r) + 1
            if dt < st.t - 1 {
                nxt = {
                    t: st.t - dt,
                    ore_r: st.ore_r + 1,
                    clay_r: st.clay_r,
                    obs_r: st.obs_r,
                    geode_r: st.geode_r,
                    ore: st.ore + st.ore_r * dt - bp.ore_ore,
                    clay: st.clay + st.clay_r * dt,
                    obs: st.obs + st.obs_r * dt,
                    geode: st.geode + st.geode_r * dt,
                }
                search(bp, nxt, b3)
            } else {
                b3
            }
        } else {
            b3
        }
    }
}

initial : State
initial = { t: 0, ore_r: 1, clay_r: 0, obs_r: 0, geode_r: 0, ore: 0, clay: 0, obs: 0, geode: 0 }

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    text = Str.from_utf8(bytes) ?? ""
    lines = Str.split_on(text, "\n") |> List.keep_if(|l| l != "")
    blueprints = List.map(lines, parse_blueprint)

    part1 = List.fold(blueprints, 0, |acc, bp| {
        best = search(bp, { t: 24, ore_r: 1, clay_r: 0, obs_r: 0, geode_r: 0, ore: 0, clay: 0, obs: 0, geode: 0 }, 0)
        acc + bp.id * best
    })

    first3 = List.take_first(blueprints, 3)
    part2 = List.fold(first3, 1, |acc, bp| {
        best = search(bp, { t: 32, ore_r: 1, clay_r: 0, obs_r: 0, geode_r: 0, ore: 0, clay: 0, obs: 0, geode: 0 }, 0)
        acc * best
    })

    _ = Stdout.line!("part1 ${I64.to_str(part1)}")
    _ = Stdout.line!("part2 ${I64.to_str(part2)}")
    Ok({})
}
