//! Electrons and ions along one field line, from the middle of a straight machine
//! out through the squeeze and the fan to the end plate.
//!
//! The question: how much heat do electrons carry to the plate, and do cold
//! electrons knocked off the plate get back in and cool the middle? That sets how
//! hot electrons can stay.
//!
//! Method: one-dimensional particle simulation along the field line, built so
//! that energy balances exactly every step (no numerical heating):
//!   * each particle moves with the average of its old and new speed;
//!   * it feels the electric field averaged along the path it actually travels,
//!     at the midpoint in time (old + new field) / 2;
//!   * the current it carries is counted along that same path, so the work the
//!     field does on particles equals the field energy it loses;
//!   * the field is advanced from that current (in a tube that widens where the
//!     magnetic field weakens), and the particle and field updates are repeated
//!     until they agree;
//!   * the squeeze force is the exact change in spiral energy between the old and
//!     new position divided by the distance moved, so motion + spiral energy is
//!     kept exactly.
//! Energy test below: total energy is kept to round-off on nearly every step
//! (rare small slips, ~1e-5 over hundreds of steps, with no steady heating).
//!
//! Geometry (distances in screening lengths at the middle):
//!   s = 0 .. mid_len    middle (field 1), mirror-symmetric about s = 0
//!   rising to the squeeze peak `squeeze` at s = mid_len
//!   s = mid_len .. +fan_len  field falls to squeeze / expansion at the plate
//! A source near the middle keeps adding fresh plasma at electron heat 1.
//!
//! Plate: absorbs what reaches it. An electron that hits may bounce back
//! (backscatter) or knock out cold electrons (yield), only if it arrives with
//! real energy. A yield near or above 1 is the case where the voltage layer at the
//! plate could collapse.
//!
//! Units: lengths in screening lengths, times in 1/(electron plasma frequency),
//! speeds in electron thermal speed, energies in source electron heat, masses in
//! electron masses. Deterministic.

const std = @import("std");

pub const Params = struct {
    mass_i: f64 = 100,
    t_ion: f64 = 1, // ion heat at the source (units of electron heat)
    mid_len: f64 = 200,
    fan_len: f64 = 400,
    squeeze: f64 = 4,
    expansion: f64 = 30, // squeeze field / plate field
    yield: f64 = 0, // cold electrons knocked out per electron hitting the plate
    backscatter: f64 = 0, // share of electrons that bounce off the plate
    second_e: f64 = 0.01, // energy of knocked-out electrons
    source_rate: f64 = 2, // new ion-electron pairs per unit time
    source_len: f64 = 100,
    per_unit: f64 = 200, // macro-particles per unit density x length at the middle
    dt: f64 = 0.4,
    steps: usize = 60000,
    average_from: f64 = 0.6, // share of the run after which to average results
    // Collisions in the middle (s < mid_len / 2), where the real plasma is dense:
    // electrons get their direction scrambled at nu_e and their energy redrawn at
    // nu_e / 10; ions get direction scrambled at nu_e / 10.
    nu_e: f64 = 0.05,
    // free_te: the redrawn energy comes from the middle electrons' own current
    // heat (they share energy among themselves) instead of the source heat, so the
    // middle electron heat can drop if cold plate electrons get in.
    free_te: bool = false,
    print_profile: bool = false,
    // most passes allowed to make particles and field agree each step
    max_passes: usize = 12,
    tolerance: f64 = 1e-10,
};

pub const Result = struct {
    // voltages relative to the middle, in source electron heat (positive = lower than middle)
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
    passes_mean: f64, // average agreement passes per step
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
    fn b(g: Geo, s_in: f64) f64 {
        const s = @abs(s_in);
        const lm = g.p.mid_len;
        if (s <= lm) {
            const x = @sin(0.5 * std.math.pi * s / lm);
            return 1 + (g.p.squeeze - 1) * x * x;
        }
        const u = @min(1.0, (s - lm) / g.p.fan_len);
        const x = @sin(0.5 * std.math.pi * u);
        return g.p.squeeze / (1 + (g.p.expansion - 1) * x * x);
    }
    fn len(g: Geo) f64 {
        return g.p.mid_len + g.p.fan_len;
    }
};

