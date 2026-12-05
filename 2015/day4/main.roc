app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Stdout
import pf.Stdin
import pf.OsStr

# --- MD5 (RFC 1321), pure Roc ---

k_table : List(U32)
k_table = [
    0xd76aa478, 0xe8c7b756, 0x242070db, 0xc1bdceee,
    0xf57c0faf, 0x4787c62a, 0xa8304613, 0xfd469501,
    0x698098d8, 0x8b44f7af, 0xffff5bb1, 0x895cd7be,
    0x6b901122, 0xfd987193, 0xa679438e, 0x49b40821,
    0xf61e2562, 0xc040b340, 0x265e5a51, 0xe9b6c7aa,
    0xd62f105d, 0x02441453, 0xd8a1e681, 0xe7d3fbc8,
    0x21e1cde6, 0xc33707d6, 0xf4d50d87, 0x455a14ed,
    0xa9e3e905, 0xfcefa3f8, 0x676f02d9, 0x8d2a4c8a,
    0xfffa3942, 0x8771f681, 0x6d9d6122, 0xfde5380c,
    0xa4beea44, 0x4bdecfa9, 0xf6bb4b60, 0xbebfbc70,
    0x289b7ec6, 0xeaa127fa, 0xd4ef3085, 0x04881d05,
    0xd9d4d039, 0xe6db99e5, 0x1fa27cf8, 0xc4ac5665,
    0xf4292244, 0x432aff97, 0xab9423a7, 0xfc93a039,
    0x655b59c3, 0x8f0ccc92, 0xffeff47d, 0x85845dd1,
    0x6fa87e4f, 0xfe2ce6e0, 0xa3014314, 0x4e0811a1,
    0xf7537e82, 0xbd3af235, 0x2ad7d2bb, 0xeb86d391,
]

s_table : List(U64)
s_table = [
    7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22,
    5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20,
    4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23,
    6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21,
]

add32 : U32, U32 -> U32
add32 = |x, y| U32.plus_wrap(x, y)

not32 : U32 -> U32
not32 = |x| U32.bitwise_not(x)

rotl : U32, U64 -> U32
rotl = |x, n| {
    k = U64.to_u8_wrap(n)
    U32.bitwise_or(U32.shl_wrap(x, k), U32.shr_zf_wrap(x, 32 - k))
}

word_le : List(U8), U64 -> U32
word_le = |block, j| {
    b0 = List.get(block, j * 4) ?? 0
    b1 = List.get(block, j * 4 + 1) ?? 0
    b2 = List.get(block, j * 4 + 2) ?? 0
    b3 = List.get(block, j * 4 + 3) ?? 0
    U32.bitwise_or(U32.bitwise_or(U8.to_u32(b0), U32.shl_wrap(U8.to_u32(b1), 8)),
                   U32.bitwise_or(U32.shl_wrap(U8.to_u32(b2), 16), U32.shl_wrap(U8.to_u32(b3), 24)))
}

process_block : List(U8), U32, U32, U32, U32 -> (U32, U32, U32, U32)
process_block = |block, a0, b0, c0, d0| {
    m = List.map([0.U64, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15], |j| word_le(block, j))
    start = (a0, b0, c0, d0)
    rounds = [0.U64, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15,
              16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31,
              32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47,
              48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63]
    (a, b, c, d) = List.fold(rounds, start, |acc, i| {
        (aa, bb, cc, dd) = acc
        group = i / 16
        s = List.get(s_table, i) ?? 0
        k = List.get(k_table, i) ?? 0
        f = if group == 0 {
            U32.bitwise_or(U32.bitwise_and(bb, cc), U32.bitwise_and(not32(bb), dd))
        } else if group == 1 {
            U32.bitwise_or(U32.bitwise_and(dd, bb), U32.bitwise_and(not32(dd), cc))
        } else if group == 2 {
            U32.bitwise_xor(U32.bitwise_xor(bb, cc), dd)
        } else {
            U32.bitwise_xor(cc, U32.bitwise_or(bb, not32(dd)))
        }
        g = if group == 0 {
            i
        } else if group == 1 {
            (5 * i + 1) % 16
        } else if group == 2 {
            (3 * i + 5) % 16
        } else {
            (7 * i) % 16
        }
        tmp = add32(add32(add32(aa, f), List.get(m, g) ?? 0), k)
        (dd, add32(bb, rotl(tmp, s)), bb, cc)
    })
    (add32(a0, a), add32(b0, b), add32(c0, c), add32(d0, d))
}

process_all : List(U8), U64, U64, U32, U32, U32, U32 -> (U32, U32, U32, U32)
process_all = |padded, num_blocks, i, a, b, c, d| {
    if i >= num_blocks {
        (a, b, c, d)
    } else {
        block = List.sublist(padded, { start: i * 64, len: 64 })
        (na, nb, nc, nd) = process_block(block, a, b, c, d)
        process_all(padded, num_blocks, i + 1, na, nb, nc, nd)
    }
}

md5 : List(U8) -> List(U8)
md5 = |msg| {
    len = List.len(msg)
    bitlen = len * 8
    mod = len % 64
    pad_count = if mod < 56 {
        55 - mod
    } else {
        119 - mod
    }
    zeros = List.repeat(0x00.U8, pad_count)
    len_bytes = List.map([0, 8, 16, 24, 32, 40, 48, 56], |sh| U64.to_u8_wrap(U64.shr_wrap(bitlen, sh)))
    padded = List.concat(List.concat(msg, List.concat([0x80.U8], zeros)), len_bytes)
    num_blocks = List.len(padded) / 64
    (a, b, c, d) = process_all(padded, num_blocks, 0, 0x67452301, 0xefcdab89, 0x98badcfe, 0x10325476)
    word_bytes = |w| [
        U32.to_u8_wrap(w % 256),
        U32.to_u8_wrap(U32.shr_wrap(w, 8) % 256),
        U32.to_u8_wrap(U32.shr_wrap(w, 16) % 256),
        U32.to_u8_wrap(U32.shr_wrap(w, 24) % 256),
    ]
    List.join([word_bytes(a), word_bytes(b), word_bytes(c), word_bytes(d)])
}

find : U64, List(U8), U64 -> U64
find = |n, key_bytes, needed_zeros| {
    digits = n.to_str().to_utf8()
    msg = List.concat(key_bytes, digits)
    digest = md5(msg)
    d0 = List.get(digest, 0) ?? 255
    d1 = List.get(digest, 1) ?? 255
    d2 = List.get(digest, 2) ?? 255
    ok = if needed_zeros == 5 {
        d0 == 0 and d1 == 0 and U32.bitwise_and(U8.to_u32(d2), 0xf0) == 0
    } else {
        d0 == 0 and d1 == 0 and d2 == 0
    }
    if ok {
        n
    } else {
        find(n + 1, key_bytes, needed_zeros)
    }
}

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted])
main! = |_args| {
    bytes = Stdin.read_to_end!() ?? []
    key_bytes = List.keep_if(bytes, |b| b != 10)
    _ = Stdout.line!("part1 ${find(1, key_bytes, 5).to_str()}")
    _ = Stdout.line!("part2 ${find(1, key_bytes, 6).to_str()}")
    Ok({})
}
