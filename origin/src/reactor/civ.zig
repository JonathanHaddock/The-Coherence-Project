//! Gas-speed runaway at the edge of a spinning plasma, simulated particle by particle.
//!
//! Picture a small patch of plasma at the edge. Neutral gas atoms stream through it
//! at speed v0 (in the plasma's frame this is the spin speed). Fast electrons knock
//! electrons off the atoms; each new ion starts out moving at v0 relative to the
//! plasma and gets swept into it, carrying a burst of energy. The question: does
//! enough of that energy end up in electrons to keep ionizing more gas (a runaway
//! that soaks up the spin), or does it stay with the ions?
//!
//! Method: one-dimensional electrostatic particle simulation. Every electron and
//! ion is a particle with three velocity components; the electric field along the
//! box is solved each step from the particles' charge; the magnetic field is fixed
//! and points almost across the box (tilted slightly so electrons can move along
//! the box a little, which is what lets the waves that heat electrons form).
//!
//! Units: lengths in electron screening lengths, times in 1/(electron plasma
//! frequency), speeds in starting electron thermal speed, energies in starting
//! electron heat (5 eV), masses in electron masses.
//!
//! Compromises (standard for this kind of study, stated in the output):
//!   ions are 100x an electron, not 3,700x
//!   ionization is sped up by a fixed factor so the run is short
//!   one dimension, small periodic box
//! Deterministic: Halton points and a fixed scrambler, no randomness.

const std = @import("std");

pub const Params = struct {
    ratio: f64 = 2, // gas speed / threshold speed
    mass_i: f64 = 100, // ion mass in electron masses
    cells: usize = 512,
    per_cell: usize = 200,
    steps: usize = 25000,
    dt: f64 = 0.1,
    b: f64 = 1.0, // electron spiral rate / plasma frequency
    tilt: f64 = 0.08, // radians the field leans toward the box direction
    ion_energy: f64 = 13.6 / 5.0, // ionization energy in units of starting electron heat
    k_ion: f64 = 1e-4, // sped-up ionization strength
    t_ion: f64 = 0.2, // starting ion heat
    new_e_energy: f64 = 0.4, // energy of a freshly freed electron
    max_growth: f64 = 4, // stop adding particles past this many times the start
    samples: usize = 50,
    real_mass: f64 = 3670, // deuterium / electron, used to keep electrons' view of the gas realistic
    // Gas supply feedback (off when feedback = false). Gas density g starts at 1.
    //   pumping: cold walls remove gas, g falls by g/pump_time per unit time
    //   supply: matches pumping at the start; a share `desorb` of it scales with
    //           the electron heat hitting the plate (density x heat^1.5), the rest
    //           is fixed recycling
    //   use-up: each ionization removes 1/gas_atoms of the starting gas
    feedback: bool = false,
    pump_time: f64 = 1500,
    desorb: f64 = 0.5,
    gas_atoms: f64 = 4e5,
};

pub const Sample = struct {
    t: f64,
    te: f64, // mean electron energy / starting
    gas: f64 = 1, // gas density / starting
    ionizations: usize, // cumulative
    field_energy: f64, // per cell, normalized
};

pub const Result = struct {
    samples: []Sample,
    threshold_speed: f64, // in electron thermal speeds
    gas_speed: f64,
    injected: f64, // pickup energy delivered (sum over new ions of 1/2 m v0^2)
    electron_gain: f64, // electron energy change + energy spent ionizing
    ionizations: usize,
    early_rate: f64, // ionizations per unit time, first quarter
    late_rate: f64, // last quarter
    capped: bool,
    gas_end: f64 = 1,
    gas_max: f64 = 1,
    pub fn deinit(self: Result, gpa: std.mem.Allocator) void {
        gpa.free(self.samples);
    }
};

const P = struct { x: f64, vx: f64, vy: f64, vz: f64 };

fn scramble(a: u64, b: u64) f64 {
    var z: u64 = a *% 0x9E3779B97F4A7C15 +% b *% 0xD1B54A32D192ED03 +% 0x632BE59BD9B4E019;
    z = (z ^ (z >> 30)) *% 0xBF58476D1CE4E5B9;
    z = (z ^ (z >> 27)) *% 0x94D049BB133111EB;
    z ^= z >> 31;
    return @as(f64, @floatFromInt(z >> 11)) * (1.0 / 9007199254740992.0);
}

