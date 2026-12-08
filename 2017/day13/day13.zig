// AoC 2017, Day 13 — Packet Scanners
// Reads "depth: range" lines on stdin, prints part 1 (trip severity at
// delay 0) and part 2 (minimum delay to pass uncaught).

const std = @import("std");

fn scannerPos(t: u64, range: u64) u64 {
    const cycle = 2 * (range - 1);
    const m = t % cycle;
    if (m < range) return m;
    return cycle - m;
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const alloc = init.arena.allocator();
    var stdin_buffer: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(alloc, .unlimited);

    var depths: [128]u64 = undefined;
    var ranges: [128]u64 = undefined;
    var count: usize = 0;
    var line_it = std.mem.splitScalar(u8, bytes, '\n');
    while (line_it.next()) |line_raw| {
        const line = std.mem.trim(u8, line_raw, " \t\r");
        if (line.len == 0) continue;
        const sep = std.mem.indexOfScalar(u8, line, ':') orelse return error.BadLine;
        const depth = try std.fmt.parseInt(u64, std.mem.trim(u8, line[0..sep], " "), 10);
        const range = try std.fmt.parseInt(u64, std.mem.trim(u8, line[sep + 1 ..], " "), 10);
        depths[count] = depth;
        ranges[count] = range;
        count += 1;
    }

    var part1: u64 = 0;
    for (0..count) |i| {
        if (scannerPos(depths[i], ranges[i]) == 0) {
            part1 += depths[i] * ranges[i];
        }
    }

    var delay: u64 = 0;
    while (true) {
        var caught = false;
        for (0..count) |i| {
            if (scannerPos(depths[i] + delay, ranges[i]) == 0) {
                caught = true;
                break;
            }
        }
        if (!caught) break;
        delay += 1;
    }

    var stdout_buffer: [256]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ part1, delay });
    try stdout_writer.interface.flush();
}
