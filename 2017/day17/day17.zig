// AoC 2017, Day 17 — Spinlock
// Reads the step count on stdin, prints part 1 (value after 2017 in the
// circular buffer after 2017 insertions) and part 2 (value after 0 after
// 50,000,000 insertions).

const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [64]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    const line = std.mem.trim(u8, bytes, " \t\r\n");
    const step = try std.fmt.parseInt(usize, line, 10);

    // Part 1: simulate the circular buffer explicitly.
    var buf: std.ArrayList(u32) = .empty;
    try buf.append(arena, 0);
    var pos: usize = 0;
    var i: u32 = 1;
    while (i <= 2017) : (i += 1) {
        pos = (pos + step) % buf.items.len;
        try buf.insert(arena, pos + 1, i);
        pos += 1;
    }
    const idx_2017 = std.mem.indexOfScalar(u32, buf.items, 2017) orelse unreachable;
    const part1 = buf.items[(idx_2017 + 1) % buf.items.len];

    // Part 2: index 0 never moves, so the value after 0 is the last value
    // inserted at index 1 (i.e. when the step lands on position 0).
    var part2: u32 = 0;
    pos = 0;
    var len: u64 = 1;
    var j: u64 = 1;
    while (j <= 50_000_000) : (j += 1) {
        pos = (pos + step) % len;
        pos += 1;
        if (pos == 1) part2 = @intCast(j);
        len += 1;
    }

    var stdout_buffer: [64]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ part1, part2 });
    try stdout_writer.interface.flush();
}
