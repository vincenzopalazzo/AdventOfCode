app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

Cube : { x: I64, y: I64, z: I64 }

parse_cube : Str -> Cube
parse_cube = |line| {
    parts = Str.split_on(line, ",")
    {
        x: I64.from_str(List.get(parts, 0) ?? "0") ?? 0,
        y: I64.from_str(List.get(parts, 1) ?? "0") ?? 0,
        z: I64.from_str(List.get(parts, 2) ?? "0") ?? 0,
    }
}

key : Cube -> Str
key = |c| "${I64.to_str(c.x)},${I64.to_str(c.y)},${I64.to_str(c.z)}"

dirs : List(Cube)
dirs = [
    { x: 1, y: 0, z: 0 },
    { x: -1, y: 0, z: 0 },
    { x: 0, y: 1, z: 0 },
    { x: 0, y: -1, z: 0 },
    { x: 0, y: 0, z: 1 },
    { x: 0, y: 0, z: -1 },
]

min3 : List(I64) -> I64
min3 = |vs| List.fold(List.drop_first(vs, 1), List.get(vs, 0) ?? 0, |a, b| if a < b { a } else { b })

max3 : List(I64) -> I64
max3 = |vs| List.fold(List.drop_first(vs, 1), List.get(vs, 0) ?? 0, |a, b| if a > b { a } else { b })

bfs_air : Dict(Str, Bool), I64, I64, I64, I64, I64, I64, List(Cube), U64, Dict(Str, Bool) -> I64
bfs_air = |set, lox, hix, loy, hiy, loz, hiz, queue, head, visited| {
    if head >= List.len(queue) {
        0
    } else {
        cur = List.get(queue, head) ?? { x: 0, y: 0, z: 0 }
        add = List.fold(dirs, { q: queue, v: visited, area: 0 }, |state, d| {
            n = { x: cur.x + d.x, y: cur.y + d.y, z: cur.z + d.z }
            if Dict.get(set, key(n)) ?? False {
                { q: state.q, v: state.v, area: state.area + 1 }
            } else if n.x >= lox and n.x <= hix and n.y >= loy and n.y <= hiy and n.z >= loz and n.z <= hiz {
                k = key(n)
                seen = Dict.get(state.v, k) ?? False
                if seen {
                    state
                } else {
                    { q: List.append(state.q, n), v: Dict.insert(state.v, k, True), area: state.area }
                }
            } else {
                state
            }
        })
        add.area + bfs_air(set, lox, hix, loy, hiy, loz, hiz, add.q, head + 1, add.v)
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    text = Str.from_utf8(bytes) ?? ""
    lines = Str.split_on(text, "\n") |> List.keep_if(|l| l != "")
    cubes = List.map(lines, parse_cube)
    set = List.fold(cubes, Dict.empty(), |d, c| Dict.insert(d, key(c), True))

    # part 1
    part1 = List.fold(cubes, 0, |acc, c| {
        exposed = List.fold(dirs, 0, |e, d| {
            n = { x: c.x + d.x, y: c.y + d.y, z: c.z + d.z }
            if Dict.get(set, key(n)) ?? False { e } else { e + 1 }
        })
        acc + exposed
    })

    # part 2: flood fill air from outside the bounding box
    xs = List.map(cubes, |c| c.x)
    ys = List.map(cubes, |c| c.y)
    zs = List.map(cubes, |c| c.z)
    lox = min3(xs) - 1
    hix = max3(xs) + 1
    loy = min3(ys) - 1
    hiy = max3(ys) + 1
    loz = min3(zs) - 1
    hiz = max3(zs) + 1
    start = { x: lox, y: loy, z: loz }
    start_visited = Dict.insert(Dict.empty(), key(start), True)
    part2 = bfs_air(set, lox, hix, loy, hiy, loz, hiz, [start], 0, start_visited)

    _ = Stdout.line!("part1 ${I64.to_str(part1)}")
    _ = Stdout.line!("part2 ${I64.to_str(part2)}")
    Ok({})
}