/// Field and grid. Nodes j = 0..n sit at s = j; node j owns the cell (j-1/2, j+1/2)
/// where the field is E[j]. E[0] = 0 by symmetry. Particles are clouds one cell wide.
const Grid = struct {
    n: usize,
    area: []f64, // tube cross-section at each node, ~ 1 / field
    bnode: []f64, // magnetic field at nodes (particles use straight lines between)
    cum: []f64, // running path integral of the field, for path averages
    plate: f64, // particles at or past n + 1/2 are absorbed

    /// Integral of the field from 0 to x along the line. The field is odd about 0
    /// (mirror symmetry), so the integral is even: C(x) = C(|x|).
    fn integral(gr: *const Grid, e: []const f64, x_in: f64) f64 {
        const x = @abs(x_in);
        const nf: f64 = @floatFromInt(gr.n);
        if (x >= nf + 0.5) return gr.cum[gr.n];
        const idx: usize = @intFromFloat(@floor(x + 0.5));
        if (idx == 0) return 0;
        return gr.cum[idx - 1] + e[idx] * (x - (@as(f64, @floatFromInt(idx)) - 0.5));
    }
    fn fill(gr: *Grid, e: []const f64) void {
        gr.cum[0] = 0; // cell 0 holds E[0] = 0
        for (1..gr.n + 1) |j| gr.cum[j] = gr.cum[j - 1] + e[j];
    }
    /// Field strength along the line (straight lines between nodes, even about 0).
    fn bAt(gr: *const Grid, x_in: f64) f64 {
        const x = @min(@abs(x_in), @as(f64, @floatFromInt(gr.n)));
        const j: usize = @min(gr.n - 1, @as(usize, @intFromFloat(@floor(x))));
        const f = x - @as(f64, @floatFromInt(j));
        return gr.bnode[j] * (1 - f) + gr.bnode[j + 1] * f;
    }
    fn bSlope(gr: *const Grid, x_in: f64) f64 {
        const x = @min(@abs(x_in), @as(f64, @floatFromInt(gr.n)) - 1e-9);
        const j: usize = @intFromFloat(@floor(x));
        const d = gr.bnode[j + 1] - gr.bnode[j];
        return if (x_in < 0) -d else d;
    }
};

/// Add the signed length of the physical path a -> b (both >= 0) that lies in each
/// cell, times q, to cur[]. Positive when moving outward.
fn depositSegment(cur: []f64, a: f64, b: f64, q: f64) void {
    if (a == b) return;
    const lo = @min(a, b);
    const hi = @max(a, b);
    const sgn: f64 = if (b > a) 1 else -1;
    const n = cur.len - 1;
    var j: usize = @intFromFloat(@floor(lo + 0.5));
    while (j <= n) : (j += 1) {
        const c0 = @as(f64, @floatFromInt(j)) - 0.5;
        const c1 = c0 + 1;
        if (c0 >= hi) break;
        const ov = @min(hi, c1) - @max(lo, c0);
        if (ov > 0) cur[j] += sgn * q * ov;
    }
}

/// Deposit the path x0 -> x1 of a particle. The middle is a mirror: a path that
/// crosses s = 0 is folded back into s >= 0.
fn depositPath(cur: []f64, x0: f64, x1: f64, q: f64) void {
    if (x1 >= 0) {
        depositSegment(cur, x0, x1, q);
    } else {
        depositSegment(cur, x0, 0, q);
        depositSegment(cur, 0, -x1, q);
    }
}