fn halton(i: usize, base: usize) f64 {
    var f: f64 = 1;
    var r: f64 = 0;
    var n = i + 1;
    while (n > 0) {
        f /= @floatFromInt(base);
        r += f * @as(f64, @floatFromInt(n % base));
        n /= base;
    }
    return r;
}

fn normal(u_in: f64) f64 {
    const u = std.math.clamp(u_in, 1e-9, 1 - 1e-9);
    const t = if (u < 0.5) @sqrt(-2 * @log(u)) else @sqrt(-2 * @log(1 - u));
    const num = 2.515517 + 0.802853 * t + 0.010328 * t * t;
    const den = 1 + 1.432788 * t + 0.189269 * t * t + 0.001308 * t * t * t;
    const x = t - num / den;
    return if (u < 0.5) -x else x;
}

/// Magnetic push step for one particle (charge sign q, mass m) in field ex along
/// the box and fixed b. Standard half-kick, turn, half-kick.
inline fn push(p: *P, ex: f64, q: f64, m: f64, bx: f64, bz: f64, dt: f64) void {
    const h = 0.5 * q / m * dt;
    var vx = p.vx + h * ex;
    var vy = p.vy;
    var vz = p.vz;
    const tx = h * bx;
    const tz = h * bz;
    const t2 = tx * tx + tz * tz;
    // v' = v + v x t
    const px = vx + (vy * tz);
    const py = vy + (vz * tx - vx * tz);
    const pz = vz + (-vy * tx);
    const sx = 2 * tx / (1 + t2);
    const sz = 2 * tz / (1 + t2);
    vx += py * sz;
    vy += pz * sx - px * sz;
    vz += -py * sx;
    p.vx = vx + h * ex;
    p.vy = vy;
    p.vz = vz;
}

/// Ionization chance per unit time for an electron with energy e (units of
/// starting electron heat) and speed v: zero below the ionization energy, then a
/// standard rise-and-fall shape (falls off slowly at high energy).
fn ionRate(k: f64, e: f64, v: f64, ie: f64) f64 {
    if (e <= ie) return 0;
    const x = e / ie;
    return k * @log(x) / x * v;
}

