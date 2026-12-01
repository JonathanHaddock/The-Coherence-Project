//! Electrons and ions along one field line, from the middle of a straight machine
//! out through the squeeze and the fan to the end plate.
//!
//! The question: how much heat do electrons carry to the plate, and do cold
//! electrons knocked off the plate get back into the plasma? The answer sets how
//! hot electrons can stay.
//!
//! Method: one-dimensional particle simulation along the field line. Each
//! particle has a position along the line, a speed along it, and a fixed amount
//! of spiral (its spiral energy grows with the field, so the squeeze pushes it
//! back). The electric field along the line is solved from the particles' charge
//! every step, inside a tube that widens where the field weakens. Nothing is
//! assumed about the voltage drops: they come out of the particles.
//!
//! Geometry (distances in screening lengths at the middle):
//!   s = 0 .. mid_len    middle (field 1), symmetric about s = 0
//!   rising to the squeeze peak `squeeze` at s = mid_len
//!   s = mid_len .. +fan_len  field falls to squeeze / expansion at the plate
//! A source near the middle keeps adding fresh plasma at a fixed electron heat
//! (the "electron heat from the source", 1 in these units).
//!
//! Plate: absorbs what hits it. Each electron that hits may bounce back
//! (backscatter) or knock out cold electrons (yield). A yield near or above 1 is
//! the danger case: the voltage layer at the plate can collapse.
//!
//! Units: lengths in screening lengths, times in 1/(electron plasma frequency),
//! speeds in electron thermal speed, energies in source electron heat, masses in
//! electron masses. Ions are 100 electron masses (stated in the output).
//! Deterministic.

const std = @import("std");

pub const Params = struct {
    mass_i: f64 = 100,
    t_ion: f64 = 1, // ion heat at the source (units of electron heat)
    mid_len: f64 = 400,
    fan_len: f64 = 800,
    squeeze: f64 = 4,
    expansion: f64 = 30, // squeeze field / plate field
    yield: f64 = 0, // cold electrons knocked out per electron hitting the plate
    backscatter: f64 = 0, // share of electrons that bounce off the plate
    second_e: f64 = 0.01, // energy of knocked-out electrons
    source_rate: f64 = 4, // new ion-electron pairs per unit time
    source_len: f64 = 200,
    per_unit: f64 = 400, // macro-particles per unit density x length at the middle
    dt: f64 = 0.2,
    steps: usize = 80000,
    average_from: f64 = 0.6, // share of the run after which to average results
    // Collisions in the middle (s < mid_len / 2), where the real plasma is dense:
    // electrons get their direction scrambled at nu_e and their energy reset to the
    // source heat at nu_e / 10; ions get direction scrambled at nu_e / 10.
    nu_e: f64 = 0.05,
    // free_te: collisions share energy among middle electrons (reset to the
    // electrons' own current heat) instead of resetting to the source heat, so the
    // middle electron heat can drop if cold plate electrons get in.
    free_te: bool = false,
    print_profile: bool = false,
};

pub const Result = struct {
    // potentials relative to the middle, in source electron heat (positive = lower than middle)
    drop_total: f64, // middle -> plate
    drop_squeeze: f64, // middle -> squeeze peak
    drop_fan: f64, // squeeze peak -> plate
    energy_per_pair: f64, // energy reaching the plate per ion arriving, in source electron heat
    electron_share: f64, // share of that carried by electrons
    te_mid: f64, // electron heat in the middle / source
    secondaries_in: f64, // share of knocked-out electrons that get back past the squeeze into the middle
    density_mid: f64,
    ions_now: usize,
    electrons_now: usize,
};

const Pt = struct { s: f64, v: f64, mu: f64 };

fn scramble(a: u64, b: u64) f64 {
    var z: u64 = a *% 0x9E3779B97F4A7C15 +% b *% 0xD1B54A32D192ED03 +% 0x632BE59BD9B4E019;
    z = (z ^ (z >> 30)) *% 0xBF58476D1CE4E5B9;
    z = (z ^ (z >> 27)) *% 0x94D049BB133111EB;
    z ^= z >> 31;
    return @as(f64, @floatFromInt(z >> 11)) * (1.0 / 9007199254740992.0);
}

