// AoC 2017, Day 4 — High-Entropy Passphrases
// Reads passphrases (one per line) on stdin. Prints part 1 (passphrases with
// no duplicate words) and part 2 (passphrases with no duplicate anagram
// words) on two lines.

const std = @import("std");

fn sortedKey(word: []const u8, buf: *[64]u8) []const u8 {
    @memcpy(buf[0..word.len], word);
    std.mem.sort(u8, buf[0..word.len], {}, std.sort.asc(u8));
    return buf[0..word.len];
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var stdin_buffer: [1 << 20]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(init.arena.allocator(), .unlimited);

    var part1: u64 = 0;
    var part2: u64 = 0;

    var lines = std.mem.splitScalar(u8, bytes, '\n');
    while (lines.next()) |line_raw| {
        const line = std.mem.trim(u8, line_raw, " \t\r");
        if (line.len == 0) continue;

        var words: std.ArrayList([]const u8) = .empty;
        var tok = std.mem.tokenizeAny(u8, line, " \t");
        while (tok.next()) |w| try words.append(init.arena.allocator(), w);

        // part 1: no duplicate words
        var seen: std.StringHashMap(void) = .init(init.arena.allocator());
        var dup = false;
        for (words.items) |w| {
            if (seen.contains(w)) {
                dup = true;
                break;
            }
            try seen.put(w, {});
        }
        if (!dup) part1 += 1;

        // part 2: no duplicate sorted-letter signatures
        var seen2: std.StringHashMap(void) = .init(init.arena.allocator());
        dup = false;
        for (words.items) |w| {
            var kbuf: [64]u8 = undefined;
            const key = sortedKey(w, &kbuf);
            if (seen2.contains(key)) {
                dup = true;
                break;
            }
            // copy the key into arena memory so the map can own it
            const owned = try init.arena.allocator().dupe(u8, key);
            try seen2.put(owned, {});
        }
        if (!dup) part2 += 1;
    }

    var stdout_buffer: [256]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ part1, part2 });
    try stdout_writer.interface.flush();
}
