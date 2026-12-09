// AoC 2017, Day 22 — Sporifica Virus
// Reads the infection map on stdin. Part 1: bursts of 10000, count how
// many cause a node to become infected. Part 2: 10000000 bursts with the
// four-state (clean/weakened/infected/flagged) rules.

const std = @import("std");

const Dir = enum { up, right, down, left };

fn turnLeft(d: Dir) Dir {
    return switch (d) {
        .up => .left,
        .left => .down,
        .down => .right,
        .right => .up,
    };
}

fn turnRight(d: Dir) Dir {
    return switch (d) {
        .up => .right,
        .right => .down,
        .down => .left,
        .left => .up,
    };
}

fn turnBack(d: Dir) Dir {
    return switch (d) {
        .up => .down,
        .down => .up,
        .left => .right,
        .right => .left,
    };
}

fn delta(d: Dir) [2]i64 {
    return switch (d) {
        .up => .{ -1, 0 },
        .down => .{ 1, 0 },
        .left => .{ 0, -1 },
        .right => .{ 0, 1 },
    };
}

fn simulate(arena: std.mem.Allocator, bytes: []const u8, bursts: u64, evolved: bool) !u64 {
    var state: std.AutoHashMap([2]i64, u8) = .init(arena); // 0 absent=clean, 1 weakened, 2 infected, 3 flagged
    var lines = std.mem.splitScalar(u8, bytes, '\n');
    var grid: std.ArrayList([]const u8) = .empty;
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, " \r\t");
        if (line.len == 0) {
            if (grid.items.len > 0) continue;
            continue;
        }
        try grid.append(arena, line);
    }
    const g = grid.items;
    const h: i64 = @intCast(g.len);
    const off_y = @divTrunc(h, 2);
    for (g, 0..) |row, r| {
        const w: i64 = @intCast(row.len);
        const off_x = @divTrunc(w, 2);
        for (row, 0..) |ch, c| {
            if (ch == '#') {
                try state.put(.{ @as(i64, @intCast(r)) - off_y, @as(i64, @intCast(c)) - off_x }, 2);
            }
        }
    }

    var pos: [2]i64 = .{ 0, 0 };
    var dir: Dir = .up;
    var infections: u64 = 0;
    var i: u64 = 0;
    while (i < bursts) : (i += 1) {
        const cur = state.get(pos) orelse 0;
        if (!evolved) {
            if (cur == 2) {
                dir = turnRight(dir);
                try state.put(pos, 0); // clean
            } else {
                dir = turnLeft(dir);
                try state.put(pos, 2); // infect
                infections += 1;
            }
        } else {
            switch (cur) {
                0 => { // clean
                    dir = turnLeft(dir);
                    try state.put(pos, 1);
                },
                1 => { // weakened
                    try state.put(pos, 2); // infected
                    infections += 1;
                },
                2 => { // infected
                    dir = turnRight(dir);
                    try state.put(pos, 3); // flagged
                },
                else => { // flagged
                    dir = turnBack(dir);
                    _ = state.remove(pos); // back to clean
                },
            }
        }
        const dd = delta(dir);
        pos[0] += dd[0];
        pos[1] += dd[1];
    }
    return infections;
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [1024]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    const part1 = try simulate(arena, bytes, 10_000, false);
    const part2 = try simulate(arena, bytes, 10_000_000, true);

    var stdout_buffer: [128]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ part1, part2 });
    try stdout_writer.interface.flush();
}