fn normal(u_in: f64) f64 {
    const u = std.math.clamp(u_in, 1e-9, 1 - 1e-9);
    const t = if (u < 0.5) @sqrt(-2 * @log(u)) else @sqrt(-2 * @log(1 - u));
    const num = 2.515517 + 0.802853 * t + 0.010328 * t * t;
    const den = 1 + 1.432788 * t + 0.189269 * t * t + 0.001308 * t * t * t;
    const x = t - num / den;
    return if (u < 0.5) -x else x;
}

const Geo = struct {
    p: Params,
    fn b(g: Geo, s: f64) f64 {
        const lm = g.p.mid_len;
        if (s <= lm) {
            const x = @sin(0.5 * std.math.pi * s / lm);
            return 1 + (g.p.squeeze - 1) * x * x;
        }
        const u = @min(1.0, (s - lm) / g.p.fan_len);
        const x = @sin(0.5 * std.math.pi * u);
        return g.p.squeeze / (1 + (g.p.expansion - 1) * x * x);
    }
    fn db(g: Geo, s: f64) f64 {
        const lm = g.p.mid_len;
        if (s <= lm) {
            return (g.p.squeeze - 1) * 0.5 * std.math.pi / lm * @sin(std.math.pi * s / lm);
        }
        const u = @min(1.0, (s - lm) / g.p.fan_len);
        const x = @sin(0.5 * std.math.pi * u);
        const d = 1 + (g.p.expansion - 1) * x * x;
        const dd = (g.p.expansion - 1) * 0.5 * std.math.pi / g.p.fan_len * @sin(std.math.pi * u);
        return -g.p.squeeze * dd / (d * d);
    }
    fn len(g: Geo) f64 {
        return g.p.mid_len + g.p.fan_len;
    }
};

