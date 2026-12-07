// AoC 2017, Day 1 — Inverse Captcha
// Reads the digit sequence on stdin (one line, trailing newline tolerated),
// prints part 1 (matches the next digit) and part 2 (matches the digit half
// the list away) on two lines.

const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var stdin_buffer: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(init.arena.allocator(), .unlimited);

    var buf: [8192]u8 = undefined;
    var n: usize = 0;
    for (bytes) |b| {
        if (b >= '0' and b <= '9') {
            buf[n] = b - '0';
            n += 1;
        }
    }

    var part1: u64 = 0;
    var part2: u64 = 0;
    const half = n / 2;
    for (0..n) |i| {
        if (buf[i] == buf[(i + 1) % n]) part1 += buf[i];
        if (buf[i] == buf[(i + half) % n]) part2 += buf[i];
    }

    var stdout_buffer: [256]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ part1, part2 });
    try stdout_writer.interface.flush();
}
