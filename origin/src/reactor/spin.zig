//! Spinning straight-tube fusion machine (rotating magnetic mirror).
//!
//! A straight tube with the magnetic field squeezed at both ends. A voltage
//! between the axis and the outer edge spins the plasma around the tube's
//! centre line. The spin flings ions outward; because field lines bulge out in
//! the middle and pinch in at the ends, "outward" also means "toward the
//! middle", so the spin acts like gravity holding ions away from the ends.
//!
//! Model (SI units, deuterium ions, test particles only):
//!   on-axis field  Bz(z) = B0 * (1 + (R-1) * sin^2(pi z / L)),  ends at |z| = L/2
//!   off-axis       Br    = -(r/2) dBz/dz           (slender-tube approximation)
//!   voltage        phi   = V * Bz(z) r^2 / (B0 a^2) (constant along each field line)
//! so every field line spins at the same rate omega = 2V / (B0 a^2).
//!
//! Collisions are a small deterministic nudge to each ion's direction (in the
//! frame spinning with the plasma), driven by a fixed scrambler, not by chance.
//! Same inputs, same output, every run.
//!
//! What it leaves out: ions do not push on the field or on each other's charge,
//! there are no electrons, and the plasma instabilities that set a real spin
//! speed limit are not modelled. It answers one question: does the spin plug
//! the ends?

const std = @import("std");

pub const deuteron_mass = 3.3435837768e-27;
pub const e_charge = 1.602176634e-19;

pub const Params = struct {
    b0: f64 = 1.0, // tesla, field at the middle
    mirror: f64 = 5.0, // end field / middle field
    length: f64 = 2.0, // metres, end to end
    radius: f64 = 0.2, // metres, outer edge where the voltage is applied
    volts: f64 = 0, // volts, axis to edge
    t_kev: f64 = 1.0, // ion temperature
    nu_hz: f64 = 5e4, // collision rate (how fast directions get scrambled)
    t_end: f64 = 100e-6, // seconds simulated
    ions: usize = 600,
    samples: usize = 100,
    // Fan past the squeeze: field lines spread out over fan_len metres down to
    // b_plate tesla before reaching the plate. fan_len = 0 puts the plate right
    // at the squeeze.
    fan_len: f64 = 0,
    b_plate: f64 = 0.2,
    // Ring blocker: a small superconducting loop on the centre line in the mouth
    // of each squeeze. plug_t is the extra field it adds at its own centre.
    // plug_t = 0 means no ring.
    plug_t: f64 = 0,
    // Row of bumps: after the main squeeze, `cells` short pockets, each cell_len
    // long, where the field dips to cell_dip x the squeeze peak and rises back.
    // Field gate: two upright loops just behind each squeeze, one on each side of
    // the passage, making a sideways field across the centre line. gate_t is that
    // sideways field on the centre line. Loops sit at +/- gate_d (centre offset),
    // radius gate_r, gate_z metres past the squeeze. No wire in the passage.
    gate_t: f64 = 0,
    gate_d: f64 = 0.18,
    gate_r: f64 = 0.10,
    gate_z: f64 = 0.3,
    // Radio wave tuned to the ions' spiral rate where the field is rf_res x the
    // squeeze peak, just inside each squeeze. rf_e is the wave's electric field
    // (V/m), rotating the same way the ions spiral. Tuned to deuterium.
    rf_e: f64 = 0,
    rf_res: f64 = 0.8,
    rf_zone: f64 = 1.5, // applied over the last rf_zone metres inside each squeeze
    // Helical squeeze: inside the first pocket past each main squeeze, a
    // corkscrew-shaped ripple in the field. The spinning plasma sees the corkscrew
    // as moving, like a screw pump. helix_amp: ripple size as a fraction of the
    // pocket field at the plasma edge. helix_m: how many lobes around (1 or 2).
    // helix_sign flips the handedness (which way it pumps). Needs cells >= 1.
    // Electric plug: a positive voltage bump just past each squeeze that pushes
    // ions back along the field, whatever direction they are moving. eplug_v is
    // the bump height (volts), centred eplug_z metres past the squeeze, eplug_w wide.
    // Spin shear: the voltage on field line with flux psi goes as (psi/psi_edge)^shear_p.
    // shear_p = 1 is rigid spin (every layer turns at the same rate, no shear);
    // above 1 the outer layers spin faster than the inner ones.
    shear_p: f64 = 1,
    // Still outer layer: the outermost still_frac of the flux (the layers landing on
    // the plate edge and its insulators) gets no voltage step, so it barely spins.
    still_frac: f64 = 0,
    eplug_v: f64 = 0,
    eplug_z: f64 = 0.5,
    eplug_w: f64 = 0.25,
    helix_amp: f64 = 0,
    helix_m: u32 = 1,
    helix_lambda: f64 = 1.0,
    helix_sign: f64 = 1,
    cells: usize = 0,
    cell_len: f64 = 1.0,
    cell_dip: f64 = 0.5,
    ring_r: f64 = 0.04, // loop radius, m
    ring_w: f64 = 0.01, // housing thickness around the wire (radius of the tube), m
};

