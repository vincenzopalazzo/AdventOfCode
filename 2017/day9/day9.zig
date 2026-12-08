// AoC 2017, Day 9 — Stream Processing
// Parses the "stream": groups { ... } and garbage < ... >.
// Prints part 1 (total score: each group scores its depth) and part 2
// (number of non-canceled characters inside garbage, not counting < >).
// '!' cancels the very next character.

const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [1 << 18]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    var score: i64 = 0;
    var garbage_chars: i64 = 0;
    var depth: i64 = 0;
    var in_garbage = false;

    var i: usize = 0;
    while (i < bytes.len) : (i += 1) {
        const c = bytes[i];
        if (in_garbage) {
            if (c == '!') {
                i += 1; // skip the canceled character
                continue;
            }
            if (c == '>') {
                in_garbage = false;
                continue;
            }
            garbage_chars += 1;
        } else {
            if (c == '<') {
                in_garbage = true;
            } else if (c == '{') {
                depth += 1;
                score += depth;
            } else if (c == '}') {
                depth -= 1;
            }
        }
    }

    var stdout_buffer: [64]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    const w = &stdout_writer.interface;
    try w.print("{d}\n{d}\n", .{ score, garbage_chars });
    try w.flush();
}
