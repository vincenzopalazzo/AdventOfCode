// AoC 2017, Day 23 — Coprocessor Conflagration
// Reads the coprocessor program on stdin, prints part 1 (number of times
// the mul instruction is invoked with a = 0) and part 2 (value left in
// register h with a = 1).
//
// Part 2 runs in mode a = 1, where b starts at input_b * 100 + 100_000 and
// c = b + 17_000, stepping b by 17. The program's inner loops decide, per
// b, whether b has any factor d >= 2 with e >= 2 — i.e. whether b is
// composite — and h is incremented once per composite b. Since the inner
// loops run to e == b for every d in 2..b, a literal interpretation costs
// ~1e11 operations, so part 2 is evaluated semantically: count the
// composite (non-prime) values in the arithmetic progression.

const std = @import("std");

const Op = enum { set, sub, mul, jnz };
const Operand = union(enum) { reg: u8, num: i64 };
const Instr = struct { op: Op, x: Operand, y: Operand };

fn parseOperand(tok: []const u8) Operand {
    if (tok.len == 1 and tok[0] >= 'a' and tok[0] <= 'h') return .{ .reg = tok[0] - 'a' };
    return .{ .num = std.fmt.parseInt(i64, tok, 10) catch unreachable };
}

fn value(regs: *const [8]i64, op: Operand) i64 {
    return switch (op) {
        .reg => |r| regs[r],
        .num => |n| n,
    };
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [512]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    var instrs: std.ArrayList(Instr) = .empty;
    var lines = std.mem.splitScalar(u8, bytes, '\n');
    while (lines.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \r\t");
        if (line.len == 0) continue;
        var it = std.mem.splitScalar(u8, line, ' ');
        const op_s = it.next() orelse return error.BadLine;
        const x_s = it.next() orelse return error.BadLine;
        const y_s = it.next() orelse return error.BadLine;
        const x = parseOperand(x_s);
        const y = parseOperand(y_s);
        const op = std.meta.stringToEnum(Op, op_s) orelse return error.BadOp;
        try instrs.append(arena, .{ .op = op, .x = x, .y = y });
    }
    const program = instrs.items;

    // Part 1: interpret with a = 0 and count mul invocations.
    var regs = [_]i64{0} ** 8;
    var mul_count: u64 = 0;
    var ip: i64 = 0;
    while (ip >= 0 and ip < @as(i64, @intCast(program.len))) {
        const ins = program[@intCast(ip)];
        switch (ins.op) {
            .set => {
                if (ins.x != .reg) return error.BadProgram;
                regs[ins.x.reg] = value(&regs, ins.y);
                ip += 1;
            },
            .sub => {
                if (ins.x != .reg) return error.BadProgram;
                regs[ins.x.reg] -= value(&regs, ins.y);
                ip += 1;
            },
            .mul => {
                if (ins.x != .reg) return error.BadProgram;
                regs[ins.x.reg] *= value(&regs, ins.y);
                mul_count += 1;
                ip += 1;
            },
            .jnz => {
                if (value(&regs, ins.x) != 0) {
                    ip += value(&regs, ins.y);
                } else {
                    ip += 1;
                }
            },
        }
    }

    // Part 2: with a = 1, b starts at raw_b * 100 + 100_000, c = b + 17_000,
    // stepping 17. h counts composite (non-prime) values in the range.
    const start = switch (program[0].y) {
        .num => |n| n * 100 + 100_000,
        .reg => return error.BadProgram,
    };
    const end = start + 17_000;

    var h: i64 = 0;
    var b = start;
    while (b <= end) : (b += 17) {
        if (!isPrime(b)) h += 1;
    }

    var stdout_buffer: [128]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ mul_count, h });
    try stdout_writer.interface.flush();
}

fn isPrime(n: i64) bool {
    if (n < 2) return false;
    if (n == 2) return true;
    if (@rem(n, 2) == 0) return false;
    var d: i64 = 3;
    while (d * d <= n) : (d += 2) {
        if (@rem(n, d) == 0) return false;
    }
    return true;
}
