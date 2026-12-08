// AoC 2017, Day 10 — Knot Hash
// Prints part 1 (product of the first two numbers of the sparse hash after
// ONE round of twisting with the puzzle-input lengths) and part 2 (the full
// knot hash: ASCII lengths + [17,31,73,47,23], 64 rounds, dense hash, hex).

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

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [1 << 18]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    // Part 1: parse comma-separated integer lengths (input line is short).
    const line_raw = std.mem.trim(u8, bytes, "\r\n");
    var lens1: std.ArrayList(usize) = .empty;
    var it = std.mem.splitScalar(u8, line_raw, ',');
    while (it.next()) |tok| {
        const t = std.mem.trim(u8, tok, " \t\r");
        if (t.len == 0) continue;
        try lens1.append(arena, try std.fmt.parseInt(usize, t, 10));
    }

    var list1: [256]u8 = undefined;
    for (&list1, 0..) |*e, i| e.* = @intCast(i);
    twist(&list1, lens1.items, 1);
    const part1 = @as(u64, list1[0]) * @as(u64, list1[1]);

    // Part 2: ASCII lengths of the input string (trimmed of trailing newline)
    var lens2: std.ArrayList(usize) = .empty;
    const s = std.mem.trim(u8, bytes, "\r\n");
    for (s) |c| try lens2.append(arena, c);
    for ([_]usize{ 17, 31, 73, 47, 23 }) |e| try lens2.append(arena, e);

    var list2: [256]u8 = undefined;
    for (&list2, 0..) |*e, i| e.* = @intCast(i);
    twist(&list2, lens2.items, 64);

    var dense: [16]u8 = undefined;
    for (0..16) |b| {
        var acc: u8 = 0;
        for (0..16) |j| acc ^= list2[b * 16 + j];
        dense[b] = acc;
    }

    var stdout_buffer: [256]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    const w = &stdout_writer.interface;
    try w.print("{d}\n", .{part1});
    for (dense) |db| try w.print("{x:0>2}", .{db});
    try w.print("\n", .{});
    try w.flush();
}