pub fn run(gpa: std.mem.Allocator, p: Params) !Result {
    const n0 = p.cells * p.per_cell;
    const length: f64 = @floatFromInt(p.cells);
    const dx: f64 = 1.0;
    const w = 1.0 / @as(f64, @floatFromInt(p.per_cell)); // each particle's share of a cell's density
    const bx = p.b * @sin(p.tilt);
    const bz = p.b * @cos(p.tilt);
    const v_thresh = @sqrt(2 * p.ion_energy / p.mass_i);
    const v0 = p.ratio * v_thresh;
    // Light test ions make every speed look bigger to electrons. Scale the gas speed
    // electrons see so (1/2 m_e v^2) / ionization energy matches real deuterium.
    const v0e = v0 * @sqrt(p.mass_i / p.real_mass);

    const cap = @as(usize, @intFromFloat(p.max_growth * @as(f64, @floatFromInt(n0))));
    var el: std.ArrayList(P) = .empty;
    defer el.deinit(gpa);
    var io: std.ArrayList(P) = .empty;
    defer io.deinit(gpa);
    try el.ensureTotalCapacity(gpa, cap + 1);
    try io.ensureTotalCapacity(gpa, cap + 1);

    const vti = @sqrt(p.t_ion / p.mass_i);
    for (0..n0) |i| {
        const x = length * (@as(f64, @floatFromInt(i)) + 0.5) / @as(f64, @floatFromInt(n0));
        el.appendAssumeCapacity(.{ .x = x, .vx = normal(halton(i, 2)), .vy = normal(halton(i, 3)), .vz = normal(halton(i, 5)) });
        io.appendAssumeCapacity(.{ .x = x, .vx = vti * normal(halton(i, 7)), .vy = vti * normal(halton(i, 11)), .vz = vti * normal(halton(i, 13)) });
    }

    const rho = try gpa.alloc(f64, p.cells);
    defer gpa.free(rho);
    const ef = try gpa.alloc(f64, p.cells);
    defer gpa.free(ef);

    var ke_e0: f64 = 0;
    for (el.items) |e| ke_e0 += 0.5 * (e.vx * e.vx + e.vy * e.vy + e.vz * e.vz);

    var injected: f64 = 0;
    var spent: f64 = 0;
    var count: usize = 0;
    var capped = false;
    var samples = try gpa.alloc(Sample, p.samples + 1);
    errdefer gpa.free(samples);
    var next_sample: usize = 0;
    var count_at_q1: usize = 0;
    var count_at_q3: usize = 0;
    var gas: f64 = 1;
    var gas_max: f64 = 1;
    var te_now: f64 = 1;
    const ne0: f64 = @floatFromInt(n0);

    for (0..p.steps + 1) |s| {
        // charge on the grid (cloud-in-cell), then field along the box
        @memset(rho, 0);
        for (io.items) |a| deposit(rho, a.x, w, length);
        for (el.items) |a| deposit(rho, a.x, -w, length);
        var mean: f64 = 0;
        for (rho) |r| mean += r;
        mean /= length;
        var acc: f64 = 0;
        for (rho, 0..) |r, j| {
            acc += (r - mean) * dx;
            ef[j] = acc;
        }
        // the running sum gives the field at cell edges; move it to cell centres
        // (where charge was counted) so particles don't feel their own field
        {
            var prev = ef[ef.len - 1];
            for (ef) |*e| {
                const cur = e.*;
                e.* = 0.5 * (prev + cur);
                prev = cur;
            }
        }
        var emean: f64 = 0;
        for (ef) |e| emean += e;
        emean /= length;
        for (ef) |*e| e.* -= emean;

        if (s * p.samples >= next_sample * p.steps and next_sample <= p.samples) {
            var ke: f64 = 0;
            for (el.items) |e| ke += 0.5 * (e.vx * e.vx + e.vy * e.vy + e.vz * e.vz);
            var fe: f64 = 0;
            for (ef) |e| fe += 0.5 * e * e;
            samples[next_sample] = .{
                .t = @as(f64, @floatFromInt(s)) * p.dt,
                .te = ke / @as(f64, @floatFromInt(el.items.len)) / 1.5,
                .ionizations = count,
                .field_energy = fe / length,
                .gas = gas,
            };
            next_sample += 1;
        }
        if (s == p.steps / 4) count_at_q1 = count;
        if (s == 3 * p.steps / 4) count_at_q3 = count;
        if (s == p.steps) break;

        for (io.items) |*a| {
            push(a, fieldAt(ef, a.x, length), 1, p.mass_i, bx, bz, p.dt);
            a.x = wrap(a.x + a.vx * p.dt, length);
        }
        if (p.feedback and s % 50 == 0) {
            var ke: f64 = 0;
            for (el.items) |e| ke += 0.5 * (e.vx * e.vx + e.vy * e.vy + e.vz * e.vz);
            te_now = ke / @as(f64, @floatFromInt(el.items.len)) / 1.5;
        }
        const count_before = count;
        const n_before = el.items.len;
        for (0..n_before) |idx| {
            const a = &el.items[idx];
            push(a, fieldAt(ef, a.x, length), -1, 1, bx, bz, p.dt);
            a.x = wrap(a.x + a.vx * p.dt, length);

            // gas atoms (moving at v0 along the box) hit by this electron
            const rvx = a.vx - v0e;
            const vrel2 = rvx * rvx + a.vy * a.vy + a.vz * a.vz;
            const e_rel = 0.5 * vrel2;
            const chance = gas * ionRate(p.k_ion, e_rel, @sqrt(vrel2), p.ion_energy) * p.dt;
            if (chance > 0 and scramble(idx, s) < chance) {
                if (el.items.len >= cap or io.items.len >= cap) {
                    capped = true;
                    continue;
                }
                // electron pays the ionization energy (in the gas frame)
                const keep = @sqrt((e_rel - p.ion_energy) / e_rel);
                a.vx = v0e + rvx * keep;
                a.vy *= keep;
                a.vz *= keep;
                const x = a.x;
                // freed electron and new ion both start with the gas's speed
                const ua = scramble(idx +% 7919, s);
                const ub = scramble(idx +% 104729, s);
                const ve = @sqrt(2 * p.new_e_energy / 3);
                el.appendAssumeCapacity(.{ .x = x, .vx = v0e + ve * normal(ua), .vy = ve * normal(ub), .vz = ve * normal(scramble(idx +% 1299709, s)) });
                io.appendAssumeCapacity(.{ .x = x, .vx = v0, .vy = 0, .vz = 0 });
                injected += 0.5 * p.mass_i * v0 * v0;
                spent += p.ion_energy;
                count += 1;
            }
        }
        if (p.feedback) {
            const ne = @as(f64, @floatFromInt(el.items.len)) / ne0;
            const heat_flux = ne * std.math.pow(f64, @max(te_now, 0.01), 1.5);
            const supply = ((1 - p.desorb) + p.desorb * heat_flux) / p.pump_time;
            gas += p.dt * (supply - gas / p.pump_time);
            gas -= @as(f64, @floatFromInt(count - count_before)) / p.gas_atoms;
            gas = @max(gas, 0);
            gas_max = @max(gas_max, gas);
        }
    }

    var ke_e1: f64 = 0;
    for (el.items) |e| ke_e1 += 0.5 * (e.vx * e.vx + e.vy * e.vy + e.vz * e.vz);
    const quarter = 0.25 * @as(f64, @floatFromInt(p.steps)) * p.dt;
    return .{
        .samples = samples,
        .threshold_speed = v_thresh,
        .gas_speed = v0,
        .injected = injected,
        .electron_gain = ke_e1 - ke_e0 + spent,
        .ionizations = count,
        .early_rate = @as(f64, @floatFromInt(count_at_q1)) / quarter,
        .late_rate = @as(f64, @floatFromInt(count - count_at_q3)) / quarter,
        .capped = capped,
        .gas_end = gas,
        .gas_max = gas_max,
    };
}

