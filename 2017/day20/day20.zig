// AoC 2017, Day 20 — Particle Swarm
// Reads the particle list on stdin, prints part 1 (index of the particle
// that stays closest to <0,0,0> in the long term: smallest |a|, then |v|,
// then |p|, Manhattan) and part 2 (number of particles left after the
// collisions resolve, simulated for 1000 ticks).

const std = @import("std");

const Particle = struct { p: [3]i64, v: [3]i64, a: [3]i64 };

fn absSum(v: [3]i64) i64 {
    var sum: i64 = 0;
    for (v) |x| sum += @intCast(@abs(x));
    return sum;
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [1024]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    var particles: std.ArrayList(Particle) = .empty;
    var it = std.mem.splitScalar(u8, bytes, '\n');
    while (it.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \r\t");
        if (line.len == 0) continue;
        var vals: [9]i64 = undefined;
        var vi: usize = 0;
        var num_start: ?usize = null;
        for (line, 0..) |ch, i| {
            const is_num = (ch >= '0' and ch <= '9') or ch == '-';
            if (is_num) {
                if (num_start == null) num_start = i;
            } else {
                if (num_start) |s| {
                    vals[vi] = try std.fmt.parseInt(i64, line[s..i], 10);
                    vi += 1;
                    num_start = null;
                }
            }
        }
        if (num_start) |s| {
            vals[vi] = try std.fmt.parseInt(i64, line[s..], 10);
            vi += 1;
        }
        if (vi != 9) return error.BadLine;
        try particles.append(arena, .{
            .p = .{ vals[0], vals[1], vals[2] },
            .v = .{ vals[3], vals[4], vals[5] },
            .a = .{ vals[6], vals[7], vals[8] },
        });
    }
    const ps = particles.items;

    // Part 1: closest in the long term.
    var best: usize = 0;
    var best_a: i64 = absSum(ps[0].a);
    var best_v: i64 = absSum(ps[0].v);
    var best_p: i64 = absSum(ps[0].p);
    for (ps[1..], 1..) |p, i| {
        const a = absSum(p.a);
        const v = absSum(p.v);
        const pp = absSum(p.p);
        if (a < best_a or (a == best_a and (v < best_v or (v == best_v and pp < best_p)))) {
            best = i;
            best_a = a;
            best_v = v;
            best_p = pp;
        }
    }

    // Part 2: simulate; remove particles that collide at the same position
    // on the same tick. After 1000 ticks the count is stable.
    var alive = try arena.alloc(bool, ps.len);
    @memset(alive, true);
    var pos = try arena.alloc([3]i64, ps.len);
    var vel = try arena.alloc([3]i64, ps.len);
    for (ps, 0..) |p, i| {
        pos[i] = p.p;
        vel[i] = p.v;
    }
    var tick: usize = 0;
    while (tick < 1000) : (tick += 1) {
        for (ps, 0..) |p, i| {
            if (!alive[i]) continue;
            vel[i][0] += p.a[0];
            vel[i][1] += p.a[1];
            vel[i][2] += p.a[2];
            pos[i][0] += vel[i][0];
            pos[i][1] += vel[i][1];
            pos[i][2] += vel[i][2];
        }
        // Collision detection on positions: mark every particle sharing a
        // position with another as removed.
        var counts: std.AutoHashMap([3]i64, usize) = .init(arena);
        for (pos, 0..) |p, i| {
            if (!alive[i]) continue;
            const gop = try counts.getOrPut(p);
            if (gop.found_existing) {
                gop.value_ptr.* += 1;
            } else {
                gop.value_ptr.* = 1;
            }
        }
        var iter = counts.iterator();
        while (iter.next()) |entry| {
            if (entry.value_ptr.* > 1) {
                for (pos, 0..) |p, i| {
                    if (!alive[i]) continue;
                    if (std.mem.eql(i64, &p, &entry.key_ptr.*)) alive[i] = false;
                }
            }
        }
    }
    var remaining: usize = 0;
    for (alive) |a| {
        if (a) remaining += 1;
    }

    var stdout_buffer: [128]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ best, remaining });
    try stdout_writer.interface.flush();
}
