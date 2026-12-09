// AoC 2017, Day 25 — The Halting Problem
// Reads the Turing machine blueprint on stdin, prints part 1 and part 2
// (they are the same puzzle here: the diagnostic checksum once the listed
// number of steps have been executed).

const std = @import("std");

const MAX_STATES = 16;

const Rule = struct {
    write: u8,
    move_right: bool,
    next: u8,
};

const State = struct {
    rules: [2]Rule,
};

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    var states: [MAX_STATES]State = undefined;
    var state_index: [26]?u8 = .{null} ** 26;
    var n_states: u8 = 0;
    var begin_state: u8 = 0;
    var checksum_steps: u64 = 0;
    var current_state: u8 = 0;
    var current_value: u8 = 0;
    var have_begin = false;

    var lines = std.mem.splitScalar(u8, bytes, '\n');
    while (lines.next()) |raw| {
        var line = std.mem.trim(u8, raw, " \r\t");
        // Strip a single trailing period ("state B." -> "state B").
        if (line.len > 0 and (line[line.len - 1] == '.' or line[line.len - 1] == ':')) line = line[0 .. line.len - 1];
        if (line.len == 0) continue;
        if (std.mem.startsWith(u8, line, "Begin in state ")) {
            begin_state = line[line.len - 1];
            continue;
        }
        if (std.mem.startsWith(u8, line, "Perform a diagnostic checksum after ")) {
            var it = std.mem.splitScalar(u8, line, ' ');
            while (it.next()) |tok| {
                if (tok.len > 0 and tok[0] >= '0' and tok[0] <= '9') {
                    checksum_steps = try std.fmt.parseInt(u64, tok, 10);
                    break;
                }
            }
            continue;
        }
        if (std.mem.startsWith(u8, line, "In state ")) {
            current_state = line[line.len - 1];
            if (state_index[current_state - 'A'] == null) {
                state_index[current_state - 'A'] = n_states;
                states[n_states] = .{ .rules = .{ .{ .write = 0, .move_right = true, .next = 0 }, .{ .write = 0, .move_right = true, .next = 0 } } };
                n_states += 1;
            }
            current_value = 0;
            have_begin = true;
            continue;
        }
        if (!have_begin) return error.BadBlueprint;
        if (std.mem.startsWith(u8, line, "If the current value is ")) {
            current_value = if (line[line.len - 1] == '0') 0 else 1;
            continue;
        }
        const sidx = state_index[current_state - 'A'] orelse return error.BadBlueprint;
        if (std.mem.startsWith(u8, line, "- Write the value ")) {
            states[sidx].rules[current_value].write = if (line[line.len - 1] == '0') 0 else 1;
            continue;
        }
        if (std.mem.startsWith(u8, line, "- Move one slot to the ")) {
            states[sidx].rules[current_value].move_right = std.mem.endsWith(u8, line, "right");
            continue;
        }
        if (std.mem.startsWith(u8, line, "- Continue with state ")) {
            const next = line[line.len - 1];
            states[sidx].rules[current_value].next = state_index[next - 'A'] orelse blk: {
                state_index[next - 'A'] = n_states;
                states[n_states] = .{ .rules = .{ .{ .write = 0, .move_right = true, .next = 0 }, .{ .write = 0, .move_right = true, .next = 0 } } };
                n_states += 1;
                break :blk n_states - 1;
            };
            continue;
        }
    }

    // Simulate. Tape is a hash map of position -> value (absent = 0).
    var tape: std.AutoHashMap(i64, u8) = .init(arena);
    var pos: i64 = 0;
    var state: u8 = state_index[begin_state - 'A'] orelse return error.BadBlueprint;
    var step: u64 = 0;
    while (step < checksum_steps) : (step += 1) {
        const cur = tape.get(pos) orelse 0;
        const rule = states[state].rules[cur];
        if (rule.write == 1) {
            try tape.put(pos, 1);
        } else {
            _ = tape.remove(pos);
        }
        pos += if (rule.move_right) @as(i64, 1) else @as(i64, -1);
        state = rule.next;
    }

    var ones: u64 = 0;
    var iter = tape.iterator();
    while (iter.next()) |entry| {
        if (entry.value_ptr.* == 1) ones += 1;
    }

    var stdout_buffer: [128]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    try stdout_writer.interface.print("{d}\n{d}\n", .{ ones, ones });
    try stdout_writer.interface.flush();
}
