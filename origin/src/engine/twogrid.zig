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
//!
//! RULE CHOICE 25 (core share, Dec 7): the singularity is one size and
//!   processes a fixed SHARE of what is available each tick.
//!   Available = still paired, holding unresolved mismatch (conserved share
//!   > 0) on the surface. Locked partners (no mismatch) are not available.
//!   Each tick the core takes share x available (fractional part carried to
//!   the next tick). It picks by state only: most mismatch first, lower
//!   index on ties. Never by waiting time. Taken partners fall once; the A
//!   particle decays next tick (rule 22). The share is unknown, so it is swept.
//! RULE CHOICE 26 (inflow, Dec 7): new material keeps falling onto the
//!   surface at a steady rate: each tick, `inflow` units land, each on one
//!   surface pixel, showing one pattern (section 5 receive: matches
//!   reinforce, mismatches add memory). Where it lands and what it shows come
//!   from a separate deterministic sequence (xorshift) that neither grid can
//!   read: the outside source. The rate is unknown, so it is swept.

const std = @import("std");
const px = @import("pixel.zig");
const ho = @import("handoff.zig");
const inst = @import("instanton.zig");

pub const n = px.n;

pub const Config = struct {
    b_display: px.Display = .one_cell,
    b_weak: bool = true,
    vacuum_only: bool = false,
    core_share: f64 = 0, // > 0 switches on rule 25
    inflow: u32 = 0, // rule 26: units landing on the surface per tick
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
    carry: f64 = 0,
    start_pat: [n]u3 = undefined,
    type_falls: [8]u64 = @splat(0),
    type_exposure: [8]u64 = @splat(0), // ticks spent still paired
    avail_sum: u64 = 0,
    src: u64 = 0x1F1F0,
    cfg: Config = .{},

    pub fn init(r: *Run, cfg: Config) void {
        r.* = .{ .cfg = cfg };
        r.src ^= cfg.seed *% 0x9E3779B97F4A7C15;
        ho.all_start = false;
        ho.landing = false;
        ho.partner = false;
        r.a.init(cfg.seed);
        r.a.firing = @splat(false); // A gets no kick of its own
        r.start_pat = r.a.pat;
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

        // black-hole surface runs its own engine, fed by steady inflow
        for (0..r.cfg.inflow) |_| {
            r.src ^= r.src << 13;
            r.src ^= r.src >> 7;
            r.src ^= r.src << 17;
            const at: usize = @intCast(r.src % n);
            r.b.px[at].receive(@truncate(r.src >> 32));
        }
        _ = r.b.tick(t, if (t == 0) @as(?usize, n / 2) else null);
        inst.regionPass(&r.b, t, &r.cs);
        if (r.cfg.b_weak) inst.weakPass(&r.b, &r.bw, t, &r.ws);
        for (0..n) |i| {
            if (!r.fell[i]) r.type_exposure[r.start_pat[i]] += 1;
        }
        if (r.cfg.core_share > 0) {
            r.coreTake(t);
            return;
        }
        for (0..n) |i| {
            if (r.fell[i] or r.b.px[i].last_flash != t) continue;
            if (r.cfg.vacuum_only and r.b.fired[i]) continue; // ordinary flash, not a region flash
            r.fell[i] = true;
            r.waiting[i] = true;
            r.arrivals += 1;
            if (t < r.fall_hist.len) r.fall_hist[@intCast(t)] += 1;
        }
    }

    var avail_idx: [n]u16 = undefined;

    fn coreTake(r: *Run, t: i64) void {
        var m: usize = 0;
        for (0..n) |i| {
            if (r.fell[i] or r.b.px[i].memoryTotal() == 0) continue;
            avail_idx[m] = @intCast(i);
            m += 1;
        }
        r.avail_sum += m;
        r.carry += @as(f64, @floatFromInt(m)) * r.cfg.core_share;
        var take: usize = @intFromFloat(@floor(r.carry));
        if (take > m) take = m;
        r.carry -= @floatFromInt(take);
        const Ctx = struct {
            b: *const px.Grid,
            fn more(ctx: @This(), x: u16, y: u16) bool {
                const mx = ctx.b.px[x].memoryTotal();
                const my = ctx.b.px[y].memoryTotal();
                return if (mx != my) mx > my else x < y;
            }
        };
        std.sort.pdq(u16, avail_idx[0..m], Ctx{ .b = &r.b }, Ctx.more);
        for (avail_idx[0..take]) |i| {
            r.fell[i] = true;
            r.waiting[i] = true;
            r.arrivals += 1;
            r.type_falls[r.start_pat[i]] += 1;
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
