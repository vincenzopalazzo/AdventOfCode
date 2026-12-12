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

search : Blueprint, State, I64 -> I64
search = |bp, st, best| {
    if st.t == 0 {
        if st.geode > best { st.geode } else { best }
    } else {
        # resources produced at the start of this minute
        ore = st.ore + st.ore_r
        clay = st.clay + st.clay_r
        obs = st.obs + st.obs_r
        geode = st.geode + st.geode_r

        opts = []
        # geode robot
        geode_affordable = ore >= bp.geode_ore and obs >= bp.geode_obs
        opts2 = if geode_affordable {
            List.append(opts, { t: st.t - 1, ore_r: st.ore_r, clay_r: st.clay_r, obs_r: st.obs_r, geode_r: st.geode_r + 1, ore: ore - bp.geode_ore, clay: clay, obs: obs - bp.geode_obs, geode: geode })
        } else {
            opts
        }

        # obsidian robot (saturation: never produce more obs per minute than bp.geode_obs)
        opts3 = if st.obs_r < bp.geode_obs and ore >= bp.obs_ore and clay >= bp.obs_clay {
            List.append(opts2, { t: st.t - 1, ore_r: st.ore_r, clay_r: st.clay_r, obs_r: st.obs_r + 1, geode_r: st.geode_r, ore: ore - bp.obs_ore, clay: clay - bp.obs_clay, obs: obs, geode: geode })
        } else {
            opts2
        }

        # clay robot (saturation: never produce more clay per minute than bp.obs_clay)
        opts4 = if st.clay_r < bp.obs_clay and ore >= bp.clay_ore {
            List.append(opts3, { t: st.t - 1, ore_r: st.ore_r, clay_r: st.clay_r + 1, obs_r: st.obs_r, geode_r: st.geode_r, ore: ore - bp.clay_ore, clay: clay, obs: obs, geode: geode })
        } else {
            opts3
        }

        # ore robot (saturation: never produce more ore per minute than bp.max_ore)
        opts5 = if st.ore_r < bp.max_ore and ore >= bp.ore_ore {
            List.append(opts4, { t: st.t - 1, ore_r: st.ore_r + 1, clay_r: st.clay_r, obs_r: st.obs_r, geode_r: st.geode_r, ore: ore - bp.ore_ore, clay: clay, obs: obs, geode: geode })
        } else {
            opts4
        }

        # wait branch; dominated by building a geode robot when one is affordable
        opts6 = if !geode_affordable {
            List.append(opts5, { t: st.t - 1, ore_r: st.ore_r, clay_r: st.clay_r, obs_r: st.obs_r, geode_r: st.geode_r, ore: ore, clay: clay, obs: obs, geode: geode })
        } else {
            opts5
        }

        List.fold(opts6, best, |acc, opt| {
            upper = opt.geode + opt.geode_r * opt.t + opt.t * (opt.t + 1) / 2
            if upper <= acc {
                acc
            } else {
                g = search(bp, opt, acc)
                if g > acc { g } else { acc }
            }
        })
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