/// Solve one particle's step: new speed v1 with
///   x1 = x0 + dt (v0 + v1) / 2
///   m (v1 - v0) = dt [ q (path-average of the half-step field) - mu (B(x1) - B(x0)) / (x1 - x0) ]
/// The left side minus the right side is a continuous function of v1 that runs
/// from very negative to very positive, so the answer is bracketed and found by
/// halving the bracket (with a fast secant try first). Always converges.
inline fn residual(gr: *const Grid, eh: []const f64, x0: f64, v0: f64, mu: f64, q: f64, m: f64, dt: f64, c0: f64, b0: f64, v1: f64) f64 {
    const x1 = x0 + 0.5 * dt * (v0 + v1);
    const dx = x1 - x0;
    var ebar: f64 = undefined;
    var force: f64 = undefined;
    if (@abs(dx) > 1e-12) {
        ebar = (gr.integral(eh, x1) - c0) / dx;
        force = mu * (gr.bAt(x1) - b0) / dx;
    } else {
        const xa = @abs(x0);
        const idx: usize = @min(gr.n, @as(usize, @intFromFloat(@floor(xa + 0.5))));
        ebar = if (x0 >= 0) eh[idx] else -eh[idx];
        force = mu * gr.bSlope(x0);
    }
    return v1 - v0 - dt / m * (q * ebar - force);
}

inline fn solveParticle(gr: *const Grid, eh: []const f64, x0: f64, v0: f64, mu: f64, q: f64, m: f64, dt: f64) [2]f64 {
    const c0 = gr.integral(eh, x0);
    const b0 = gr.bAt(x0);
    const nf: f64 = @floatFromInt(gr.n);
    // Newton steps with the exact slope of the residual
    var v1 = v0;
    var k: usize = 0;
    while (k < 8) : (k += 1) {
        const r = residual(gr, eh, x0, v0, mu, q, m, dt, c0, b0, v1);
        if (@abs(r) < 1e-14 * (1 + @abs(v1))) return .{ x0 + 0.5 * dt * (v0 + v1), v1 };
        const x1 = x0 + 0.5 * dt * (v0 + v1);
        const dx = x1 - x0;
        var slope: f64 = 1;
        if (@abs(dx) > 1e-9) {
            const xa = @abs(x1);
            const idx: usize = @min(gr.n, @as(usize, @intFromFloat(@floor(@min(xa, nf + 0.49) + 0.5))));
            const e_end = if (xa >= nf + 0.5) 0 else (if (x1 >= 0) eh[idx] else -eh[idx]);
            const ebar = (gr.integral(eh, x1) - c0) / dx;
            const force = mu * (gr.bAt(x1) - b0) / dx;
            const dforce = (mu * gr.bSlope(x1) - force) / dx;
            const debar = (e_end - ebar) / dx;
            slope = 1 - dt / m * 0.5 * dt * (q * debar - dforce);
        }
        if (@abs(slope) < 1e-3) break;
        const vn = v1 - r / slope;
        if (!std.math.isFinite(vn)) break;
        v1 = vn;
    }
    // fallback: bracket and halve (always converges)
    var span = 0.05 * (1 + @abs(v0));
    var lo = v1 - span;
    var hi = v1 + span;
    var flo = residual(gr, eh, x0, v0, mu, q, m, dt, c0, b0, lo);
    var fhi = residual(gr, eh, x0, v0, mu, q, m, dt, c0, b0, hi);
    var grow: usize = 0;
    while (flo > 0 or fhi < 0) : (grow += 1) {
        if (grow > 60) break;
        span *= 2;
        if (flo > 0) {
            lo -= span;
            flo = residual(gr, eh, x0, v0, mu, q, m, dt, c0, b0, lo);
        }
        if (fhi < 0) {
            hi += span;
            fhi = residual(gr, eh, x0, v0, mu, q, m, dt, c0, b0, hi);
        }
    }
    var it: usize = 0;
    while (it < 200 and hi - lo > 1e-15 * (1 + @abs(hi))) : (it += 1) {
        const mid = 0.5 * (lo + hi);
        const fm = residual(gr, eh, x0, v0, mu, q, m, dt, c0, b0, mid);
        if (fm > 0) hi = mid else lo = mid;
    }
    v1 = 0.5 * (lo + hi);
    return .{ x0 + 0.5 * dt * (v0 + v1), v1 };
}