pub const Result = struct {
    t: []f64, // sample times (microseconds)
    kept: []f64, // fraction still confined
    lost_ends: usize,
    lost_wall: usize,
    passed_squeeze: usize, // ions that got past the squeeze at least once
    lost_ring: usize, // ions that hit a ring housing
    rf_work: f64, // joules the radio wave put into all simulated ions together
    rf_omega: f64, // rad/s
    // losses sorted by where each ion started: 5 bands from the centre line out
    started_in_band: [5]usize,
    lost_in_band: [5]usize,
    omega: f64, // rad/s
    pub fn deinit(self: Result, gpa: std.mem.Allocator) void {
        gpa.free(self.t);
        gpa.free(self.kept);
    }
};

const V3 = [3]f64;

inline fn dot(a: V3, b: V3) f64 {
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
}
inline fn cross(a: V3, b: V3) V3 {
    return .{ a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0] };
}
inline fn add(a: V3, b: V3) V3 {
    return .{ a[0] + b[0], a[1] + b[1], a[2] + b[2] };
}
inline fn sub(a: V3, b: V3) V3 {
    return .{ a[0] - b[0], a[1] - b[1], a[2] - b[2] };
}
inline fn scale(a: V3, s: f64) V3 {
    return .{ a[0] * s, a[1] * s, a[2] * s };
}

const Fields = struct {
    p: Params,
    k: f64, // pi / L

    fn cellsEnd(f: Fields) f64 {
        return 0.5 * f.p.length + @as(f64, @floatFromInt(f.p.cells)) * f.p.cell_len;
    }
    fn bz(f: Fields, z: f64) f64 {
        const half = 0.5 * f.p.length;
        const az = @abs(z);
        const peak = f.p.b0 * f.p.mirror;
        if (az <= half) {
            const s = @sin(f.k * z);
            return f.p.b0 * (1 + (f.p.mirror - 1) * s * s);
        }
        const ce = f.cellsEnd();
        if (az < ce) {
            const s = @sin(std.math.pi * (az - half) / f.p.cell_len);
            return peak * (1 - (1 - f.p.cell_dip) * s * s);
        }
        if (f.p.fan_len <= 0) {
            const s = @sin(f.k * z);
            return f.p.b0 * (1 + (f.p.mirror - 1) * s * s);
        }
        const u = @min(1.0, (az - ce) / f.p.fan_len);
        const c = @cos(0.5 * std.math.pi * u);
        return f.p.b_plate + (peak - f.p.b_plate) * c * c;
    }
    fn dbz(f: Fields, z: f64) f64 {
        const half = 0.5 * f.p.length;
        const az = @abs(z);
        const peak = f.p.b0 * f.p.mirror;
        if (az <= half) {
            return f.p.b0 * (f.p.mirror - 1) * f.k * @sin(2 * f.k * z);
        }
        const ce = f.cellsEnd();
        var d: f64 = 0;
        if (az < ce) {
            const kk = std.math.pi / f.p.cell_len;
            d = -peak * (1 - f.p.cell_dip) * kk * @sin(2 * kk * (az - half));
        } else if (f.p.fan_len <= 0) {
            return f.p.b0 * (f.p.mirror - 1) * f.k * @sin(2 * f.k * z);
        } else {
            if (az >= ce + f.p.fan_len) return 0;
            const u = (az - ce) / f.p.fan_len;
            d = -(peak - f.p.b_plate) * (0.5 * std.math.pi / f.p.fan_len) * @sin(std.math.pi * u);
        }
        return if (z < 0) -d else d;
    }
    fn eval(f: Fields, x: V3, e: *V3, b: *V3) void {
        const z = x[2];
        const bzv = f.bz(z);
        const d = f.dbz(z);
        b.* = .{ -0.5 * x[0] * d, -0.5 * x[1] * d, bzv };
        if (f.p.plug_t > 0) {
            const half = 0.5 * f.p.length;
            ringAdd(f.p, x, half, b);
            ringAdd(f.p, x, -half, b);
        }
        if (f.p.gate_t > 0) gateAdd(f.p, x, b);
        if (f.p.helix_amp > 0 and f.p.cells > 0) helixAdd(f.p, x, b);
        // Voltage is constant along field lines and grows with the flux enclosed,
        // so E = -(2V / (B0 a^2)) * grad(flux). grad(flux) = (r Bz) r_hat - (r Br) z_hat.
        var c = 2 * f.p.volts / (f.p.b0 * f.p.radius * f.p.radius);
        if (f.p.shear_p != 1 or f.p.still_frac > 0) {
            const r2s = x[0] * x[0] + x[1] * x[1];
            const frac = @max(1e-12, 0.5 * r2s * bzv / (0.5 * f.p.radius * f.p.radius * f.p.b0));
            c *= f.p.shear_p * std.math.pow(f64, frac, f.p.shear_p - 1) * stillTaper(f.p, frac);
        }
        const r_br = x[0] * b[0] + x[1] * b[1];
        e.* = .{ -c * x[0] * b[2], -c * x[1] * b[2], c * r_br };
        if (f.p.gate_t > 0 or f.p.helix_amp > 0) {
            // keep voltage constant along field lines: drop any push along the field
            const bb = dot(b.*, b.*);
            const along = dot(e.*, b.*) / bb;
            e.* = sub(e.*, scale(b.*, along));
        }
        if (f.p.eplug_v > 0) {
            const zc = 0.5 * f.p.length + f.p.eplug_z;
            const dd = @abs(z) - zc;
            const w = f.p.eplug_w;
            const g = @exp(-(dd * dd) / (w * w));
            const ez = f.p.eplug_v * 2 * dd / (w * w) * g; // -d(phi)/d|z|
            e[2] += if (z >= 0) ez else -ez;
        }
    }
    fn flux(f: Fields, x: V3) f64 {
        const r2 = x[0] * x[0] + x[1] * x[1];
        var psi = 0.5 * r2 * f.bz(x[2]);
        if (f.p.plug_t > 0) {
            const half = 0.5 * f.p.length;
            psi += ringFlux(f.p, x, half) + ringFlux(f.p, x, -half);
        }
        return psi;
    }
    fn hitsGate(f: Fields, x: V3) bool {
        if (f.p.gate_t <= 0) return false;
        const zg = 0.5 * f.p.length + f.p.gate_z;
        const w2 = f.p.ring_w * f.p.ring_w;
        const sides = [_]f64{ 1, -1 };
        const ends = [_]f64{ 1, -1 };
        for (ends) |se| {
            const dz = x[2] - se * zg;
            if (@abs(dz) > f.p.gate_r + f.p.ring_w) continue;
            for (sides) |sx| {
                const dx = x[0] - sx * f.p.gate_d;
                const rho = @sqrt(x[1] * x[1] + dz * dz);
                const dr = rho - f.p.gate_r;
                if (dr * dr + dx * dx < w2) return true;
            }
        }
        return false;
    }
    fn hitsRing(f: Fields, x: V3) bool {
        if (f.p.plug_t <= 0) return false;
        const half = 0.5 * f.p.length;
        const rho = @sqrt(x[0] * x[0] + x[1] * x[1]);
        const dr = rho - f.p.ring_r;
        const w2 = f.p.ring_w * f.p.ring_w;
        const d1 = x[2] - half;
        const d2 = x[2] + half;
        return dr * dr + d1 * d1 < w2 or dr * dr + d2 * d2 < w2;
    }
    /// Field strength on the axis at position z (public for the plant model).
    pub fn axisField(f: Fields, z: f64) f64 {
        return f.bz(z);
    }
    /// Outside the outermost field line (the one at radius a in the middle)?
    fn outside(f: Fields, x: V3) bool {
        return f.flux(x) >= 0.5 * f.p.radius * f.p.radius * f.p.b0;
    }
};


