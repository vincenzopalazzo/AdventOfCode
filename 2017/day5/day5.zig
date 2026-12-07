// AoC 2017, Day 5 — A Maze of Twisty Trampolines, All Alike
// Reads jump offsets (one per line) on stdin. Prints part 1 and part 2
// on two lines. Part 2: offsets >= 3 decrease by 1 instead of increasing.

const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [1 << 20]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    var offsets: std.ArrayList(i64) = .empty;
    var lines = std.mem.splitScalar(u8, bytes, '\n');
    while (lines.next()) |line_raw| {
        const line = std.mem.trim(u8, line_raw, " \t\r");
        if (line.len == 0) continue;
        try offsets.append(arena, try std.fmt.parseInt(i64, line, 10));
    }

    var part2_copy = try arena.dupe(i64, offsets.items);

    var steps1: u64 = 0;
    {
        var ip: i64 = 0;
        const n: i64 = @intCast(offsets.items.len);
        while (ip >= 0 and ip < n) {
            const off = offsets.items[@intCast(ip)];
            offsets.items[@intCast(ip)] = off + 1;
            ip += off;
            steps1 += 1;
        }
    }

    var steps2: u64 = 0;
    {
        var ip: i64 = 0;
        const n: i64 = @intCast(part2_copy.len);
        while (ip >= 0 and ip < n) {
            const off = part2_copy[@intCast(ip)];
            if (off >= 3) {
                part2_copy[@intCast(ip)] = off - 1;
            } else {
                part2_copy[@intCast(ip)] = off + 1;
            }
            ip += off;
            steps2 += 1;
        }
    }

    var stdout_buffer: [128]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ steps1, steps2 });
    try stdout_writer.interface.flush();
}
