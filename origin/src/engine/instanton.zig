//! Region flash (vacuum flash / instanton), December 7, 2026.
//!
//! RULE CHOICE 5 (colour wheel): the three colour cells (r, g, b) are read as
//!   a three-step wheel. One step turns r->g->b (bit i moves to bit i+1).
//!   A step keeps the filled-cell count, so charge and matter count cannot
//!   change. Patterns 000 and 111 have no position on the wheel.
//! RULE CHOICE 6 (region): a region is a connected set of two or more pixels
//!   showing the same pattern, a pattern with a wheel position.
//! RULE CHOICE 7 (trigger): a region flashes as one when none of its pixels is
//!   ready alone but its conserved share, summed over the region, reaches the
//!   same threshold of 3. Unresolved mismatch held by the whole region, one
//!   pixel's worth.
//! RULE CHOICE 8 (direction): the region turns the way that leaves fewer
//!   mismatched cells across its border (fills need). Tie: forward.
//! RULE CHOICE 9 (effect): every pixel in the region turns one step, the
//!   summed conserved share is released as the neutrino flash, memory clears,
//!   and border pixels show the new pattern to outside neighbours. The twist
//!   ledger moves by the direction (+1 or -1).
//!
//! No new number: the only count used is the existing threshold of 3.

const std = @import("std");
const px = @import("pixel.zig");

const n = px.n;

pub fn rotate(p: u3, dir: i8) u3 {
    const v: u8 = p;
    const r = if (dir > 0) (v << 1) | (v >> 2) else (v >> 1) | (v << 2);
    return @truncate(r & 7);
}

pub fn onWheel(p: u3) bool {
    const c = @popCount(p);
    return c == 1 or c == 2;
}

pub fn totalCharge(g: *const px.Grid) i64 {
    var q: i64 = 0;
    for (g.px) |p| q += px.chargeThirds(p.pattern);
    return q;
}

pub const Stats = struct {
    region_flashes: u64 = 0,
    pixels_turned: u64 = 0,
    twist: i64 = 0,
    neutrino: u64 = 0,
    charge_drift: i64 = 0, // must stay 0
    ties: u64 = 0, // border mismatch equal both ways; forward taken
};

var rid: [n]u32 = undefined;
var members: [n]u16 = undefined;

/// One pass of region flashes, run after the ordinary tick.
pub fn regionPass(g: *px.Grid, t: i64, st: *Stats) void {
    const q0 = totalCharge(g);
    rid = @splat(0);
    var next_id: u32 = 0;
    for (0..n) |seed| {
        if (rid[seed] != 0 or !onWheel(g.px[seed].pattern)) continue;
        next_id += 1;
        const id = next_id;
        const pat = g.px[seed].pattern;
        // gather the region (members doubles as the BFS queue)
        var m: usize = 0;
        members[0] = @intCast(seed);
        rid[seed] = id;
        m = 1;
        var head: usize = 0;
        while (head < m) : (head += 1) {
            for (px.Grid.neighbors(members[head])) |j| {
                if (rid[j] == 0 and g.px[j].pattern == pat) {
                    rid[j] = id;
                    members[m] = @intCast(j);
                    m += 1;
                }
            }
        }
        if (m < 2) continue;

        var share: u32 = 0;
        var any_ready = false;
        for (members[0..m]) |i| {
            share += g.px[i].memoryTotal();
            if (g.px[i].ready()) any_ready = true;
        }
        if (any_ready or share < px.threshold) continue;

        // direction: fewer mismatched cells across the border
        const fwd = rotate(pat, 1);
        const back = rotate(pat, -1);
        var mis_f: u32 = 0;
        var mis_b: u32 = 0;
        for (members[0..m]) |i| {
            for (px.Grid.neighbors(i)) |j| {
                if (rid[j] == id) continue;
                mis_f += @popCount(fwd ^ g.px[j].pattern);
                mis_b += @popCount(back ^ g.px[j].pattern);
            }
        }
        if (mis_f == mis_b) st.ties += 1;
        const dir: i8 = if (mis_f <= mis_b) 1 else -1;
        const new = if (dir > 0) fwd else back;

        for (members[0..m]) |i| {
            const p = &g.px[i];
            p.pattern = new;
            p.reinforce = .{ 0, 0, 0 };
            p.conserved = .{ 0, 0, 0 };
            p.flashes += 1;
            p.last_flash = t;
        }
        for (members[0..m]) |i| {
            for (px.Grid.neighbors(i)) |j| {
                if (rid[j] != id) g.px[j].receive(new);
            }
        }
        st.region_flashes += 1;
        st.pixels_turned += m;
        st.twist += dir;
        st.neutrino += share;
    }
    st.charge_drift += totalCharge(g) - q0;
}

test "a wheel step keeps the filled count and three steps return home" {
    for (0..8) |v| {
        const p: u3 = @intCast(v);
        try std.testing.expectEqual(@popCount(p), @popCount(rotate(p, 1)));
        try std.testing.expectEqual(p, rotate(rotate(rotate(p, 1), 1), 1));
        try std.testing.expectEqual(p, rotate(rotate(p, 1), -1));
    }
}

test "r turns to g" {
    try std.testing.expectEqual(@as(u3, 0b010), rotate(0b001, 1));
}