// ---- ring blocker field (exact field of a circular current loop)

/// Complete elliptic integrals K(m), E(m) by the arithmetic-geometric mean.
fn ellipticKE(m: f64) [2]f64 {
    var a: f64 = 1;
    var b: f64 = @sqrt(@max(1e-300, 1 - m));
    var sum: f64 = 0.5 * m; // 2^(n-1) c_n^2 for n = 0
    var pow2: f64 = 1;
    for (0..30) |_| {
        const c = 0.5 * (a - b);
        const an = 0.5 * (a + b);
        b = @sqrt(a * b);
        a = an;
        sum += pow2 * c * c;
        pow2 *= 2;
        if (@abs(c) < 1e-15) break;
    }
    const k = std.math.pi / (2 * a);
    return .{ k, k * (1 - sum) };
}

/// Current in the loop that adds plug_t tesla at the loop's centre.
fn ringCurrent(p: Params) f64 {
    return 2 * p.ring_r * p.plug_t / (4e-7 * std.math.pi);
}

/// Add the field of a loop centred on the axis at z0.
fn ringAdd(p: Params, x: V3, z0: f64, b: *V3) void {
    const zeta = x[2] - z0;
    if (@abs(zeta) > 1.0) return; // negligible beyond 1 m for a few-cm loop
    const r0 = p.ring_r;
    const rho = @sqrt(x[0] * x[0] + x[1] * x[1]);
    const mu_i = 4e-7 * std.math.pi * ringCurrent(p);
    const q = (r0 + rho) * (r0 + rho) + zeta * zeta;
    const g = (r0 - rho) * (r0 - rho) + zeta * zeta;
    const m = 4 * r0 * rho / q;
    const ke = ellipticKE(m);
    const pre = mu_i / (2 * std.math.pi * @sqrt(q));
    const bz_l = pre * (ke[0] + (r0 * r0 - rho * rho - zeta * zeta) / g * ke[1]);
    b[2] += bz_l;
    if (rho > 1e-9) {
        const br = pre * zeta / rho * (-ke[0] + (r0 * r0 + rho * rho + zeta * zeta) / g * ke[1]);
        b[0] += br * x[0] / rho;
        b[1] += br * x[1] / rho;
    }
}

/// Flux (rho * A_phi) of a loop centred at z0, for the wall check.
fn ringFlux(p: Params, x: V3, z0: f64) f64 {
    const zeta = x[2] - z0;
    if (@abs(zeta) > 1.0) return 0;
    const r0 = p.ring_r;
    const rho = @sqrt(x[0] * x[0] + x[1] * x[1]);
    if (rho < 1e-9) return 0;
    const mu_i = 4e-7 * std.math.pi * ringCurrent(p);
    const q = (r0 + rho) * (r0 + rho) + zeta * zeta;
    const m = 4 * r0 * rho / q;
    const k = @sqrt(m);
    const ke = ellipticKE(m);
    const a_phi = mu_i / (std.math.pi * k) * @sqrt(r0 / rho) * ((1 - 0.5 * m) * ke[0] - ke[1]);
    return rho * a_phi;
}


