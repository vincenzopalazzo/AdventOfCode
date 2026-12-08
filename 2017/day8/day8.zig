// AoC 2017, Day 8 — I Heard You Like Registers
// Reads "reg op amount if x cond y" instructions on stdin.
// Prints part 1 (largest register value at the end) and part 2
// (largest register value held at any point during execution).

const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [1 << 18]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    var regs: std.StringHashMap(i64) = .init(arena);
    var max_seen: i64 = 0;

    var lines = std.mem.splitScalar(u8, bytes, '\n');
    while (lines.next()) |line_raw| {
        const line = std.mem.trim(u8, line_raw, " \t\r");
        if (line.len == 0) continue;

        // tokens: reg op amount if x cond y
        var tok: std.mem.TokenIterator(u8, .any) = std.mem.tokenizeAny(u8, line, " ");
        const reg = tok.next() orelse continue;
        const op = tok.next() orelse continue;
        const amount_s = tok.next() orelse continue;
        _ = tok.next() orelse continue; // "if"
        const x_reg = tok.next() orelse continue;
        const cond = tok.next() orelse continue;
        const y_s = tok.next() orelse continue;

        const amount = try std.fmt.parseInt(i64, amount_s, 10);
        const y = try std.fmt.parseInt(i64, y_s, 10);

        const x_val = regs.get(x_reg) orelse 0;
        const ok = if (std.mem.eql(u8, cond, ">"))
            x_val > y
        else if (std.mem.eql(u8, cond, "<"))
            x_val < y
        else if (std.mem.eql(u8, cond, ">="))
            x_val >= y
        else if (std.mem.eql(u8, cond, "<="))
            x_val <= y
        else if (std.mem.eql(u8, cond, "=="))
            x_val == y
        else if (std.mem.eql(u8, cond, "!="))
            x_val != y
        else
            return error.BadCond;

        if (!ok) continue;

        const cur = regs.get(reg) orelse 0;
        const newv = if (std.mem.eql(u8, op, "inc")) cur + amount else cur - amount;
        try regs.put(reg, newv);
        if (newv > max_seen) max_seen = newv;
    }

    var max_final: i64 = 0;
    var it = regs.valueIterator();
    while (it.next()) |v| {
        if (v.* > max_final) max_final = v.*;
    }

    var stdout_buffer: [256]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    const w = &stdout_writer.interface;
    try w.print("{d}\n{d}\n", .{ max_final, max_seen });
    try w.flush();
}
