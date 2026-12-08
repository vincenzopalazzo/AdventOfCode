// AoC 2017, Day 16 — Permutation Promenade
// Reads the dance moves on stdin, prints part 1 (order after one dance)
// and part 2 (order after 1,000,000,000 dances, using cycle detection).

const std = @import("std");

const PROGRAMS: usize = 16;
const DANCES: u64 = 1_000_000_000;

fn applyMoves(programs: *[PROGRAMS]u8, moves: []const []const u8) void {
    for (moves) |m| {
        switch (m[0]) {
            's' => {
                const n = std.fmt.parseInt(usize, m[1..], 10) catch unreachable;
                var tmp: [PROGRAMS]u8 = undefined;
                for (programs, 0..) |p, i| tmp[(i + n) % PROGRAMS] = p;
                programs.* = tmp;
            },
            'x' => {
                const slash = std.mem.indexOfScalar(u8, m, '/') orelse unreachable;
                const a = std.fmt.parseInt(usize, m[1..slash], 10) catch unreachable;
                const b = std.fmt.parseInt(usize, m[slash + 1 ..], 10) catch unreachable;
                std.mem.swap(u8, &programs[a], &programs[b]);
            },
            'p' => {
                const a = m[1];
                const b = m[3];
                var ia: usize = 0;
                var ib: usize = 0;
                for (programs, 0..) |p, i| {
                    if (p == a) ia = i;
                    if (p == b) ib = i;
                }
                std.mem.swap(u8, &programs[ia], &programs[ib]);
            },
            else => unreachable,
        }
    }
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [256]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    const line = std.mem.trim(u8, bytes, " \t\r\n");
    var moves_list: std.ArrayList([]const u8) = .empty;
    var it = std.mem.splitScalar(u8, line, ',');
    while (it.next()) |m| {
        const t = std.mem.trim(u8, m, " \t");
        if (t.len == 0) continue;
        try moves_list.append(arena, t);
    }
    const moves = moves_list.items;

    var programs: [PROGRAMS]u8 = undefined;
    for (0..PROGRAMS) |i| programs[i] = @intCast('a' + i);

    applyMoves(&programs, moves);

    var stdout_buffer: [256]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{s}\n", .{programs[0..]});

    // Part 2: reset to the initial order, then dance DANCES times,
    // jumping over the detected cycle of states.
    for (0..PROGRAMS) |i| programs[i] = @intCast('a' + i);
    var seen = std.AutoHashMap([PROGRAMS]u8, u64).init(arena);
    var i: u64 = 0;
    while (i < DANCES) {
        const key = programs;
        if (seen.get(key)) |first| {
            const period = i - first;
            const remaining = (DANCES - i) % period;
            var k: u64 = 0;
            while (k < remaining) : (k += 1) applyMoves(&programs, moves);
            break;
        }
        try seen.put(key, i);
        applyMoves(&programs, moves);
        i += 1;
    }

    try stdout_writer.interface.print("{s}\n", .{programs[0..]});
    try stdout_writer.interface.flush();
}