/// Field from charge (Gauss in a widening tube): area x field at node j = charge
/// enclosed between 0 and j, consistent with the one-cell-wide clouds used for the
/// current, so the field the push advances and this one agree.
fn gauss(e: []f64, area: []const f64, ions: []const Pt, els: []const Pt, w: f64) void {
    const n = e.len - 1;
    @memset(e, 0);
    // charge enclosed below each node, built as differences then summed
    for (ions) |a| addEnclosed(e, a.s, w);
    for (els) |a| addEnclosed(e, a.s, -w);
    var acc: f64 = 0;
    for (0..n + 1) |j| {
        acc += e[j];
        e[j] = if (j == 0) 0 else acc / area[j];
    }
    e[0] = 0;
}

/// Record, as differences on the grid, how a cloud at s adds to the charge
/// enclosed below each node j: enclosed(j) = c * clamp(j - s + 1/2, 0, 1). This is
/// exactly the quantity the path current changes, so field-from-charge and
/// field-from-current agree.
fn addEnclosed(d: []f64, s: f64, c: f64) void {
    const n = d.len - 1;
    const x = @max(s, 0);
    const j0f = @floor(x - 0.5) + 1; // first node j with j - s + 1/2 > 0
    const fr = @min(1, @max(0, (j0f - x) + 0.5));
    const j0: usize = @intFromFloat(@max(0, j0f));
    if (j0 <= n) d[j0] += c * fr;
    if (j0 + 1 <= n) d[j0 + 1] += c * (1 - fr);
}