pub fn run(gpa: std.mem.Allocator, p: Params) !Result {
    const g = Geo{ .p = p };
    const ls = g.len();
    const ncell: usize = @intFromFloat(@ceil(ls));
    const w = 1.0 / p.per_unit;

    var ions: std.ArrayList(Pt) = .empty;
    defer ions.deinit(gpa);
    var els: std.ArrayList(Pt) = .empty;
    defer els.deinit(gpa);

    const area = try gpa.alloc(f64, ncell + 1); // tube cross-section ~ 1 / field
    defer gpa.free(area);
    const bnode = try gpa.alloc(f64, ncell + 1);
    defer gpa.free(bnode);
    const dbnode = try gpa.alloc(f64, ncell + 1);
    defer gpa.free(dbnode);
    for (0..ncell + 1) |j| {
        const s = @min(ls, @as(f64, @floatFromInt(j)));
        bnode[j] = g.b(s);
        dbnode[j] = g.db(s);
        area[j] = 1 / bnode[j];
    }
    const q = try gpa.alloc(f64, ncell + 1);
    defer gpa.free(q);
    const ef = try gpa.alloc(f64, ncell + 1);
    defer gpa.free(ef);
    const phi_acc = try gpa.alloc(f64, ncell + 1);
    defer gpa.free(phi_acc);
    @memset(phi_acc, 0);
    var phi_n: f64 = 0;

    const j_mid: usize = @intFromFloat(@round(p.mid_len));
    var src_acc: f64 = 0;
    var src_count: u64 = 0;

    // averaged diagnostics
    var e_plate_i: f64 = 0;
    var e_plate_e: f64 = 0;
    var n_plate_i: f64 = 0;
    var sec_made: f64 = 0;
    var sec_in: f64 = 0;
    var te_acc: f64 = 0;
    var te_n: f64 = 0;
    var dens_acc: f64 = 0;

    const avg_start: usize = @intFromFloat(p.average_from * @as(f64, @floatFromInt(p.steps)));
    var te_now: f64 = 1;
    const vti = @sqrt(p.t_ion / p.mass_i);

    for (0..p.steps) |step| {
        const averaging = step >= avg_start;
        // ---- current middle electron heat (for free_te)
        if (p.free_te and step % 50 == 0) {
            var ke: f64 = 0;
            var n: f64 = 0;
            for (els.items) |a| {
                if (a.s < 0.5 * p.mid_len) {
                    ke += 0.5 * a.v * a.v + a.mu * g.b(a.s);
                    n += 1;
                }
            }
            if (n > 10) te_now = ke / n / 1.5;
        }
        // ---- collisions in the middle
        {
            const zone = 0.5 * p.mid_len;
            const pe = p.nu_e * p.dt;
            for (els.items, 0..) |*a, idx| {
                if (a.s >= zone) continue;
                const u = scramble(@as(u64, step) *% 2654435761 +% idx, 21);
                if (u >= pe) continue;
                const bs = g.b(a.s);
                const k = @as(u64, step) *% 40503 +% idx;
                var energy = 0.5 * a.v * a.v + a.mu * bs;
                if (scramble(k, 22) < 0.1) {
                    const x1 = normal(scramble(k, 23));
                    const x2 = normal(scramble(k, 24));
                    const x3 = normal(scramble(k, 25));
                    energy = 0.5 * (x1 * x1 + x2 * x2 + x3 * x3) * (if (p.free_te) te_now else 1.0);
                }
                const c = 2 * scramble(k, 26) - 1; // new direction: cos of pitch angle, uniform
                const sp = @sqrt(2 * energy);
                a.v = sp * c;
                a.mu = 0.5 * sp * sp * (1 - c * c) / bs;
                if (a.mu == 0) a.mu = 1e-18;
            }
            const pi_ = 0.1 * pe;
            for (ions.items, 0..) |*a, idx| {
                if (a.s >= zone) continue;
                const k = @as(u64, step) *% 69069 +% idx;
                if (scramble(k, 31) >= pi_) continue;
                const bs = g.b(a.s);
                const energy = 0.5 * p.mass_i * a.v * a.v + a.mu * bs;
                const c = 2 * scramble(k, 32) - 1;
                const sp = @sqrt(2 * energy / p.mass_i);
                a.v = sp * c;
                a.mu = 0.5 * p.mass_i * sp * sp * (1 - c * c) / bs;
            }
        }
        // ---- source: fresh pairs near the middle, heat 1 (electrons) and t_ion (ions)
        src_acc += p.source_rate * p.dt;
        while (src_acc >= 1) : (src_acc -= 1) {
            src_count += 1;
            const s = p.source_len * scramble(src_count, 1);
            const bs = g.b(s);
            const ve_par = normal(scramble(src_count, 2));
            const ve_p1 = normal(scramble(src_count, 3));
            const ve_p2 = normal(scramble(src_count, 4));
            try els.append(gpa, .{ .s = s, .v = ve_par, .mu = 0.5 * (ve_p1 * ve_p1 + ve_p2 * ve_p2) / bs });
            const vi_par = vti * normal(scramble(src_count, 5));
            const vi_p1 = vti * normal(scramble(src_count, 6));
            const vi_p2 = vti * normal(scramble(src_count, 7));
            try ions.append(gpa, .{ .s = s, .v = vi_par, .mu = 0.5 * p.mass_i * (vi_p1 * vi_p1 + vi_p2 * vi_p2) / bs });
        }

        // ---- field: charge in each cell; in a widening tube, area x field = charge enclosed
        @memset(q, 0);
        for (ions.items) |a| depositQ(q, a.s, w);
        for (els.items) |a| depositQ(q, a.s, -w);
        var acc: f64 = 0;
        for (0..ncell + 1) |j| {
            acc += q[j];
            ef[j] = acc / area[j];
        }
        if (averaging and step % 20 == 0) {
            var phi: f64 = 0;
            phi_acc[0] += 0;
            for (1..ncell + 1) |j| {
                phi -= 0.5 * (ef[j] + ef[j - 1]);
                phi_acc[j] += phi;
            }
            phi_n += 1;
        }

        // ---- push ions
        var i: usize = 0;
        while (i < ions.items.len) {
            const a = &ions.items[i];
            const e = interp(ef, a.s);
            const dbv = interp(dbnode, a.s);
            a.v += (e - a.mu * dbv) / p.mass_i * p.dt;
            a.s += a.v * p.dt;
            if (a.s < 0) {
                a.s = -a.s;
                a.v = -a.v;
            }
            if (a.s >= ls) {
                if (averaging) {
                    e_plate_i += 0.5 * p.mass_i * a.v * a.v + a.mu * g.b(ls);
                    n_plate_i += 1;
                }
                _ = ions.swapRemove(i);
                continue;
            }
            i += 1;
        }
        // ---- push electrons
        i = 0;
        const ns = els.items.len;
        _ = ns;
        while (i < els.items.len) {
            const a = &els.items[i];
            const e = interp(ef, a.s);
            const dbv = interp(dbnode, a.s);
            const was_out = a.s > p.mid_len;
            a.v += (-e - a.mu * dbv) * p.dt;
            a.s += a.v * p.dt;
            if (a.s < 0) {
                a.s = -a.s;
                a.v = -a.v;
            }
            // knocked-out electrons start with exactly zero spiral; count the first time
            // one gets back past the squeeze into the middle, then mark it
            if (a.mu == 0 and was_out and a.s <= p.mid_len) {
                if (averaging) sec_in += 1;
                a.mu = 1e-18;
            }
            if (a.s >= ls) {
                const ke = 0.5 * a.v * a.v + a.mu * g.b(ls);
                const u = scramble(@as(u64, step) *% 1000003 +% i, 11);
                if (u < p.backscatter) {
                    // bounces back with most of its energy, direction along the line reversed
                    a.s = 2 * ls - a.s;
                    a.v = -@abs(a.v) * 0.9;
                    if (averaging) e_plate_e += 0.19 * ke;
                    i += 1;
                    continue;
                }
                if (averaging) e_plate_e += ke;
                // knocked-out cold electrons: only electrons that hit with real energy
                // knock any out (slow electrons falling back onto the plate don't)
                const ysum = if (ke > 10 * p.second_e) p.yield else 0;
                const whole: usize = @intFromFloat(@floor(ysum));
                const frac = ysum - @floor(ysum);
                var nnew = whole;
                if (scramble(@as(u64, step) *% 7919 +% i, 13) < frac) nnew += 1;
                _ = els.swapRemove(i);
                for (0..nnew) |k| {
                    const vs = @sqrt(2 * p.second_e) * (0.5 + 0.5 * scramble(@as(u64, step) +% k, i));
                    try els.append(gpa, .{ .s = ls - 1e-6, .v = -vs, .mu = 0 });
                    if (averaging) sec_made += 1;
                    if (averaging) e_plate_e -= p.second_e;
                }
                continue;
            }
            i += 1;
        }

        // ---- electron heat and density in the middle
        if (averaging and step % 50 == 0) {
            var ke: f64 = 0;
            var n: f64 = 0;
            for (els.items) |a| {
                if (a.s < 0.25 * p.mid_len) {
                    ke += 0.5 * a.v * a.v + a.mu * g.b(a.s);
                    n += 1;
                }
            }
            if (n > 0) {
                te_acc += ke / n / 1.5;
                te_n += 1;
                dens_acc += n * w / (0.25 * p.mid_len);
            }
        }
    }

    if (p.print_profile and phi_n > 0) {
        // densities at the end of the run (ions, electrons per unit length / area)
        const ni = try gpa.alloc(f64, ncell + 1);
        defer gpa.free(ni);
        const ne = try gpa.alloc(f64, ncell + 1);
        defer gpa.free(ne);
        @memset(ni, 0);
        @memset(ne, 0);
        for (ions.items) |a| depositQ(ni, a.s, w);
        for (els.items) |a| depositQ(ne, a.s, w);
        std.debug.print("     s     field   phi(T)    n_ion     n_e\n", .{});
        var j: usize = 0;
        while (j <= ncell) : (j += 100) {
            // smooth densities over 21 cells, divide by area
            var si: f64 = 0;
            var se: f64 = 0;
            var cnt: f64 = 0;
            var k: usize = if (j >= 10) j - 10 else 0;
            while (k <= @min(ncell, j + 10)) : (k += 1) {
                si += ni[k] / area[k];
                se += ne[k] / area[k];
                cnt += 1;
            }
            std.debug.print("  {d:>5} {d:>7.3} {d:>8.2} {d:>9.4} {d:>9.4}\n", .{ j, bnode[j], -phi_acc[j] / phi_n, si / cnt, se / cnt });
        }
    }
    const phi_mid = 0.0;
    const phi_sq = if (phi_n > 0) phi_acc[j_mid] / phi_n else 0;
    const phi_pl = if (phi_n > 0) phi_acc[ncell] / phi_n else 0;
    const e_total = e_plate_i + e_plate_e;
    return .{
        .drop_total = phi_mid - phi_pl,
        .drop_squeeze = phi_mid - phi_sq,
        .drop_fan = phi_sq - phi_pl,
        .energy_per_pair = if (n_plate_i > 0) e_total / n_plate_i else 0,
        .electron_share = if (e_total > 0) e_plate_e / e_total else 0,
        .te_mid = if (te_n > 0) te_acc / te_n else 0,
        .secondaries_in = if (sec_made > 0) sec_in / sec_made else 0,
        .density_mid = if (te_n > 0) dens_acc / te_n else 0,
        .ions_now = ions.items.len,
        .electrons_now = els.items.len,
    };
}

