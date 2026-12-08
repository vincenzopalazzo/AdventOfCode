// AoC 2017, Day 15 — Dueling Generators
// Reads the two starting values on stdin, prints part 1 (matches over
// 40M pairs, lowest 16 bits) and part 2 (matches over 5M "picky" pairs,
// A picks multiples of 4, B picks multiples of 8).

const std = @import("std");

const MOD: u64 = 2147483647;
const FACT_A: u64 = 16807;
const FACT_B: u64 = 48271;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [256]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    var a_start: u64 = 0;
    var b_start: u64 = 0;
    var lines = std.mem.splitScalar(u8, bytes, '\n');
    var idx: usize = 0;
    while (lines.next()) |line| {
        const t = std.mem.trim(u8, line, " \t\r");
        if (t.len == 0) continue;
        const num_start = std.mem.lastIndexOfScalar(u8, t, ' ') orelse continue;
        const v = try std.fmt.parseInt(u64, t[num_start + 1 ..], 10);
        if (idx == 0) a_start = v else b_start = v;
        idx += 1;
    }

    var a = a_start;
    var b = b_start;
    var part1: u64 = 0;
    var i: u64 = 0;
    while (i < 40_000_000) : (i += 1) {
        a = (a * FACT_A) % MOD;
        b = (b * FACT_B) % MOD;
        if ((a & 0xffff) == (b & 0xffff)) part1 += 1;
    }

    a = a_start;
    b = b_start;
    var part2: u64 = 0;
    i = 0;
    while (i < 5_000_000) {
        a = (a * FACT_A) % MOD;
        while (a % 4 != 0) a = (a * FACT_A) % MOD;
        b = (b * FACT_B) % MOD;
        while (b % 8 != 0) b = (b * FACT_B) % MOD;
        if ((a & 0xffff) == (b & 0xffff)) part2 += 1;
        i += 1;
    }

    var stdout_buffer: [256]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ part1, part2 });
    try stdout_writer.interface.flush();
}
