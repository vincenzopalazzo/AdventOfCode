// AoC 2017, Day 14 — Disk Defragmentation
// Reads the key string on stdin, prints part 1 (total used squares over
// 128 knot-hash rows) and part 2 (number of used-square regions).

const std = @import("std");

fn twist(list: *[256]u8, lens: []const usize, rounds: usize) void {
    var pos: usize = 0;
    var skip: usize = 0;
    var r: usize = 0;
    while (r < rounds) : (r += 1) {
        for (lens) |len| {
            var i: usize = 0;
            while (i < len / 2) : (i += 1) {
                const ai = (pos + i) % 256;
                const bi = (pos + len - 1 - i) % 256;
                const tmp = list[ai];
                list[ai] = list[bi];
                list[bi] = tmp;
            }
            pos = (pos + len + skip) % 256;
            skip += 1;
        }
    }
}

fn knotHashBits(arena: std.mem.Allocator, key: []const u8, row: u8) ![128]u8 {
    var lens: std.ArrayList(usize) = .empty;
    for (key) |c| try lens.append(arena, c);
    try lens.append(arena, '-');
    var row_buf: [3]u8 = undefined;
    const row_str = std.fmt.bufPrint(&row_buf, "{d}", .{row}) catch unreachable;
    for (row_str) |c| try lens.append(arena, c);
    for ([_]usize{ 17, 31, 73, 47, 23 }) |e| try lens.append(arena, e);

    var list: [256]u8 = undefined;
    for (&list, 0..) |*e, i| e.* = @intCast(i);
    twist(&list, lens.items, 64);

    var bits: [128]u8 = undefined;
    var bi: usize = 0;
    for (0..16) |b| {
        var acc: u8 = 0;
        for (0..16) |j| acc ^= list[b * 16 + j];
        var shift: u3 = 7;
        while (true) {
            bits[bi] = (acc >> shift) & 1;
            bi += 1;
            if (shift == 0) break;
            shift -= 1;
        }
    }
    return bits;
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);
    const key = std.mem.trim(u8, bytes, " \t\r\n");

    var grid: [128][128]u8 = undefined;
    var part1: u64 = 0;
    var row: u8 = 0;
    while (row < 128) : (row += 1) {
        const bits = try knotHashBits(arena, key, row);
        for (0..128) |i| {
            grid[row][i] = bits[i];
            if (bits[i] == 1) part1 += 1;
        }
    }

    var part2: u64 = 0;
    var visited: [128][128]bool = [_][128]bool{[_]bool{false} ** 128} ** 128;
    for (0..128) |r| {
        for (0..128) |c| {
            if (grid[r][c] == 0 or visited[r][c]) continue;
            part2 += 1;
            var stack: [16384][2]usize = undefined;
            var sp: usize = 0;
            stack[sp] = .{ r, c };
            sp += 1;
            visited[r][c] = true;
            while (sp > 0) {
                sp -= 1;
                const cur = stack[sp];
                const dr = [_]i64{ -1, 1, 0, 0 };
                const dc = [_]i64{ 0, 0, -1, 1 };
                for (0..4) |d| {
                    const nr: i64 = @as(i64, @intCast(cur[0])) + dr[d];
                    const nc: i64 = @as(i64, @intCast(cur[1])) + dc[d];
                    if (nr < 0 or nr >= 128 or nc < 0 or nc >= 128) continue;
                    const ur: usize = @intCast(nr);
                    const uc: usize = @intCast(nc);
                    if (grid[ur][uc] == 1 and !visited[ur][uc]) {
                        visited[ur][uc] = true;
                        stack[sp] = .{ ur, uc };
                        sp += 1;
                    }
                }
            }
        }
    }

    var stdout_buffer: [256]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ part1, part2 });
    try stdout_writer.interface.flush();
}
