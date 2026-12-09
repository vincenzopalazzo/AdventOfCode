// AoC 2017, Day 24 — Electromagnetic Moat
// Reads the component list on stdin ("a/b" lines), prints part 1 (strength
// of the strongest bridge starting at port 0) and part 2 (strength of the
// longest bridge starting at port 0; ties broken by strength).

const std = @import("std");

const MAX_COMPONENTS = 64;

const Component = struct { a: u16, b: u16 };

var components: [MAX_COMPONENTS]Component = undefined;
var n_components: usize = 0;
var used: [MAX_COMPONENTS]bool = undefined;

fn backtrack(port: u16, strength: u64, length: usize, best_strength: *u64, best_len: *usize, best_len_strength: *u64) void {
    if (strength > best_strength.*) best_strength.* = strength;
    if (length > best_len.* or (length == best_len.* and strength > best_len_strength.*)) {
        best_len.* = length;
        best_len_strength.* = strength;
    }
    for (0..n_components) |i| {
        if (used[i]) continue;
        const c = components[i];
        if (c.a == port) {
            used[i] = true;
            backtrack(c.b, strength + @as(u64, c.a) + @as(u64, c.b), length + 1, best_strength, best_len, best_len_strength);
            used[i] = false;
        } else if (c.b == port) {
            used[i] = true;
            backtrack(c.a, strength + @as(u64, c.a) + @as(u64, c.b), length + 1, best_strength, best_len, best_len_strength);
            used[i] = false;
        }
    }
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [1024]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    var lines = std.mem.splitScalar(u8, bytes, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \r\t");
        if (line.len == 0) continue;
        const slash = std.mem.indexOfScalar(u8, line, '/') orelse return error.BadLine;
        const a = try std.fmt.parseInt(u16, line[0..slash], 10);
        const b = try std.fmt.parseInt(u16, line[slash + 1 ..], 10);
        if (n_components >= MAX_COMPONENTS) return error.TooMany;
        components[n_components] = .{ .a = a, .b = b };
        n_components += 1;
    }
    if (n_components == 0) return error.Empty;
    @memset(used[0..n_components], false);

    var best_strength: u64 = 0;
    var best_len: usize = 0;
    var best_len_strength: u64 = 0;
    backtrack(0, 0, 0, &best_strength, &best_len, &best_len_strength);

    var stdout_buffer: [128]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ best_strength, best_len_strength });
    try stdout_writer.interface.flush();
}