/// Current in each gate loop so the pair makes gate_t sideways on the centre line.
fn gateCurrent(p: Params) f64 {
    const r = p.gate_r;
    const d = p.gate_d;
    const per_amp = 4e-7 * std.math.pi * r * r / (2 * std.math.pow(f64, r * r + d * d, 1.5));
    return p.gate_t / (2 * per_amp);
}

/// One loop whose own axis points along x, centred at (xc, 0, zc).
fn loopAlongX(p: Params, x: V3, xc: f64, zc: f64, current: f64, b: *V3) void {
    const ax = x[0] - xc; // along the loop's axis
    const dy = x[1];
    const dz = x[2] - zc;
    if (@abs(dz) > 1.0) return;
    const rho = @sqrt(dy * dy + dz * dz);
    const r0 = p.gate_r;
    const mu_i = 4e-7 * std.math.pi * current;
    const q = (r0 + rho) * (r0 + rho) + ax * ax;
    const g = (r0 - rho) * (r0 - rho) + ax * ax;
    const m = 4 * r0 * rho / q;
    const ke = ellipticKE(m);
    const pre = mu_i / (2 * std.math.pi * @sqrt(q));
    b[0] += pre * (ke[0] + (r0 * r0 - rho * rho - ax * ax) / g * ke[1]);
    if (rho > 1e-9) {
        const br = pre * ax / rho * (-ke[0] + (r0 * r0 + rho * rho + ax * ax) / g * ke[1]);
        b[1] += br * dy / rho;
        b[2] += br * dz / rho;
    }
}

fn gateAdd(p: Params, x: V3, b: *V3) void {
    const zg = 0.5 * p.length + p.gate_z;
    const cur = gateCurrent(p);
    loopAlongX(p, x, p.gate_d, zg, cur, b);
    loopAlongX(p, x, -p.gate_d, zg, cur, b);
    loopAlongX(p, x, p.gate_d, -zg, cur, b);
    loopAlongX(p, x, -p.gate_d, -zg, cur, b);
}


/// Modified Bessel function of the first kind, order m (series; fine for x < 30).
fn besselI(m: u32, x: f64) f64 {
    var term: f64 = 1;
    for (0..m) |j| term *= 0.5 * x / @as(f64, @floatFromInt(j + 1));
    var sum = term;
    const q = 0.25 * x * x;
    var j: f64 = 1;
    while (j < 60) : (j += 1) {
        term *= q / (j * (j + @as(f64, @floatFromInt(m))));
        sum += term;
        if (term < 1e-16 * sum) break;
    }
    return sum;
}

/// Add the corkscrew ripple. It is the gradient of a smooth potential, so it is
/// a real magnetic field with no sources; a gentle on/off envelope over the
/// pocket keeps it local.
fn helixAdd(p: Params, x: V3, b: *V3) void {
    const half = 0.5 * p.length;
    const az = @abs(x[2]);
    const len = p.cell_len;
    const sd = az - half; // distance into the pocket
    if (sd <= 0 or sd >= len) return;
    const k = 2 * std.math.pi / p.helix_lambda;
    const b_pocket = p.b0 * p.mirror * p.cell_dip;
    const r_edge = p.radius * @sqrt(p.b0 / b_pocket);
    const m = p.helix_m;
    const mf: f64 = @floatFromInt(m);
    const amp = p.helix_amp * b_pocket / (k * besselI(m, k * r_edge));
    const w = @sin(std.math.pi * sd / len);
    const a = amp * w * w;
    const r = @sqrt(x[0] * x[0] + x[1] * x[1]);
    const th = std.math.atan2(x[1], x[0]);
    const phase = mf * th - p.helix_sign * k * sd;
    const sp = @sin(phase);
    const cp = @cos(phase);
    const kr = k * r;
    const im = besselI(m, kr);
    const dim = 0.5 * (besselI(m - 1, kr) + besselI(m + 1, kr)); // I_m'
    const br = a * k * dim * sp;
    const btheta = if (r > 1e-9) a * mf / r * im * cp else (if (m == 1) a * 0.5 * k * cp else 0);
    const dchi_ds = -a * p.helix_sign * k * im * cp;
    const ct = @cos(th);
    const st = @sin(th);
    b[0] += br * ct - btheta * st;
    b[1] += br * st + btheta * ct;
    b[2] += if (x[2] >= 0) dchi_ds else -dchi_ds;
}

/// Deterministic scrambler: same (ion, step) always gives the same number in [0,1).
fn scramble(a: u64, b: u64) f64 {
    var z: u64 = a *% 0x9E3779B97F4A7C15 +% b *% 0xD1B54A32D192ED03 +% 0x632BE59BD9B4E019;
    z = (z ^ (z >> 30)) *% 0xBF58476D1CE4E5B9;
    z = (z ^ (z >> 27)) *% 0x94D049BB133111EB;
    z ^= z >> 31;
    return @as(f64, @floatFromInt(z >> 11)) * (1.0 / 9007199254740992.0);
}

/// Halton low-discrepancy point (evenly spread, no chance involved).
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

/// Inverse of the bell curve's cumulative area (good to ~1e-3; plenty here).
fn normalFromUniform(u_in: f64) f64 {
    const u = std.math.clamp(u_in, 1e-9, 1 - 1e-9);
    const t = if (u < 0.5) @sqrt(-2 * @log(u)) else @sqrt(-2 * @log(1 - u));
    const num = 2.515517 + 0.802853 * t + 0.010328 * t * t;
    const den = 1 + 1.432788 * t + 0.189269 * t * t + 0.001308 * t * t * t;
    const x = t - num / den;
    return if (u < 0.5) -x else x;
}

