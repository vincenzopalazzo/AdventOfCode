// AoC 2017, Day 2 — Corruption Checksum
// Reads whitespace-separated rows of numbers on stdin, prints part 1
// (sum of max-min per row) and part 2 (sum of the evenly divisible pair
// quotient per row) on two lines.

const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var stdin_buffer: [65536]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(init.arena.allocator(), .unlimited);

    var part1: u64 = 0;
    var part2: u64 = 0;

    var row: std.ArrayList(u64) = .empty;
    var lines = std.mem.splitScalar(u8, bytes, '\n');
    while (lines.next()) |line_raw| {
        const line = std.mem.trim(u8, line_raw, " \t\r");
        if (line.len == 0) continue;
        row.clearRetainingCapacity();
        var tok = std.mem.tokenizeAny(u8, line, " \t");
        while (tok.next()) |t| {
            const v = try std.fmt.parseInt(u64, t, 10);
            try row.append(init.arena.allocator(), v);
        }
        var mn = row.items[0];
        var mx = row.items[0];
        for (row.items) |v| {
            mn = @min(mn, v);
            mx = @max(mx, v);
        }
        part1 += mx - mn;
        // part 2: the only pair where one divides the other
        outer: for (row.items, 0..) |a, i| {
            for (row.items, 0..) |b, j| {
                if (i == j) continue;
                if (a % b == 0) {
                    part2 += a / b;
                    break :outer;
                }
            }
        }
    }
    var stdout_buffer: [256]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ part1, part2 });
    try stdout_writer.interface.flush();
}