inline fn wrap(x: f64, l: f64) f64 {
    var y = x;
    while (y < 0) y += l;
    while (y >= l) y -= l;
    return y;
}

inline fn deposit(rho: []f64, x: f64, q: f64, l: f64) void {
    _ = l;
    const xs = x - 0.5;
    const fl = @floor(xs);
    const f = xs - fl;
    const n: i64 = @intCast(rho.len);
    var j0: i64 = @intFromFloat(fl);
    j0 = @mod(j0, n);
    const j1 = @mod(j0 + 1, n);
    rho[@intCast(j0)] += q * (1 - f);
    rho[@intCast(j1)] += q * f;
}

inline fn fieldAt(ef: []const f64, x: f64, l: f64) f64 {
    _ = l;
    const xs = x - 0.5;
    const fl = @floor(xs);
    const f = xs - fl;
    const n: i64 = @intCast(ef.len);
    var j0: i64 = @intFromFloat(fl);
    j0 = @mod(j0, n);
    const j1 = @mod(j0 + 1, n);
    return ef[@intCast(j0)] * (1 - f) + ef[@intCast(j1)] * f;
}

test "no gas flow, no heating: energy stays put without ionization" {
    const gpa = std.testing.allocator;
    const r = try run(gpa, .{ .ratio = 0.0, .k_ion = 0, .cells = 64, .per_cell = 100, .steps = 2000 });
    defer r.deinit(gpa);
    const te0 = r.samples[0].te;
    const te1 = r.samples[r.samples.len - 1].te;
    // a quiet plasma: electron heat changes by only a few percent (grid noise)
    try std.testing.expect(@abs(te1 - te0) / te0 < 0.1);
    try std.testing.expectEqual(@as(usize, 0), r.ionizations);
}

test "electron push: a charged particle circles at the field's spiral rate" {
    var pt = P{ .x = 0, .vx = 1, .vy = 0, .vz = 0 };
    const dt = 0.01;
    // field straight along z (tilt 0), b = 1: one turn takes 2*pi
    const steps: usize = @intFromFloat(@round(2 * std.math.pi / dt));
    for (0..steps) |_| push(&pt, 0, -1, 1, 0, 1, dt);
    try std.testing.expectApproxEqAbs(1.0, pt.vx, 1e-3);
    try std.testing.expectApproxEqAbs(0.0, pt.vy, 2e-2);
}