/// Turn velocity v by a small angle `ang` in a direction picked by `u`.
fn nudge(v: V3, ang: f64, u: f64) V3 {
    const speed = @sqrt(dot(v, v));
    if (speed == 0) return v;
    const n = scale(v, 1 / speed);
    const helper: V3 = if (@abs(n[0]) < 0.9) .{ 1, 0, 0 } else .{ 0, 1, 0 };
    var e1 = cross(n, helper);
    e1 = scale(e1, 1 / @sqrt(dot(e1, e1)));
    const e2 = cross(n, e1);
    const phi = 2 * std.math.pi * u;
    const side = add(scale(e1, @cos(phi)), scale(e2, @sin(phi)));
    return add(scale(v, @cos(ang)), scale(side, speed * @sin(ang)));
}

/// 1 inside the spinning core, easing to 0 across a thin band into the still layer.
pub fn stillTaper(p: Params, frac: f64) f64 {
    if (p.still_frac <= 0) return 1;
    const xs = 1 - p.still_frac;
    const band = 0.08;
    if (frac <= xs - band) return 1;
    if (frac >= xs) return 0;
    const u = (frac - (xs - band)) / band;
    const cv = @cos(0.5 * std.math.pi * u);
    return cv * cv;
}

/// Fastest speed anywhere in the middle (m/s): at the outer edge of the spinning core.
pub fn peakSpeed(p: Params) f64 {
    const xs = 1 - p.still_frac;
    return 2 * p.volts * p.shear_p / (p.b0 * p.radius) * std.math.pow(f64, xs, p.shear_p - 0.5);
}

/// Spin rate of the outermost layer (rad/s).
pub fn spinRate(p: Params) f64 {
    return 2 * p.volts * p.shear_p / (p.b0 * p.radius * p.radius);
}

/// Spin rate of the layer passing radius r in the middle.
pub fn spinRateAt(p: Params, r: f64) f64 {
    const x = r * r / (p.radius * p.radius);
    return spinRate(p) * std.math.pow(f64, x, p.shear_p - 1) * stillTaper(p, x);
}

/// Height of the spin "gravity" hill an ion must climb to reach an end,
/// for an ion on the field line passing radius r at the middle. In keV.
pub fn spinBarrierKev(p: Params, r_mid: f64) f64 {
    const w = spinRateAt(p, r_mid);
    const joules = 0.5 * deuteron_mass * w * w * r_mid * r_mid * (1 - 1 / p.mirror);
    return joules / (1e3 * e_charge);
}

