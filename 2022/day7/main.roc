app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

parse_u64 : Str -> U64
parse_u64 = |s| {
    List.fold(Str.to_utf8(s), 0.U64, |acc, x| {
        if x >= 48 and x <= 57 {
            acc * 10 + U8.to_u64(x - 48)
        } else {
            acc
        }
    })
}

key_of : List(Str) -> Str
key_of = |prefix| {
    List.fold(prefix, "", |acc, seg| "${acc}/${seg}")
}

add_file_to_dirs : Dict(Str, U64), List(Str), U64 -> Dict(Str, U64)
add_file_to_dirs = |sizes, cwd, size| {
    len = List.len(cwd)
    List.fold(range_(len + 1), sizes, |acc, k| {
        key = key_of(List.take_first(cwd, k))
        cur = Dict.get(acc, key) ?? 0
        Dict.insert(acc, key, cur + size)
    })
}

range_go : U64, List(U64) -> List(U64)
range_go = |i, acc| {
    if i == 0 {
        acc
    } else {
        range_go(i - 1, List.concat([i - 1], acc))
    }
}

range_ : U64 -> List(U64)
range_ = |n| range_go(n, [])

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    lines = Str.split_on(Str.from_utf8(bytes) ?? "", "\n")

    init = { cwd: [], sizes: Dict.empty(), seen: Dict.empty(), dirkeys: [""] }
    final = List.fold(lines, init, |state, line| {
        toks = Str.split_on(line, " ")
        t0 = List.get(toks, 0) ?? ""
        t1 = List.get(toks, 1) ?? ""
        if t0 == "$" {
            if t1 == "cd" {
                arg = List.get(toks, 2) ?? "/"
                if arg == "/" {
                    { cwd: [], sizes: state.sizes, seen: state.seen, dirkeys: state.dirkeys }
                } else if arg == ".." {
                    len = List.len(state.cwd)
                    { cwd: List.take_first(state.cwd, len - 1), sizes: state.sizes, seen: state.seen, dirkeys: state.dirkeys }
                } else {
                    newcwd = List.append(state.cwd, arg)
                    key = key_of(newcwd)
                    if Dict.contains(state.seen, key) {
                        { cwd: newcwd, sizes: state.sizes, seen: state.seen, dirkeys: state.dirkeys }
                    } else {
                        {
                            cwd: newcwd,
                            sizes: state.sizes,
                            seen: Dict.insert(state.seen, key, True),
                            dirkeys: List.append(state.dirkeys, key),
                        }
                    }
                }
            } else {
                state
            }
        } else if t0 == "dir" {
            state
        } else if t0 == "" {
            state
        } else {
            size = parse_u64(t0)
            { cwd: state.cwd, sizes: add_file_to_dirs(state.sizes, state.cwd, size), seen: state.seen, dirkeys: state.dirkeys }
        }
    })

    # part 1
    small = List.fold(final.dirkeys, 0.U64, |acc, k| {
        cur = Dict.get(final.sizes, k) ?? 0
        if cur <= 100000 { acc + cur } else { acc }
    })

    # part 2
    root = Dict.get(final.sizes, "") ?? 0
    target = root - 40000000
    best = List.fold(final.dirkeys, 99999999999.U64, |acc, k| {
        cur = Dict.get(final.sizes, k) ?? 0
        if cur >= target and cur < acc { cur } else { acc }
    })

    _ = Stdout.line!("part1 ${U64.to_str(small)}")
    _ = Stdout.line!("part2 ${U64.to_str(best)}")
    Ok({})
}