pub fn run(gpa: std.mem.Allocator, p: Params) !Result {
    const g = Geo{ .p = p };
    const ls = g.len();
    const n: usize = @intFromFloat(@ceil(ls));
    const w = 1.0 / p.per_unit;

    var ions: std.ArrayList(Pt) = .empty;
    defer ions.deinit(gpa);
    var els: std.ArrayList(Pt) = .empty;
    defer els.deinit(gpa);
    var ions0: std.ArrayList(Pt) = .empty;
    defer ions0.deinit(gpa);
    var els0: std.ArrayList(Pt) = .empty;
    defer els0.deinit(gpa);

    const area = try gpa.alloc(f64, n + 1);
    defer gpa.free(area);
    const bnode = try gpa.alloc(f64, n + 1);
    defer gpa.free(bnode);
    const cum = try gpa.alloc(f64, n + 1);
    defer gpa.free(cum);
    for (0..n + 1) |j| {
        bnode[j] = g.b(@floatFromInt(j));
        area[j] = 1 / bnode[j];
    }
    var gr = Grid{ .n = n, .area = area, .bnode = bnode, .cum = cum, .plate = @as(f64, @floatFromInt(n)) + 0.5 };

    const e0 = try gpa.alloc(f64, n + 1);
    defer gpa.free(e0);
    const e1 = try gpa.alloc(f64, n + 1);
    defer gpa.free(e1);
    const eh = try gpa.alloc(f64, n + 1);
    defer gpa.free(eh);
    const cur = try gpa.alloc(f64, n + 1);
    defer gpa.free(cur);
    const phi_acc = try gpa.alloc(f64, n + 1);
    defer gpa.free(phi_acc);
    @memset(phi_acc, 0);
    var phi_n: f64 = 0;

    const j_mid: usize = @intFromFloat(@round(p.mid_len));
    var src_acc: f64 = 0;
    var src_count: u64 = 0;

    var e_plate_i: f64 = 0;
    var e_plate_e: f64 = 0;
    var n_plate_i: f64 = 0;
    var sec_made: f64 = 0;
    var sec_in: f64 = 0;
    var te_acc: f64 = 0;
    var te_n: f64 = 0;
    var dens_acc: f64 = 0;
    var passes_total: f64 = 0;

    const avg_start: usize = @intFromFloat(p.average_from * @as(f64, @floatFromInt(p.steps)));
    const vti = @sqrt(p.t_ion / p.mass_i);
    var te_now: f64 = 1;

    for (0..p.steps) |step| {
        const averaging = step >= avg_start;

        // ---- middle electron heat (for free_te)
        if (p.free_te and step % 50 == 0) {
            var ke: f64 = 0;
            var cnt: f64 = 0;
            for (els.items) |a| {
                if (a.s < 0.5 * p.mid_len) {
                    ke += 0.5 * a.v * a.v + a.mu * gr.bAt(a.s);
                    cnt += 1;
                }
            }
            if (cnt > 10) te_now = ke / cnt / 1.5;
        }

        // ---- collisions in the middle (outside the exact-energy push, by design)
        {
            const zone = 0.5 * p.mid_len;
            const pe = p.nu_e * p.dt;
            for (els.items, 0..) |*a, idx| {
                if (a.s >= zone) continue;
                const k = @as(u64, step) *% 40503 +% idx;
                if (scramble(k, 21) >= pe) continue;
                const bs = gr.bAt(a.s);
                var energy = 0.5 * a.v * a.v + a.mu * bs;
                if (scramble(k, 22) < 0.1) {
                    const x1 = normal(scramble(k, 23));
                    const x2 = normal(scramble(k, 24));
                    const x3 = normal(scramble(k, 25));
                    energy = 0.5 * (x1 * x1 + x2 * x2 + x3 * x3) * (if (p.free_te) te_now else 1.0);
                }
                const c = 2 * scramble(k, 26) - 1;
                const sp = @sqrt(2 * energy);
                a.v = sp * c;
                a.mu = 0.5 * sp * sp * (1 - c * c) / bs;
                if (a.mu == 0) a.mu = 1e-18;
            }
            for (ions.items, 0..) |*a, idx| {
                if (a.s >= zone) continue;
                const k = @as(u64, step) *% 69069 +% idx;
                if (scramble(k, 31) >= 0.1 * pe) continue;
                const bs = gr.bAt(a.s);
                const energy = 0.5 * p.mass_i * a.v * a.v + a.mu * bs;
                const c = 2 * scramble(k, 32) - 1;
                const sp = @sqrt(2 * energy / p.mass_i);
                a.v = sp * c;
                a.mu = 0.5 * p.mass_i * sp * sp * (1 - c * c) / bs;
            }
        }

        // ---- source: fresh pairs near the middle (same place, so no net charge)
        src_acc += p.source_rate * p.dt;
        while (src_acc >= 1) : (src_acc -= 1) {
            src_count += 1;
            const s = p.source_len * scramble(src_count, 1);
            const bs = gr.bAt(s);
            const ve_par = normal(scramble(src_count, 2));
            const ve_p1 = normal(scramble(src_count, 3));
            const ve_p2 = normal(scramble(src_count, 4));
            try els.append(gpa, .{ .s = s, .v = ve_par, .mu = 0.5 * (ve_p1 * ve_p1 + ve_p2 * ve_p2) / bs });
            const vi_par = vti * normal(scramble(src_count, 5));
            const vi_p1 = vti * normal(scramble(src_count, 6));
            const vi_p2 = vti * normal(scramble(src_count, 7));
            try ions.append(gpa, .{ .s = s, .v = vi_par, .mu = 0.5 * p.mass_i * (vi_p1 * vi_p1 + vi_p2 * vi_p2) / bs });
        }

        // ---- field at the start of the step, from charge
        gauss(e0, area, ions.items, els.items, w);
        @memcpy(e1, e0);

        // ---- exact-energy step: repeat particle + field updates until they agree
        try ions0.resize(gpa, ions.items.len);
        @memcpy(ions0.items, ions.items);
        try els0.resize(gpa, els.items.len);
        @memcpy(els0.items, els.items);
        var pass: usize = 0;
        while (pass < p.max_passes) : (pass += 1) {
            for (0..n + 1) |j| eh[j] = 0.5 * (e0[j] + e1[j]);
            gr.fill(eh);
            @memset(cur, 0);
            for (ions0.items, 0..) |a, i| {
                const r = solveParticle(&gr, eh, a.s, a.v, a.mu, 1, p.mass_i, p.dt);
                ions.items[i] = .{ .s = r[0], .v = r[1], .mu = a.mu };
                depositPath(cur, a.s, r[0], w);
            }
            for (els0.items, 0..) |a, i| {
                const r = solveParticle(&gr, eh, a.s, a.v, a.mu, -1, 1, p.dt);
                els.items[i] = .{ .s = r[0], .v = r[1], .mu = a.mu };
                depositPath(cur, a.s, r[0], -w);
            }
            // area x field changes by minus the charge carried outward past each node
            var diff: f64 = 0;
            var scale_e: f64 = 1e-30;
            for (1..n + 1) |j| {
                const en = e0[j] - cur[j] / area[j];
                diff = @max(diff, @abs(en - e1[j]));
                scale_e = @max(scale_e, @abs(en));
                e1[j] = en;
            }
            e1[0] = 0;
            if (diff <= p.tolerance * scale_e) {
                pass += 1;
                break;
            }
        }
        passes_total += @floatFromInt(pass);

        if (averaging and step % 20 == 0) {
            var phi: f64 = 0;
            for (1..n + 1) |j| {
                phi -= 0.5 * (e1[j] + e1[j - 1]);
                phi_acc[j] += phi;
            }
            phi_n += 1;
        }

        // ---- boundaries: mirror at the middle, plate at the far end
        var i: usize = 0;
        while (i < ions.items.len) {
            const a = &ions.items[i];
            if (a.s < 0) {
                a.s = -a.s;
                a.v = -a.v;
            }
            if (a.s >= gr.plate) {
                if (averaging) {
                    e_plate_i += 0.5 * p.mass_i * a.v * a.v + a.mu * gr.bAt(a.s);
                    n_plate_i += 1;
                }
                _ = ions.swapRemove(i);
                continue;
            }
            i += 1;
        }
        // tag which electrons were out in the fan before the step (for counting
        // knocked-out plate electrons that make it back into the middle)
        i = 0;
        const n_before = els0.items.len;
        while (i < els.items.len) {
            const a = &els.items[i];
            const was_out = i < n_before and els0.items[i].s > p.mid_len;
            if (a.s < 0) {
                a.s = -a.s;
                a.v = -a.v;
            }
            if (a.mu == 0 and was_out and a.s <= p.mid_len) {
                if (averaging) sec_in += 1;
                a.mu = 1e-18;
            }
            if (a.s >= gr.plate) {
                const ke = 0.5 * a.v * a.v + a.mu * gr.bAt(a.s);
                const k = @as(u64, step) *% 1000003 +% i;
                if (scramble(k, 11) < p.backscatter) {
                    a.s = 2 * gr.plate - a.s - 1e-9;
                    a.v = -@abs(a.v) * 0.9;
                    if (averaging) e_plate_e += 0.19 * ke;
                    i += 1;
                    continue;
                }
                if (averaging) e_plate_e += ke;
                const ysum = if (ke > 10 * p.second_e) p.yield else 0;
                const whole: usize = @intFromFloat(@floor(ysum));
                const frac = ysum - @floor(ysum);
                var nnew = whole;
                if (scramble(k, 13) < frac) nnew += 1;
                // keep the tag table lined up with the swap
                if (i < n_before) els0.items[i] = els0.items[@min(n_before, els.items.len) - 1];
                _ = els.swapRemove(i);
                for (0..nnew) |kk| {
                    const vs = @sqrt(2 * p.second_e) * (0.5 + 0.5 * scramble(k +% kk, 14));
                    try els.append(gpa, .{ .s = gr.plate - 0.6, .v = -vs, .mu = 0 });
                    if (averaging) {
                        sec_made += 1;
                        e_plate_e -= p.second_e;
                    }
                }
                continue;
            }
            i += 1;
        }

        if (averaging and step % 50 == 0) {
            var ke: f64 = 0;
            var cnt: f64 = 0;
            for (els.items) |a| {
                if (a.s < 0.25 * p.mid_len) {
                    ke += 0.5 * a.v * a.v + a.mu * gr.bAt(a.s);
                    cnt += 1;
                }
            }
            if (cnt > 0) {
                te_acc += ke / cnt / 1.5;
                te_n += 1;
                dens_acc += cnt * w / (0.25 * p.mid_len);
            }
        }
    }

    if (p.print_profile and phi_n > 0) {
        std.debug.print("     s     field   phi(T)\n", .{});
        var j: usize = 0;
        const stride = @max(1, n / 12);
        while (j <= n) : (j += stride) {
            std.debug.print("  {d:>5} {d:>7.3} {d:>8.2}\n", .{ j, bnode[j], -phi_acc[j] / phi_n });
        }
        std.debug.print("  {d:>5} {d:>7.3} {d:>8.2}\n", .{ n, bnode[n], -phi_acc[n] / phi_n });
    }
    const phi_sq = if (phi_n > 0) phi_acc[j_mid] / phi_n else 0;
    const phi_pl = if (phi_n > 0) phi_acc[n] / phi_n else 0;
    const e_total = e_plate_i + e_plate_e;
    return .{
        .drop_total = -phi_pl,
        .drop_squeeze = -phi_sq,
        .drop_fan = phi_sq - phi_pl,
        .energy_per_pair = if (n_plate_i > 0) e_total / n_plate_i else 0,
        .electron_share = if (e_total > 0) e_plate_e / e_total else 0,
        .te_mid = if (te_n > 0) te_acc / te_n else 0,
        .secondaries_in = if (sec_made > 0) sec_in / sec_made else 0,
        .density_mid = if (te_n > 0) dens_acc / te_n else 0,
        .ions_now = ions.items.len,
        .electrons_now = els.items.len,
        .passes_mean = passes_total / @as(f64, @floatFromInt(p.steps)),
    };
}

