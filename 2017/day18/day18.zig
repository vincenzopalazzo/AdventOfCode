// AoC 2017, Day 18 — Duet
// Reads the Duet assembly on stdin, prints part 1 (frequency recovered by
// the first non-zero rcv) and part 2 (number of times program 1 sends).

const std = @import("std");

const Operand = union(enum) {
    reg: u8,
    num: i64,
};

const Op = enum { snd, set, add, mul, mod, rcv, jgz };

const Instr = struct {
    op: Op,
    x: Operand,
    y: Operand = .{ .num = 0 },
};

fn parseOperand(tok: []const u8) Operand {
    if (tok.len == 1 and tok[0] >= 'a' and tok[0] <= 'z') return .{ .reg = tok[0] - 'a' };
    return .{ .num = std.fmt.parseInt(i64, tok, 10) catch unreachable };
}

fn operandValue(regs: *const [26]i64, op: Operand) i64 {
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
    while (lines.next()) |line| {
        const t = std.mem.trim(u8, line, " \t\r");
        if (t.len == 0) continue;
        var parts = std.mem.tokenizeScalar(u8, t, ' ');
        const op_tok = parts.next() orelse unreachable;
        const x_tok = parts.next() orelse unreachable;
        const y_tok = parts.next();
        const op: Op = if (std.mem.eql(u8, op_tok, "snd")) .snd
        else if (std.mem.eql(u8, op_tok, "set")) .set
        else if (std.mem.eql(u8, op_tok, "add")) .add
        else if (std.mem.eql(u8, op_tok, "mul")) .mul
        else if (std.mem.eql(u8, op_tok, "mod")) .mod
        else if (std.mem.eql(u8, op_tok, "rcv")) .rcv
        else if (std.mem.eql(u8, op_tok, "jgz")) .jgz
        else unreachable;
        var instr: Instr = .{ .op = op, .x = parseOperand(x_tok) };
        if (y_tok) |yt| instr.y = parseOperand(yt);
        try instrs.append(arena, instr);
    }
    const code = instrs.items;

    var stdout_buffer: [128]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);

    // Part 1: single program, recover the last played sound on the first
    // rcv with a non-zero value.
    {
        var regs = [_]i64{0} ** 26;
        var ip: i64 = 0;
        var last_snd: i64 = 0;
        var part1: i64 = -1;
        while (ip >= 0 and ip < @as(i64, @intCast(code.len))) {
            const inst = code[@intCast(ip)];
            switch (inst.op) {
                .snd => {
                    last_snd = operandValue(&regs, inst.x);
                    ip += 1;
                },
                .set => {
                    regs[inst.x.reg] = operandValue(&regs, inst.y);
                    ip += 1;
                },
                .add => {
                    regs[inst.x.reg] += operandValue(&regs, inst.y);
                    ip += 1;
                },
                .mul => {
                    regs[inst.x.reg] *= operandValue(&regs, inst.y);
                    ip += 1;
                },
                .mod => {
                    regs[inst.x.reg] = @mod(regs[inst.x.reg], operandValue(&regs, inst.y));
                    ip += 1;
                },
                .rcv => {
                    if (operandValue(&regs, inst.x) != 0) {
                        part1 = last_snd;
                        break;
                    }
                    ip += 1;
                },
                .jgz => {
                    if (operandValue(&regs, inst.x) > 0) ip += operandValue(&regs, inst.y) else ip += 1;
                },
            }
        }
        try stdout_writer.interface.print("{d}\n", .{part1});
    }

    // Part 2: two programs with p = 0 and p = 1, each with its own
    // registers, talking over message queues. Count program 1's sends.
    {
        var prog_regs = [2][26]i64{[_]i64{0} ** 26, [_]i64{0} ** 26};
        prog_regs[1]['p' - 'a'] = 1;
        var queues = [2]std.ArrayList(i64){ .empty, .empty };
        var ip = [2]i64{ 0, 0 };
        var terminated = [2]bool{ false, false };
        var send_count: u64 = 0;

        outer: while (true) {
            var any_progress = false;
            for (0..2) |pid| {
                if (terminated[pid]) continue;
                while (true) {
                    if (ip[pid] < 0 or ip[pid] >= @as(i64, @intCast(code.len))) {
                        terminated[pid] = true;
                        break;
                    }
                    const inst = code[@intCast(ip[pid])];
                    switch (inst.op) {
                        .snd => {
                            const v = operandValue(&prog_regs[pid], inst.x);
                            try queues[1 - pid].append(arena, v);
                            if (pid == 1) send_count += 1;
                            ip[pid] += 1;
                            any_progress = true;
                        },
                        .set => {
                            prog_regs[pid][inst.x.reg] = operandValue(&prog_regs[pid], inst.y);
                            ip[pid] += 1;
                            any_progress = true;
                        },
                        .add => {
                            prog_regs[pid][inst.x.reg] += operandValue(&prog_regs[pid], inst.y);
                            ip[pid] += 1;
                            any_progress = true;
                        },
                        .mul => {
                            prog_regs[pid][inst.x.reg] *= operandValue(&prog_regs[pid], inst.y);
                            ip[pid] += 1;
                            any_progress = true;
                        },
                        .mod => {
                            prog_regs[pid][inst.x.reg] = @mod(prog_regs[pid][inst.x.reg], operandValue(&prog_regs[pid], inst.y));
                            ip[pid] += 1;
                            any_progress = true;
                        },
                        .rcv => {
                            if (queues[pid].items.len == 0) break; // block: wait for a message
                            prog_regs[pid][inst.x.reg] = queues[pid].orderedRemove(0);
                            ip[pid] += 1;
                            any_progress = true;
                        },
                        .jgz => {
                            if (operandValue(&prog_regs[pid], inst.x) > 0) ip[pid] += operandValue(&prog_regs[pid], inst.y) else ip[pid] += 1;
                            any_progress = true;
                        },
                    }
                }
            }
            if (terminated[0] and terminated[1]) break :outer;
            if (!any_progress) break :outer; // both blocked: deadlock
        }
        try stdout_writer.interface.print("{d}\n", .{send_count});
    }

    try stdout_writer.interface.flush();
}
