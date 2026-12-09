// AoC 2017, Day 19 — A Series of Tubes
// Reads the routing diagram on stdin, prints part 1 (letters seen, in
// order) and part 2 (number of steps traversed, including the starting
// node).

const std = @import("std");

const Dir = enum { up, down, left, right };

fn delta(d: Dir) [2]i64 {
    return switch (d) {
        .up => .{ -1, 0 },
        .down => .{ 1, 0 },
        .left => .{ 0, -1 },
        .right => .{ 0, 1 },
    };
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [1024]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    // Split into lines, keeping leading spaces; pad rows to a common width.
    var lines: std.ArrayList([]const u8) = .empty;
    var it = std.mem.splitScalar(u8, bytes, '\n');
    var width: usize = 0;
    while (it.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, " \r\t");
        if (line.len == 0 and lines.items.len == 0) continue;
        try lines.append(arena, line);
        width = @max(width, line.len);
    }
    const grid = lines.items;

    const cell = struct {
        fn get(g: []const []const u8, r: i64, c: i64) u8 {
            if (r < 0 or c < 0) return ' ';
            const ur: usize = @intCast(r);
            const uc: usize = @intCast(c);
            if (ur >= g.len) return ' ';
            if (uc >= g[ur].len) return ' ';
            return g[ur][uc];
        }
    }.get;

    // Find the starting column: the only '|' in the first row.
    var col: i64 = -1;
    for (grid[0], 0..) |ch, i| {
        if (ch == '|') {
            col = @intCast(i);
            break;
        }
    }
    if (col < 0) return error.NoStart;

    var row: i64 = 0;
    var dir: Dir = .down;
    var letters: std.ArrayList(u8) = .empty;
    var steps: u64 = 0;

    while (true) {
        const ch = cell(grid, row, col);
        if (ch == ' ') break;
        steps += 1;
        if (ch >= 'A' and ch <= 'Z') try letters.append(arena, ch);
        if (ch == '+') {
            // Keep going straight if possible; otherwise turn left or right.
            const dd = delta(dir);
            if (cell(grid, row + dd[0], col + dd[1]) != ' ') {
                // keep dir
            } else {
                const perps: [2]Dir = switch (dir) {
                    .up, .down => .{ .left, .right },
                    .left, .right => .{ .up, .down },
                };
                for (perps) |d| {
                    const pd = delta(d);
                    if (cell(grid, row + pd[0], col + pd[1]) != ' ') {
                        dir = d;
                        break;
                    }
                }
            }
        }
        const dd = delta(dir);
        row += dd[0];
        col += dd[1];
    }

    var stdout_buffer: [256]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{s}\n{d}\n", .{ letters.items, steps });
    try stdout_writer.interface.flush();
}
