//! Handoff mode (December 7, 2026): information passes all at once.
//!
//! RULE CHOICE 14 (no build-up): a pixel holds no counters. A flash is one
//!   whole handoff: the pixel shows its pattern to its 4 neighbours.
//! RULE CHOICE 15 (receive): in a tick, a receiver counts, per cell, how many
//!   senders differ from it on that cell. If one cell has strictly the most,
//!   it flips that cell and flashes next tick (passes it on). If cells tie or
//!   nothing differs, nothing happens (no need, no flash).
//! RULE CHOICE 16 (beta decay): a flip that fills a cell of a down pixel
//!   (1 filled -> 2 filled) is a beta decay, d -> u, with an electron and a
//!   neutrino carried off (charge -1/3 -> +2/3 + (-1) + 0). Only these events
//!   are used for the decay-timing test.
//! RULE CHOICE 17 (landing room, from bare rhenium-187): a flip that fills
//!   cell c only happens if some neighbour has cell c empty, somewhere for
//!   the handed-off information to land. Otherwise nothing happens.
//! RULE CHOICE 18 (distant partner): each pixel is paired with the pixel at
//!   the opposite point of the torus (half the grid away on both axes), which
//!   its neighbours can't see. A flip on cell c only happens if the partner
//!   also differs from the pixel on cell c. Hidden, non-local input.
//! Deterministic; seeded start; one kick at the centre (or all start).

const std = @import("std");
const px = @import("pixel.zig");

pub const side = px.side;
pub const n = px.n;
pub const hist_len = 64;
/// Start: false = one kick at the centre; true = every pixel flashes at t=0.
pub var all_start: bool = false;
pub var landing: bool = false;
pub var partner: bool = false;

pub fn partnerOf(i: usize) usize {
    const x = (i % side + side / 2) % side;
    const y = (i / side + side / 2) % side;
    return y * side + x;
}

pub const Grid = struct {
    pat: [n]u3 = undefined,
    firing: [n]bool = @splat(false),
    last_flash: [n]i64 = @splat(-1),
    last_beta: [n]i64 = @splat(-1),
    flash_gaps: [hist_len]u64 = @splat(0),
    beta_gaps: [hist_len]u64 = @splat(0),
    betas: u64 = 0,
    flashes: u64 = 0,
    charge_drift: i64 = 0,

    pub fn init(self: *Grid, seed: u64) void {
        self.* = .{};
        var s = seed;
        for (&self.pat) |*p| {
            s ^= s << 13;
            s ^= s >> 7;
            s ^= s << 17;
            p.* = @truncate(s);
        }
        self.firing = @splat(all_start);
        self.firing[n / 2] = true;
    }

    /// Returns number of flashes this tick.
    pub fn tick(g: *Grid, t: i64, record: bool) u32 {
        var diff: [n][3]u8 = @splat(.{ 0, 0, 0 });
        var count: u32 = 0;
        for (0..n) |i| {
            if (!g.firing[i]) continue;
            count += 1;
            if (record and g.last_flash[i] >= 0)
                g.flash_gaps[@min(@as(usize, @intCast(t - g.last_flash[i])), hist_len - 1)] += 1;
            g.last_flash[i] = t;
            for (px.Grid.neighbors(i)) |j| {
                const d = g.pat[i] ^ g.pat[j];
                for (0..3) |c| if (d & (@as(u3, 1) << @intCast(c)) != 0) {
                    diff[j][c] += 1;
                };
            }
        }
        g.flashes += count;
        g.firing = @splat(false);
        for (0..n) |j| {
            const d = diff[j];
            var best: usize = 0;
            for (1..3) |c| if (d[c] > d[best]) {
                best = c;
            };
            if (d[best] == 0) continue;
            var unique = true;
            for (0..3) |c| if (c != best and d[c] == d[best]) {
                unique = false;
            };
            if (!unique) continue;
            const bit = @as(u3, 1) << @intCast(best);
            if (partner and (g.pat[partnerOf(j)] ^ g.pat[j]) & bit == 0) continue;
            if (landing and g.pat[j] & bit == 0) {
                var room = false;
                for (px.Grid.neighbors(j)) |k| {
                    if (g.pat[k] & bit == 0) room = true;
                }
                if (!room) continue;
            }
            const before = g.pat[j];
            g.pat[j] ^= @as(u3, 1) << @intCast(best);
            g.firing[j] = true;
            if (@popCount(before) == 1 and @popCount(g.pat[j]) == 2) {
                // beta decay: quark charge change is carried by e + nu
                g.charge_drift += (px.chargeThirds(g.pat[j]) - px.chargeThirds(before)) + px.chargeThirds(0b111) + px.chargeThirds(0b000);
                g.betas += 1;
                if (record and g.last_beta[j] >= 0)
                    g.beta_gaps[@min(@as(usize, @intCast(t - g.last_beta[j])), hist_len - 1)] += 1;
                g.last_beta[j] = t;
            }
        }
        return count;
    }
};