pub fn run(gpa: std.mem.Allocator, p: Params) !Result {
    const f = Fields{ .p = p, .k = std.math.pi / p.length };
    const qm = e_charge / deuteron_mass;
    const omega_max = qm * (p.b0 * p.mirror + 2.5 * p.plug_t + 3 * p.gate_t);
    const dt = 0.08 / omega_max;
    const steps: usize = @intFromFloat(@ceil(p.t_end / dt));
    const kick_every: usize = 40;
    const kick_ang = @sqrt(2 * p.nu_hz * dt * @as(f64, @floatFromInt(kick_every)));
    const vth = @sqrt(p.t_kev * 1e3 * e_charge / deuteron_mass);
    const half = 0.5 * p.length;
    const plate_z = half + @as(f64, @floatFromInt(p.cells)) * p.cell_len + p.fan_len;

    const t_out = try gpa.alloc(f64, p.samples + 1);
    errdefer gpa.free(t_out);
    const kept = try gpa.alloc(f64, p.samples + 1);
    errdefer gpa.free(kept);
    const alive_at = try gpa.alloc(usize, p.samples + 1);
    defer gpa.free(alive_at);
    @memset(alive_at, 0);

    var lost_ends: usize = 0;
    var lost_wall: usize = 0;
    var passed: usize = 0;
    var lost_ring: usize = 0;
    var rf_work: f64 = 0;
    const rf_omega = qm * p.rf_res * p.b0 * p.mirror;
    var started_in_band = [5]usize{ 0, 0, 0, 0, 0 };
    var lost_in_band = [5]usize{ 0, 0, 0, 0, 0 };

    for (0..p.ions) |i| {
        // start in the middle slice, spread evenly over the inner 60% of the radius
        const rr = 0.6 * p.radius * @sqrt(halton(i, 2));
        const th = 2 * std.math.pi * halton(i, 3);
        var x: V3 = .{ rr * @cos(th), rr * @sin(th), 0.1 * p.length * (halton(i, 5) - 0.5) };
        var v: V3 = .{
            vth * normalFromUniform(halton(i, 7)),
            vth * normalFromUniform(halton(i, 11)),
            vth * normalFromUniform(halton(i, 13)),
        };
        var e: V3 = undefined;
        var b: V3 = undefined;
        f.eval(x, &e, &b);
        const drift = scale(cross(e, b), 1 / dot(b, b)); // spin with the plasma
        v = add(v, drift);

        var alive = true;
        var got_past = false;
        var s: usize = 0;
        var next_sample: usize = 0;
        while (s <= steps) : (s += 1) {
            const sidx = (s * p.samples) / steps;
            while (next_sample <= sidx and next_sample <= p.samples) : (next_sample += 1) {
                if (alive) alive_at[next_sample] += 1;
            }
            if (!alive or s == steps) break;

            // standard magnetic push step: half electric kick, magnetic turn, half electric kick
            f.eval(x, &e, &b);
            var erf: V3 = .{ 0, 0, 0 };
            if (p.rf_e > 0) {
                const az = @abs(x[2]);
                if (az < half and az > half - p.rf_zone) {
                    const tt = @as(f64, @floatFromInt(s)) * dt + 0.5 * dt;
                    // positive ions spiral clockwise seen from +z; the wave turns with them
                    erf = .{ p.rf_e * @cos(rf_omega * tt), -p.rf_e * @sin(rf_omega * tt), 0 };
                    e = add(e, erf);
                }
            }
            const v_before = v;
            const h = 0.5 * qm * dt;
            const vm = add(v, scale(e, h));
            const tv = scale(b, h);
            const sv = scale(tv, 2 / (1 + dot(tv, tv)));
            const vp = add(vm, cross(add(vm, cross(vm, tv)), sv));
            v = add(vp, scale(e, h));
            if (p.rf_e > 0) rf_work += e_charge * dot(erf, scale(add(v, v_before), 0.5)) * dt;
            x = add(x, scale(v, dt));

            if (s % kick_every == 0 and p.nu_hz > 0) {
                f.eval(x, &e, &b);
                const u = scale(cross(e, b), 1 / dot(b, b));
                v = add(nudge(sub(v, u), kick_ang, scramble(i, s)), u);
            }

            if (!got_past and @abs(x[2]) > half) {
                got_past = true;
                passed += 1;
            }
            if (f.hitsRing(x) or f.hitsGate(x)) {
                alive = false;
                lost_ring += 1;
            } else if (@abs(x[2]) >= plate_z) {
                alive = false;
                lost_ends += 1;
            } else if (f.outside(x)) {
                alive = false;
                lost_wall += 1;
            }
        }
        while (next_sample <= p.samples) : (next_sample += 1) {
            if (alive) alive_at[next_sample] += 1;
        }
        const band: usize = @min(4, @as(usize, @intFromFloat(rr / (0.6 * p.radius) * 5)));
        started_in_band[band] += 1;
        if (!alive) lost_in_band[band] += 1;
    }

    const n: f64 = @floatFromInt(p.ions);
    for (0..p.samples + 1) |k| {
        t_out[k] = p.t_end * 1e6 * @as(f64, @floatFromInt(k)) / @as(f64, @floatFromInt(p.samples));
        kept[k] = @as(f64, @floatFromInt(alive_at[k])) / n;
    }
    return .{ .t = t_out, .kept = kept, .lost_ends = lost_ends, .lost_wall = lost_wall, .passed_squeeze = passed, .lost_ring = lost_ring, .rf_work = rf_work, .rf_omega = rf_omega, .started_in_band = started_in_band, .lost_in_band = lost_in_band, .omega = spinRate(p) };
}

test "no spin, no collisions: losses only from the initial escape cone" {
    const gpa = std.testing.allocator;
    const r = try run(gpa, .{ .ions = 100, .nu_hz = 0, .t_end = 20e-6, .samples = 10 });
    defer r.deinit(gpa);
    // with mirror ratio 5 roughly 1 - sqrt(1 - 1/5) ~ 10% start inside the cone
    try std.testing.expect(r.kept[r.kept.len - 1] > 0.75);
    try std.testing.expect(r.kept[r.kept.len - 1] < 0.98);
}

test "spin barrier grows with voltage squared" {
    const a = spinBarrierKev(.{ .volts = 50e3 }, 0.1);
    const b = spinBarrierKev(.{ .volts = 100e3 }, 0.1);
    try std.testing.expectApproxEqRel(4.0, b / a, 1e-9);
}

// ------------------------------------------------------------ end plates
//
// The voltage reaches the plasma through the end plates: concentric metal rings
// separated by insulating gaps. Each field line ends on one ring, and the
// ring holds that field line's voltage. Two things limit how much voltage the
// plate can carry:
//
// 1. Gap arcing. Neighbouring rings sit at different voltages. If the field
//    across the gap between them is too strong, it arcs. Because the voltage
//    goes as radius squared, the outermost gap takes the most. Ring pitch is
//    r_end / N and the gap is a fixed fraction of the pitch, so the worst gap
//    field is 2V / (gap_frac * r_end), whatever N is. More rings don't help;
//    only a wider plate does. And the plate radius is r_end = a / sqrt(squeeze),
//    so squeezing the ends harder shrinks the plate and lowers the voltage it
//    can hold.
//
// 2. Gas ionization speed limit (soft). Near the plates there is always some
//    neutral gas. When spinning plasma sweeps through it faster than about
//    sqrt(2 * ionization energy / mass), the spin's energy goes into ionizing
//    the gas instead of speeding the plasma up. The spin stalls there unless the
//    gas is kept very thin. For deuterium that's about 36 km/s.

pub const PlateParams = struct {
    gap_field: f64 = 10e6, // V/m the insulating gaps hold before arcing (illustrative)
    gap_frac: f64 = 0.3, // gap width as a fraction of ring pitch
    rings: usize = 8,
    ionize_ev: f64 = 13.6, // energy to knock the electron off a hydrogen/deuterium atom
};