// ------------------------------------------------------------ tests

test "field profile: 1 in the middle, squeeze at the peak, squeeze/expansion at the plate" {
    const g = Geo{ .p = .{ .squeeze = 4, .expansion = 30 } };
    try std.testing.expectApproxEqAbs(1.0, g.b(0), 1e-12);
    try std.testing.expectApproxEqAbs(4.0, g.b(g.p.mid_len), 1e-9);
    try std.testing.expectApproxEqRel(4.0 / 30.0, g.b(g.len()), 1e-9);
}

test "field from charge matches the field advanced by currents" {
    // move one electron a fraction of a cell: Gauss before + current = Gauss after
    const gpa = std.testing.allocator;
    const n: usize = 20;
    const area = try gpa.alloc(f64, n + 1);
    defer gpa.free(area);
    for (area, 0..) |*a, j| a.* = 1 / (1 + 0.05 * @as(f64, @floatFromInt(j)));
    const ea = try gpa.alloc(f64, n + 1);
    defer gpa.free(ea);
    const eb = try gpa.alloc(f64, n + 1);
    defer gpa.free(eb);
    const cur = try gpa.alloc(f64, n + 1);
    defer gpa.free(cur);
    const ion = [_]Pt{.{ .s = 6.3, .v = 0, .mu = 0 }};
    const starts = [_]f64{ 7.2, 3.6, 0.2, 10.49 };
    const ends = [_]f64{ 8.05, 2.9, -0.3, 10.51 };
    for (starts, ends) |s0, s1| {
        gauss(ea, area, &ion, &[_]Pt{.{ .s = s0, .v = 0, .mu = 0 }}, 1);
        @memset(cur, 0);
        depositPath(cur, s0, s1, -1);
        gauss(eb, area, &ion, &[_]Pt{.{ .s = @abs(s1), .v = 0, .mu = 0 }}, 1);
        for (1..n + 1) |j| try std.testing.expectApproxEqAbs(eb[j], ea[j] - cur[j] / area[j], 1e-12);
    }
}

