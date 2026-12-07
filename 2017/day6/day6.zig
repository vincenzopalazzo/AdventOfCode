// AoC 2017, Day 6 — Memory Reallocation
// Reads tab-separated memory bank block counts on stdin. Prints part 1
// (cycles until a configuration repeats) and part 2 (length of the cycle).

const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [1 << 16]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    var banks: std.ArrayList(i64) = .empty;
    var tok = std.mem.tokenizeAny(u8, bytes, " \t\n\r");
    while (tok.next()) |w| {
        if (w.len == 0) continue;
        try banks.append(arena, try std.fmt.parseInt(i64, w, 10));
    }

    const n = banks.items.len;
    var seen: std.StringHashMap(u64) = .init(arena);

    var step: u64 = 0;
    while (true) {
        const key = try std.fmt.allocPrint(arena, "{any}", .{banks.items});
        if (seen.contains(key)) {
            const first = seen.get(key).?;
            var stdout_buffer: [64]u8 = undefined;
            var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
            try stdout_writer.interface.print("{d}\n{d}\n", .{ step, step - first });
            try stdout_writer.interface.flush();
            return;
        }
        try seen.put(key, step);

        // find bank with most blocks (ties: lowest index)
        var best: usize = 0;
        for (banks.items, 0..) |b, i| {
            if (b > banks.items[best]) best = i;
        }
        var blocks = banks.items[best];
        banks.items[best] = 0;
        var i = (best + 1) % n;
        while (blocks > 0) {
            banks.items[i] += 1;
            blocks -= 1;
            i = (i + 1) % n;
        }
        step += 1;
    }
}