pub const PlateReport = struct {
    r_end: f64, // m, plasma radius at the plate
    worst_gap_field: f64, // V/m at the applied voltage
    v_arc: f64, // V, highest voltage before the outer gap arcs
    gas_speed_limit: f64, // m/s
    v_gas: f64, // V, voltage where plasma at the plate edge hits the gas limit
    edge_speed_mid: f64, // m/s, plasma speed at the outer edge in the middle
    edge_speed_plate: f64, // m/s, at the plate edge
    hill_at_arc_kev: f64, // spin hill at r=a/2 when running at v_arc
};

pub fn plate(p: Params, pp: PlateParams) PlateReport {
    const r_end = if (p.fan_len > 0) p.radius * @sqrt(p.b0 / p.b_plate) else p.radius / @sqrt(p.mirror);
    const v_arc = pp.gap_field * pp.gap_frac * r_end / 2;
    const v_crit = @sqrt(2 * pp.ionize_ev * e_charge / deuteron_mass);
    const w = spinRate(p);
    // speed at plate edge = w * r_end = 2V/(B0 a^2) * a/sqrt(R)
    const v_gas = v_crit * p.b0 * p.radius * p.radius / (2 * r_end);
    var at_arc = p;
    at_arc.volts = v_arc;
    return .{
        .r_end = r_end,
        .worst_gap_field = 2 * p.volts / (pp.gap_frac * r_end),
        .v_arc = v_arc,
        .gas_speed_limit = v_crit,
        .v_gas = v_gas,
        .edge_speed_mid = w * p.radius,
        .edge_speed_plate = w * r_end,
        .hill_at_arc_kev = spinBarrierKev(at_arc, 0.5 * p.radius),
    };
}

/// Voltage on each ring and across each gap, outermost gap last.
pub fn ringVolts(p: Params, pp: PlateParams, out_ring: []f64, out_gap: []f64) void {
    const n: f64 = @floatFromInt(pp.rings);
    for (0..pp.rings) |k| {
        const rk = (@as(f64, @floatFromInt(k)) + 0.5) / n; // ring centre, fraction of r_end
        out_ring[k] = p.volts * rk * rk;
        if (k > 0) out_gap[k - 1] = out_ring[k] - out_ring[k - 1];
    }
}

test "more rings don't raise the arc limit; a wider plate does" {
    const a = plate(.{ .mirror = 5 }, .{ .rings = 4 });
    const b = plate(.{ .mirror = 5 }, .{ .rings = 40 });
    try std.testing.expectApproxEqRel(a.v_arc, b.v_arc, 1e-12);
    const c = plate(.{ .mirror = 5, .radius = 0.4 }, .{});
    try std.testing.expectApproxEqRel(2.0, c.v_arc / a.v_arc, 1e-12);
}

test "with the plate limiting voltage, the hill peaks at a squeeze of 2" {
    var best_r: f64 = 0;
    var best_h: f64 = 0;
    var r: f64 = 1.1;
    while (r < 10) : (r += 0.01) {
        const h = plate(.{ .mirror = r }, .{}).hill_at_arc_kev;
        if (h > best_h) {
            best_h = h;
            best_r = r;
        }
    }
    try std.testing.expectApproxEqAbs(2.0, best_r, 0.02);
}

test "fan: field falls smoothly from the squeeze to the plate" {
    const p = Params{ .b0 = 3, .mirror = 5, .fan_len = 1, .b_plate = 0.2 };
    const f = Fields{ .p = p, .k = std.math.pi / p.length };
    try std.testing.expectApproxEqRel(15.0, f.bz(1.0), 1e-9);
    try std.testing.expectApproxEqRel(0.2, f.bz(2.0), 1e-9);
    try std.testing.expect(f.bz(1.5) < 15 and f.bz(1.5) > 0.2);
    try std.testing.expectApproxEqAbs(0.0, f.dbz(1.0), 1e-9);
}

test "fan plate holds far more voltage than a plate at the squeeze" {
    const a = plate(.{ .b0 = 3, .mirror = 5, .radius = 0.3 }, .{});
    const b = plate(.{ .b0 = 3, .mirror = 5, .radius = 0.3, .fan_len = 1, .b_plate = 0.2 }, .{});
    try std.testing.expect(b.v_arc / a.v_arc > 8);
}

/// Loss time measured from the tail of a run (after the first rush out of the
/// escape cone), in seconds of simulated time. Returns inf if nothing was lost.
pub fn tailLossTime(r: Result, t_end: f64) f64 {
    const n = r.kept.len - 1;
    const start = n * 3 / 10;
    const k1 = r.kept[start];
    const k2 = r.kept[n];
    if (k2 <= 0 or k1 <= k2) return std.math.inf(f64);
    const dt = t_end * @as(f64, @floatFromInt(n - start)) / @as(f64, @floatFromInt(n));
    return dt / @log(k1 / k2);
}

test "ring: field at loop centre equals plug_t, and K/E match known values" {
    const ke = ellipticKE(0.5);
    try std.testing.expectApproxEqRel(1.8540746773, ke[0], 1e-9);
    try std.testing.expectApproxEqRel(1.3506438810, ke[1], 1e-9);
    const p = Params{ .plug_t = 10, .ring_r = 0.04, .length = 10 };
    var b: V3 = .{ 0, 0, 0 };
    ringAdd(p, .{ 0, 0, 5 }, 5, &b);
    try std.testing.expectApproxEqRel(10.0, b[2], 1e-9);
}

