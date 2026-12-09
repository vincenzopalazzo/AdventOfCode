// AoC 2017, Day 21 — Fractal Art
// Reads the enhancement rules on stdin, prints part 1 (number of pixels
// that are on after 5 iterations) and part 2 (after 18 iterations).

const std = @import("std");

const RuleMap = std.StringHashMap([]const []const u8);

fn rowsToKey(arena: std.mem.Allocator, rows: []const []const u8) ![]const u8 {
    var buf: std.ArrayList(u8) = .empty;
    for (rows, 0..) |r, i| {
        if (i > 0) try buf.append(arena, '/');
        try buf.appendSlice(arena, r);
    }
    return buf.items;
}

fn rotateRows(arena: std.mem.Allocator, rows: []const []const u8) ![][]const u8 {
    const n = rows.len;
    const out = try arena.alloc([]const u8, n);
    for (0..n) |col| {
        const line = try arena.alloc(u8, n);
        for (0..n) |row| line[row] = rows[n - 1 - row][col];
        out[col] = line;
    }
    return out;
}

fn flipRows(arena: std.mem.Allocator, rows: []const []const u8) ![][]const u8 {
    const n = rows.len;
    const out = try arena.alloc([]const u8, n);
    for (rows, 0..) |r, i| {
        const line = try arena.alloc(u8, n);
        for (0..n) |j| line[j] = r[n - 1 - j];
        out[i] = line;
    }
    return out;
}

fn parseRows(arena: std.mem.Allocator, s: []const u8) ![][]const u8 {
    var list: std.ArrayList([]const u8) = .empty;
    var it = std.mem.splitScalar(u8, s, '/');
    while (it.next()) |part| try list.append(arena, part);
    return list.items;
}

fn enhance(arena: std.mem.Allocator, grid: [][]const u8, rules: *const RuleMap) ![][]const u8 {
    const size = grid.len;
    const block: usize = if (size % 2 == 0) 2 else 3;
    const outBlock: usize = block + 1;
    const blocksPerSide = size / block;
    const newSize = blocksPerSide * outBlock;

    var out_grid = try arena.alloc(?[]u8, newSize);
    for (out_grid) |*r| r.* = null;

    // For each block, compute its replacement, then scatter.
    for (0..blocksPerSide) |br| {
        for (0..blocksPerSide) |bc| {
            // Extract the block rows.
            const blockRows = try arena.alloc([]const u8, block);
            for (0..block) |i| {
                blockRows[i] = grid[br * block + i][bc * block .. bc * block + block];
            }
            const key = try rowsToKey(arena, blockRows);
            const replacement = rules.get(key) orelse return error.MissingRule;
            for (0..outBlock) |i| {
                const dstRow = br * outBlock + i;
                if (out_grid[dstRow] == null) {
                    const buf = try arena.alloc(u8, newSize);
                    @memset(buf, '.');
                    out_grid[dstRow] = buf;
                }
                const dst = out_grid[dstRow].?;
                const seg = replacement[i];
                @memcpy(dst[bc * outBlock .. bc * outBlock + outBlock], seg);
            }
        }
    }
    const finalRows = try arena.alloc([]const u8, newSize);
    for (out_grid, 0..) |r, i| finalRows[i] = r.?;
    return finalRows;
}

fn countOn(grid: []const []const u8) u64 {
    var n: u64 = 0;
    for (grid) |r| {
        for (r) |ch| {
            if (ch == '#') n += 1;
        }
    }
    return n;
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [1024]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    // Parse rules, indexing all 8 orientations of the input.
    var rules: RuleMap = .init(arena);
    var lines = std.mem.splitScalar(u8, bytes, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \r\t");
        if (line.len == 0) continue;
        const arrow = std.mem.indexOf(u8, line, "=>") orelse return error.BadLine;
        const lhs = std.mem.trim(u8, line[0..arrow], " \r\t");
        const rhs = std.mem.trim(u8, line[arrow + 2 ..], " \r\t");
        const inRows = try parseRows(arena, lhs);
        const outRows = try parseRows(arena, rhs);

        var current: [][]const u8 = undefined;
        current = try arena.alloc([]const u8, inRows.len);
        for (inRows, 0..) |r, i| current[i] = r;
        var flipped = false;
        for (0..2) |_| {
            var rot = current;
            for (0..4) |_| {
                const key = try rowsToKey(arena, rot);
                try rules.put(key, outRows);
                rot = try rotateRows(arena, rot);
            }
            if (flipped) break;
            current = try flipRows(arena, current);
            flipped = true;
        }
    }

    var grid: [][]const u8 = undefined;
    {
        const init_rows = [_][]const u8{ ".#.", "..#", "###" };
        const g = try arena.alloc([]const u8, init_rows.len);
        for (init_rows, 0..) |r, i| g[i] = r;
        grid = g;
    }

    var part1: u64 = 0;
    for (0..18) |iter| {
        grid = try enhance(arena, grid, &rules);
        if (iter == 4) part1 = countOn(grid);
    }
    const part2 = countOn(grid);

    var stdout_buffer: [128]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ part1, part2 });
    try stdout_writer.interface.flush();
}
