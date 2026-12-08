// AoC 2017, Day 12 — Digital Plumber
// Reads "id <-> a, b, c" lines on stdin, prints part 1 (programs in the
// group containing program 0) and part 2 (number of groups).

const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const alloc = init.arena.allocator();
    var stdin_buffer: [65536]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(alloc, .unlimited);

    var adj: [2000]std.ArrayList(u16) = undefined;
    for (&adj) |*list| list.* = .empty;
    var max_id: usize = 0;

    var line_it = std.mem.splitScalar(u8, bytes, '\n');
    while (line_it.next()) |line_raw| {
        const line = std.mem.trim(u8, line_raw, " \t\r");
        if (line.len == 0) continue;
        const sep = std.mem.indexOf(u8, line, "<->") orelse return error.BadLine;
        const id = try std.fmt.parseInt(u16, std.mem.trim(u8, line[0..sep], " "), 10);
        if (id + 1 > max_id) max_id = id + 1;
        var it = std.mem.splitScalar(u8, line[sep + 3 ..], ',');
        while (it.next()) |tok| {
            const t = std.mem.trim(u8, tok, " ");
            if (t.len == 0) continue;
            const other = try std.fmt.parseInt(u16, t, 10);
            try adj[id].append(alloc, other);
        }
    }

    var visited = [_]bool{false} ** 2000;
    var stack: [2000]u16 = undefined;
    var part1: u32 = 0;
    var groups: u32 = 0;

    for (0..max_id) |start_usize| {
        const start: u16 = @intCast(start_usize);
        if (visited[start]) continue;
        groups += 1;
        var sp: usize = 0;
        stack[sp] = start;
        sp += 1;
        visited[start] = true;
        var size: u32 = 0;
        while (sp > 0) {
            sp -= 1;
            const cur = stack[sp];
            size += 1;
            for (adj[cur].items) |next| {
                if (!visited[next]) {
                    visited[next] = true;
                    stack[sp] = next;
                    sp += 1;
                }
            }
        }
        if (start == 0) part1 = size;
    }

    var stdout_buffer: [256]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ part1, groups });
    try stdout_writer.interface.flush();
}
