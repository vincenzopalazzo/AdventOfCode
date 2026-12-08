// AoC 2017, Day 11 — Hex Ed
// Reads comma-separated hex-grid moves on stdin, prints part 1 (fewest steps
// from start to finish) and part 2 (greatest distance reached at any point).

const std = @import("std");

fn hexDistance(x: i64, y: i64) i64 {
    const ax: i64 = @intCast(@abs(x));
    const ay: i64 = @intCast(@abs(y));
    const az: i64 = @intCast(@abs(x + y));
    return @divTrunc(ax + ay + az, 2);
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var stdin_buffer: [65536]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(init.arena.allocator(), .unlimited);
    const raw = std.mem.trim(u8, bytes, " \t\r\n");

    var it = std.mem.splitScalar(u8, raw, ',');
    var x: i64 = 0;
    var y: i64 = 0;
    var part2: i64 = 0;
    while (it.next()) |step| {
        const dir = std.mem.trim(u8, step, " \t\r\n");
        if (std.mem.eql(u8, dir, "n")) {
            y -= 1;
        } else if (std.mem.eql(u8, dir, "ne")) {
            x += 1;
            y -= 1;
        } else if (std.mem.eql(u8, dir, "se")) {
            x += 1;
        } else if (std.mem.eql(u8, dir, "s")) {
            y += 1;
        } else if (std.mem.eql(u8, dir, "sw")) {
            x -= 1;
            y += 1;
        } else if (std.mem.eql(u8, dir, "nw")) {
            x -= 1;
        } else {
            return error.InvalidDirection;
        }
        const d = hexDistance(x, y);
        if (d > part2) part2 = d;
    }
    const part1 = hexDistance(x, y);

    var stdout_buffer: [256]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ part1, part2 });
    try stdout_writer.interface.flush();
}
