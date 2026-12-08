// AoC 2017, Day 7 — Recursive Circus
// Reads the program tower listing on stdin. Prints part 1 (name of the
// bottom program) and part 2 (weight the imbalanced program must have).

const std = @import("std");

const Node = struct {
    name: []const u8,
    weight: i64,
    children: std.ArrayList(usize),
    parent: ?usize,
};

var nodes: std.ArrayList(Node) = undefined;
var totals: []i64 = undefined;

fn subtreeTotal(id: usize) i64 {
    if (totals[id] != -1) return totals[id];
    var t: i64 = nodes.items[id].weight;
    for (nodes.items[id].children.items) |c| t += subtreeTotal(c);
    totals[id] = t;
    return t;
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    var stdin_buffer: [1 << 18]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &stdin_buffer);
    const bytes = try stdin_reader.interface.allocRemaining(arena, .unlimited);

    nodes = .empty;
    var name_to_idx: std.StringHashMap(usize) = .init(arena);

    // first pass: create nodes without children links
    var lines = std.mem.splitScalar(u8, bytes, '\n');
    var pending: std.ArrayList(struct { idx: usize, child_names: []const u8 }) = .empty;
    while (lines.next()) |line_raw| {
        const line = std.mem.trim(u8, line_raw, " \t\r");
        if (line.len == 0) continue;

        const paren_open = std.mem.indexOfScalar(u8, line, '(') orelse continue;
        const paren_close = std.mem.indexOfScalar(u8, line, ')') orelse continue;
        const name = std.mem.trim(u8, line[0..paren_open], " ");
        const weight = try std.fmt.parseInt(i64, std.mem.trim(u8, line[paren_open + 1 .. paren_close], " "), 10);

        const idx = nodes.items.len;
        try nodes.append(arena, .{
            .name = name,
            .weight = weight,
            .children = .empty,
            .parent = null,
        });
        try name_to_idx.put(name, idx);

        if (std.mem.indexOf(u8, line, "->")) |arrow| {
            const rest = std.mem.trim(u8, line[arrow + 2 ..], " ");
            try pending.append(arena, .{ .idx = idx, .child_names = rest });
        }
    }

    for (pending.items) |p| {
        var tok = std.mem.tokenizeAny(u8, p.child_names, ", ");
        while (tok.next()) |cs| {
            const cname = std.mem.trim(u8, cs, " ");
            const cid = name_to_idx.get(cname).?;
            try nodes.items[p.idx].children.append(arena, cid);
            nodes.items[cid].parent = p.idx;
        }
    }

    // part 1: the node with no parent
    var root: usize = 0;
    for (nodes.items, 0..) |n, i| {
        if (n.parent == null) root = i;
    }

    // compute subtree totals
    totals = try arena.alloc(i64, nodes.items.len);
    for (totals) |*t| t.* = -1;
    _ = subtreeTotal(root);

    // part 2: find the deepest imbalanced parent whose odd child is balanced
    var answer: i64 = 0;
    var found = false;
    for (nodes.items) |n| {
        if (n.children.items.len < 2) continue;
        // check if child totals are consistent
        const first = totals[n.children.items[0]];
        var all_same = true;
        for (n.children.items) |c| {
            if (totals[c] != first) {
                all_same = false;
                break;
            }
        }
        if (all_same) continue;
        // find the odd one out (the total that differs from the majority)
        var counts: std.AutoHashMap(i64, usize) = .init(arena);
        for (n.children.items) |c| {
            const g = try counts.getOrPut(totals[c]);
            if (g.found_existing) {
                g.value_ptr.* += 1;
            } else {
                g.value_ptr.* = 1;
            }
        }
        var majority: i64 = first;
        var max_count: usize = 0;
        var it = counts.iterator();
        while (it.next()) |e| {
            if (e.value_ptr.* > max_count) {
                max_count = e.value_ptr.*;
                majority = e.key_ptr.*;
            }
        }
        var odd_idx: ?usize = null;
        for (n.children.items) |c| {
            if (totals[c] != majority) odd_idx = c;
        }
        const v = odd_idx.?;
        // the odd child must itself be balanced (its own children uniform)
        const vchildren = nodes.items[v].children.items;
        var v_balanced = true;
        if (vchildren.len >= 2) {
            const vfirst = totals[vchildren[0]];
            for (vchildren) |c| {
                if (totals[c] != vfirst) {
                    v_balanced = false;
                    break;
                }
            }
        }
        if (v_balanced) {
            answer = nodes.items[v].weight + (majority - totals[v]);
            found = true;
            // keep the deepest: later matches overwrite, all give the same
            // delta, but prefer the last (deepest-ish) one
        }
    }

    var stdout_buffer: [128]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    if (found) {
        try stdout_writer.interface.print("{s}\n{d}\n", .{ nodes.items[root].name, answer });
    } else {
        try stdout_writer.interface.print("{s}\n0\n", .{nodes.items[root].name});
    }
    try stdout_writer.interface.flush();
}
