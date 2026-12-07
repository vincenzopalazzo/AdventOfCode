// AoC 2017, Day 3 — Spiral Memory
// Reads the target square number on stdin, prints part 1 (Manhattan distance
// of that square from square 1) and part 2 (first stress-test value larger
// than the input) on two lines.

const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var stdin_buffer: [256]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(init.arena.allocator(), .unlimited);
    const target = try std.fmt.parseInt(i64, std.mem.trim(u8, bytes, " \t\r\n"), 10);

    // Part 1: locate (x, y) of square `target` by walking the spiral.
    var x: i64 = 0;
    var y: i64 = 0;
    var square: i64 = 1;
    var step: i64 = 1; // current leg length
    var dir: usize = 0; // 0=R 1=U 2=L 3=D
    const dx = [4]i64{ 1, 0, -1, 0 };
    const dy = [4]i64{ 0, 1, 0, -1 };
    while (square < target) {
        var leg: i64 = 0;
        while (leg < step and square < target) : (leg += 1) {
            x += dx[dir];
            y += dy[dir];
            square += 1;
        }
        dir = (dir + 1) % 4;
        if (dir % 2 == 0) step += 1; // after L or D, leg length grows
    }
    const part1 = @abs(x) + @abs(y);

    // Part 2: fill the grid with stress values until one exceeds target.
    var grid: std.AutoHashMap([2]i64, i64) = .init(init.arena.allocator());
    try grid.put(.{ 0, 0 }, 1);
    x = 0;
    y = 0;
    square = 1;
    step = 1;
    dir = 0;
    var part2: i64 = 0;
    outer: while (true) {
        var leg: i64 = 0;
        while (leg < step) : (leg += 1) {
            x += dx[dir];
            y += dy[dir];
            square += 1;
            var v: i64 = 0;
            var ox: i64 = -1;
            while (ox <= 1) : (ox += 1) {
                var oy: i64 = -1;
                while (oy <= 1) : (oy += 1) {
                    if (ox == 0 and oy == 0) continue;
                    if (grid.get(.{ x + ox, y + oy })) |n| v += n;
                }
            }
            try grid.put(.{ x, y }, v);
            if (v > target) {
                part2 = v;
                break :outer;
            }
        }
        dir = (dir + 1) % 4;
        if (dir % 2 == 0) step += 1;
    }

    var stdout_buffer: [256]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ part1, part2 });
    try stdout_writer.interface.flush();
}
