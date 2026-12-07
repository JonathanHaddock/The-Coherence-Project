//! Two grids (December 7, 2026): our space and a black-hole surface.
//!
//! RULE CHOICE 19 (two grids): grid A is our space, running handoff rules
//!   (rules 14-16; alone it dies within ~20 ticks). Grid B is the surface of a
//!   black hole, running its own origin engine (pixel rules + region flashes).
//!   B never reads A.
//! RULE CHOICE 20 (pairing): pixel i of A is entangled with pixel i of B,
//!   from the start (the Big Bang pairing).
//! RULE CHOICE 21 (fall): a B pixel flashing = its partner reaching the
//!   singularity.
//! RULE CHOICE 22 (singularity tick): the singularity handles everything that
//!   arrived, all at once, on the next tick. Each A pixel whose partner
//!   arrived flashes then. If it is a down pixel (1 filled cell), the flash is
//!   a beta decay: it fills the empty cell most of its neighbours have filled
//!   (lowest index on ties), d -> u, electron + neutrino carried off.
//!   Then A's own handoff rules pass the change on.
//! A pixel whose partner never arrives is persistent matter.
//!
//! Revision after first run (logged): every partner arrived within a few
//! ticks, because B's pixels flash every few ticks, so nothing persisted and
//! the gap test had nothing to measure.
//! RULE CHOICE 23 (one fall): a partner falls once and is gone; its A pixel
//!   gets one singularity flash, ever. Decay is a one-time event, so the test
//!   is the survival curve: chance per tick that a still-paired particle loses
//!   its partner (flat = decay).
//! RULE CHOICE 24 (what counts as falling), compared both ways:
//!   any   = any B flash;
//!   vacuum = only a B region flash (colour or weak), a whole patch going at once.

const std = @import("std");
const px = @import("pixel.zig");
const ho = @import("handoff.zig");
const inst = @import("instanton.zig");

pub const n = px.n;

pub const Config = struct {
    b_display: px.Display = .one_cell,
    b_weak: bool = true,
    vacuum_only: bool = false,
    seed: u64 = 20261110,
};

pub const Run = struct {
    a: ho.Grid = .{},
    b: px.Grid = undefined,
    bw: inst.Weak = .{},
    cs: inst.Stats = .{},
    ws: inst.WeakStats = .{},
    waiting: [n]bool = @splat(false),
    ever: [n]bool = @splat(false),
    trig_last: [n]i64 = @splat(-1),
    trig_beta_gaps: [ho.hist_len]u64 = @splat(0),
    trig_betas: u64 = 0,
    arrivals: u64 = 0,
    fell: [n]bool = @splat(false),
    fall_hist: [4096]u32 = @splat(0), // falls per tick (first 4096 ticks)
    cfg: Config = .{},

    pub fn init(r: *Run, cfg: Config) void {
        r.* = .{ .cfg = cfg };
        ho.all_start = false;
        ho.landing = false;
        ho.partner = false;
        r.a.init(cfg.seed);
        r.a.firing = @splat(false); // A gets no kick of its own
        r.b = px.Grid.initWith(.{ .display = cfg.b_display, .seed = cfg.seed ^ 0xB1AC4 });
        r.bw.init(cfg.seed ^ 0xB1AC4);
    }

    pub fn tick(r: *Run, t: i64, record: bool) void {
        // singularity: everything that arrived last tick is handled now
        for (0..n) |i| {
            if (!r.waiting[i]) continue;
            r.waiting[i] = false;
            r.ever[i] = true;
            r.a.firing[i] = true;
            const p = r.a.pat[i];
            if (@popCount(p) != 1) continue;
            var votes = [3]u8{ 0, 0, 0 };
            for (px.Grid.neighbors(i)) |j| for (0..3) |c| {
                if (r.a.pat[j] & (@as(u3, 1) << @intCast(c)) != 0) votes[c] += 1;
            };
            var best: ?usize = null;
            for (0..3) |c| {
                if (p & (@as(u3, 1) << @intCast(c)) != 0) continue;
                if (best == null or votes[c] > votes[best.?]) best = c;
            }
            r.a.pat[i] |= @as(u3, 1) << @intCast(best.?);
            r.trig_betas += 1;
            if (record and r.trig_last[i] >= 0)
                r.trig_beta_gaps[@min(@as(usize, @intCast(t - r.trig_last[i])), ho.hist_len - 1)] += 1;
            r.trig_last[i] = t;
        }
        _ = r.a.tick(t, record);

        // black-hole surface runs its own engine
        _ = r.b.tick(t, if (t == 0) @as(?usize, n / 2) else null);
        inst.regionPass(&r.b, t, &r.cs);
        if (r.cfg.b_weak) inst.weakPass(&r.b, &r.bw, t, &r.ws);
        for (0..n) |i| {
            if (r.fell[i] or r.b.px[i].last_flash != t) continue;
            if (r.cfg.vacuum_only and r.b.fired[i]) continue; // ordinary flash, not a region flash
            r.fell[i] = true;
            r.waiting[i] = true;
            r.arrivals += 1;
            if (t < r.fall_hist.len) r.fall_hist[@intCast(t)] += 1;
        }
    }

    pub fn persistent(r: *const Run) usize {
        var c: usize = 0;
        for (r.ever) |e| {
            if (!e) c += 1;
        }
        return c;
    }
};