test "general E matches the old slender-tube formula with no ring" {
    const p = Params{ .volts = 1e5 };
    const f = Fields{ .p = p, .k = std.math.pi / p.length };
    var e: V3 = undefined;
    var b: V3 = undefined;
    const x: V3 = .{ 0.05, 0.02, 0.3 };
    f.eval(x, &e, &b);
    const c = p.volts / (p.b0 * p.radius * p.radius);
    const r2 = x[0] * x[0] + x[1] * x[1];
    try std.testing.expectApproxEqRel(-2 * c * f.bz(x[2]) * x[0], e[0], 1e-12);
    try std.testing.expectApproxEqRel(-c * r2 * f.dbz(x[2]), e[2], 1e-12);
}

test "cells: field dips between peaks and returns to the squeeze peak" {
    const p = Params{ .b0 = 3, .mirror = 5, .length = 10, .cells = 3, .cell_len = 1, .cell_dip = 0.5, .fan_len = 2 };
    const f = Fields{ .p = p, .k = std.math.pi / p.length };
    try std.testing.expectApproxEqRel(15.0, f.bz(5.0), 1e-9);
    try std.testing.expectApproxEqRel(7.5, f.bz(5.5), 1e-9);
    try std.testing.expectApproxEqRel(15.0, f.bz(6.0), 1e-9);
    try std.testing.expectApproxEqRel(15.0, f.bz(8.0), 1e-9);
    try std.testing.expectApproxEqRel(0.2, f.bz(10.0), 1e-9);
}

test "gate pair makes gate_t sideways on the centre line" {
    const p = Params{ .gate_t = 5, .length = 10 };
    var b: V3 = .{ 0, 0, 0 };
    gateAdd(p, .{ 0, 0, 5.3 }, &b);
    try std.testing.expectApproxEqRel(5.0, b[0], 1e-6);
    try std.testing.expectApproxEqAbs(0.0, b[1], 1e-9);
}

test "Bessel I matches known values" {
    try std.testing.expectApproxEqRel(1.2660658778, besselI(0, 1), 1e-9);
    try std.testing.expectApproxEqRel(0.5651591040, besselI(1, 1), 1e-9);
    try std.testing.expectApproxEqRel(0.6889484477, besselI(2, 2), 1e-9);
}

test "helix field has no sources (divergence ~ 0 away from envelope edges)" {
    const p = Params{ .length = 10, .cells = 1, .cell_len = 3, .cell_dip = 0.2, .helix_amp = 0.3, .mirror = 5, .b0 = 3 };
    const h = 1e-5;
    const x0: V3 = .{ 0.07, 0.04, 6.5 };
    var bp: V3 = .{ 0, 0, 0 };
    var bm: V3 = .{ 0, 0, 0 };
    var div: f64 = 0;
    for (0..3) |i| {
        var xp = x0;
        var xm = x0;
        xp[i] += h;
        xm[i] -= h;
        bp = .{ 0, 0, 0 };
        bm = .{ 0, 0, 0 };
        helixAdd(p, xp, &bp);
        helixAdd(p, xm, &bm);
        div += (bp[i] - bm[i]) / (2 * h);
    }
    var b0v: V3 = .{ 0, 0, 0 };
    helixAdd(p, x0, &b0v);
    const scale_b = @sqrt(dot(b0v, b0v)) * 2 * std.math.pi / p.helix_lambda;
    // envelope makes a small leftover; it must be well under the ripple's own gradient
    try std.testing.expect(@abs(div) < 0.25 * scale_b);
}

/// Field on the axis where the electric plug sits.
pub fn plugField(p: Params) f64 {
    const f = Fields{ .p = p, .k = std.math.pi / p.length };
    return f.axisField(0.5 * p.length + p.eplug_z);
}

test "electric plug turns back a slow ion moving straight down the axis" {
    const p = Params{ .eplug_v = 20e3, .volts = 0, .fan_len = 2, .b_plate = 0.2, .length = 10 };
    const f = Fields{ .p = p, .k = std.math.pi / p.length };
    // 10 keV deuteron moving straight out along the axis: plug is 20 kV, so it must stop
    var x: V3 = .{ 0, 0, 4.0 };
    var v: V3 = .{ 0, 0, @sqrt(2 * 10e3 * e_charge / deuteron_mass) };
    const qm = e_charge / deuteron_mass;
    const dt = 1e-10;
    var max_z: f64 = 0;
    for (0..400000) |_| {
        var e: V3 = undefined;
        var b: V3 = undefined;
        f.eval(x, &e, &b);
        const h = 0.5 * qm * dt;
        const vm = add(v, scale(e, h));
        const tv = scale(b, h);
        const sv = scale(tv, 2 / (1 + dot(tv, tv)));
        const vp = add(vm, cross(add(vm, cross(vm, tv)), sv));
        v = add(vp, scale(e, h));
        x = add(x, scale(v, dt));
        max_z = @max(max_z, x[2]);
        if (v[2] < 0) break;
    }
    try std.testing.expect(v[2] < 0); // turned around
    try std.testing.expect(max_z < 5.0 + p.eplug_z + p.eplug_w);
}