inline fn depositQ(q: []f64, s: f64, c: f64) void {
    const n = q.len - 1;
    const x = @min(@max(s, 0), @as(f64, @floatFromInt(n)) - 1e-9);
    const j: usize = @intFromFloat(@floor(x));
    const f = x - @floor(x);
    q[j] += c * (1 - f);
    q[j + 1] += c * f;
}

inline fn interp(a: []const f64, s: f64) f64 {
    const n = a.len - 1;
    const x = @min(@max(s, 0), @as(f64, @floatFromInt(n)) - 1e-9);
    const j: usize = @intFromFloat(@floor(x));
    const f = x - @floor(x);
    return a[j] * (1 - f) + a[j + 1] * f;
}

test "field profile: 1 in the middle, squeeze at the peak, squeeze/expansion at the plate" {
    const g = Geo{ .p = .{ .squeeze = 4, .expansion = 30 } };
    try std.testing.expectApproxEqAbs(1.0, g.b(0), 1e-12);
    try std.testing.expectApproxEqAbs(4.0, g.b(g.p.mid_len), 1e-9);
    try std.testing.expectApproxEqRel(4.0 / 30.0, g.b(g.len()), 1e-9);
    // slope matches a finite difference
    const s = 900.0;
    const fd = (g.b(s + 1e-4) - g.b(s - 1e-4)) / 2e-4;
    try std.testing.expectApproxEqRel(fd, g.db(s), 1e-5);
}

test "a spiraling electron bounces off the squeeze with no electric field" {
    const g = Geo{ .p = .{} };
    // electron in the middle, spiral energy 0.9, along-line energy 0.1: squeeze 4 turns it back
    var pt = Pt{ .s = 0, .v = @sqrt(0.2), .mu = 0.9 };
    var max_s: f64 = 0;
    for (0..20000) |_| {
        pt.v += (-pt.mu * g.db(pt.s)) * 0.2;
        pt.s += pt.v * 0.2;
        if (pt.s < 0) {
            pt.s = -pt.s;
            pt.v = -pt.v;
        }
        max_s = @max(max_s, pt.s);
    }
    try std.testing.expect(max_s < g.p.mid_len);
}