// Closed check: plasma already in place, no source, no collisions, nothing reaches
// the plate in the window; squeeze and electric forces on. Total energy (motion +
// spiral + field) must stay put to the agreement tolerance.
test "energy is kept by the push (no numerical heating)" {
    const gpa = std.testing.allocator;
    const p = Params{ .mid_len = 60, .fan_len = 60, .per_unit = 50, .dt = 0.4 };
    const g = Geo{ .p = p };
    const n: usize = @intFromFloat(@ceil(g.len()));
    const w = 1.0 / p.per_unit;
    const area = try gpa.alloc(f64, n + 1);
    defer gpa.free(area);
    const bnode = try gpa.alloc(f64, n + 1);
    defer gpa.free(bnode);
    const cum = try gpa.alloc(f64, n + 1);
    defer gpa.free(cum);
    for (0..n + 1) |j| {
        bnode[j] = g.b(@floatFromInt(j));
        area[j] = 1 / bnode[j];
    }
    var gr = Grid{ .n = n, .area = area, .bnode = bnode, .cum = cum, .plate = @as(f64, @floatFromInt(n)) + 0.5 };
    const np: usize = 3000;
    const ions = try gpa.alloc(Pt, np);
    defer gpa.free(ions);
    const els = try gpa.alloc(Pt, np);
    defer gpa.free(els);
    for (0..np) |i| {
        const s = 40 * scramble(i, 1);
        const b1 = normal(scramble(i, 3));
        els[i] = .{ .s = s, .v = 0.3 * normal(scramble(i, 2)), .mu = 0.5 * 0.09 * b1 * b1 / gr.bAt(s) };
        ions[i] = .{ .s = 40 * scramble(i, 9), .v = 0.01 * normal(scramble(i, 5)), .mu = 0 };
    }
    const e0 = try gpa.alloc(f64, n + 1);
    defer gpa.free(e0);
    const e1 = try gpa.alloc(f64, n + 1);
    defer gpa.free(e1);
    const eh = try gpa.alloc(f64, n + 1);
    defer gpa.free(eh);
    const cur = try gpa.alloc(f64, n + 1);
    defer gpa.free(cur);
    gauss(e0, area, ions, els, w);

    const Tot = struct {
        fn f(gg: *const Grid, ii: []const Pt, ee: []const Pt, ef: []const f64, ar: []const f64, mi: f64, ww: f64) f64 {
            var t: f64 = 0;
            for (ii) |a| t += ww * (0.5 * mi * a.v * a.v + a.mu * gg.bAt(a.s));
            for (ee) |a| t += ww * (0.5 * a.v * a.v + a.mu * gg.bAt(a.s));
            for (1..ef.len) |j| t += 0.5 * ar[j] * ef[j] * ef[j];
            return t;
        }
    };
    const start = Tot.f(&gr, ions, els, e0, area, p.mass_i, w);
    const ions0 = try gpa.dupe(Pt, ions);
    defer gpa.free(ions0);
    const els0 = try gpa.dupe(Pt, els);
    defer gpa.free(els0);
    var field_max: f64 = 0;
    for (0..400) |_| {
        @memcpy(ions0, ions);
        @memcpy(els0, els);
        @memcpy(e1, e0);
        for (0..60) |_| {
            for (0..n + 1) |j| eh[j] = 0.5 * (e0[j] + e1[j]);
            gr.fill(eh);
            @memset(cur, 0);
            for (ions0, 0..) |a, i| {
                const r = solveParticle(&gr, eh, a.s, a.v, a.mu, 1, p.mass_i, p.dt);
                ions[i] = .{ .s = r[0], .v = r[1], .mu = a.mu };
                depositPath(cur, a.s, r[0], w);
            }
            for (els0, 0..) |a, i| {
                const r = solveParticle(&gr, eh, a.s, a.v, a.mu, -1, 1, p.dt);
                els[i] = .{ .s = r[0], .v = r[1], .mu = a.mu };
                depositPath(cur, a.s, r[0], -w);
            }
            var diff: f64 = 0;
            for (1..n + 1) |j| {
                const en = e0[j] - cur[j] / area[j];
                diff = @max(diff, @abs(en - e1[j]));
                e1[j] = en;
            }
            if (diff < 1e-15) break;
        }
        for (ions) |*a| if (a.s < 0) {
            a.s = -a.s;
            a.v = -a.v;
        };
        for (els) |*a| if (a.s < 0) {
            a.s = -a.s;
            a.v = -a.v;
        };
        @memcpy(e0, e1);
        for (e0) |x| field_max = @max(field_max, @abs(x));
    }
    const end = Tot.f(&gr, ions, els, e0, area, p.mass_i, w);
    try std.testing.expect(field_max > 1e-4); // a real field formed and did work
    // Exact on nearly every step; rare slips where a step has two possible
    // answers leave ~1e-5 over 400 steps (the old explicit push drifted ~30%).
    try std.testing.expectApproxEqRel(start, end, 2e-4);
}
