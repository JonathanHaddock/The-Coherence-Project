//! Drive the circulation WITHOUT slowing the spin (heat one end, or shear only near one end).
//! Spin is held at full speed along the tube by field-line coupling (G relaxes to
//! full spin with time TAU), except in a short zone at the top where rings set a shear.
//! Heating: top end hotter by fraction HT (density lower there): adds a centrifugal
//! buoyancy source and weakens sorting where hot (E ~ 1/T).
//! Can end-ring voltages drive the up-the-middle / down-the-edge flow by themselves?
//!
//! Axisymmetric spinning fluid (the lithium ion fluid, weakly magnetized) in a closed
//! column, radius 1, length LAM. Unknowns: angular momentum G = r v_theta, swirl-plane
//! vorticity eta, streamfunction psi (u_z = psi_r / r, u_r = -psi_z / r).
//! The end rings set the spin at each end (v_theta = r * Omega_end(r)). If the two ends
//! spin differently, spin varies along the tube and centrifugal force differs along it:
//! that pushes a circulation. Side wall: stress-free. Ends: no-slip, closed (total reflux).
//! Velocity unit = edge spin speed (12 km/s); length unit = radius; Re = v a / viscosity.
//! Then the lithium-6 fraction is carried by that computed flow, with the spin sorting
//! (exponent E * Omega^2) and diffusion (radial D, axial kappa*D), and the end-to-end
//! separation is measured.
const std = @import("std");

const NR = 16;
const NZ = 160;
const LAM = 20.0;

const Drive = struct { name: []const u8, top: f64 = 1, top_shape: f64 = 0, ht: f64 = 0, shear: f64 = 0, zone: f64 = 0.1, tau: f64 = 0.5 }; // top end Omega = top*(1 - top_shape*r^2)/(1 - top_shape/2) normalized; bottom = 1

fn target(d: Drive, r: f64, zf: f64) f64 {
    if (zf > 1 - d.zone) return 1 - d.shear * r * r;
    return 1;
}

fn omegaEnd(d: Drive, r: f64, is_top: bool) f64 {
    if (!is_top) return 1.0;
    return d.top * (1 - d.top_shape * r * r);
}

const Field = struct { ur: [NZ + 1][NR + 1]f64, uz: [NZ + 1][NR + 1]f64, om: [NZ + 1][NR + 1]f64 };

fn solveFlow(d: Drive, re: f64, out: *Field) void {
    const dr: f64 = 1.0 / @as(f64, NR);
    const dz: f64 = LAM / @as(f64, NZ);
    var g = std.mem.zeroes([NZ + 1][NR + 1]f64);
    var e = std.mem.zeroes([NZ + 1][NR + 1]f64);
    var p = std.mem.zeroes([NZ + 1][NR + 1]f64);
    var gn: [NZ + 1][NR + 1]f64 = undefined;
    var en: [NZ + 1][NR + 1]f64 = undefined;
    // start with spin interpolated between the ends
    for (0..NZ + 1) |k| for (0..NR + 1) |i| {
        const r = @as(f64, @floatFromInt(i)) * dr;
        const f = @as(f64, @floatFromInt(k)) / @as(f64, NZ);
        g[k][i] = r * r * ((1 - f) * omegaEnd(d, r, false) + f * omegaEnd(d, r, true));
    };
    const nu = 1.0 / re;
    const dt = 0.2 * @min(dr * dr, dz * dz) / nu * 0.5;
    const t_end = 1.5 * re * 1.0 + 3 * LAM; // radial viscous time + a few axial transits
    var t: f64 = 0;
    var ur = std.mem.zeroes([NZ + 1][NR + 1]f64);
    var uz = std.mem.zeroes([NZ + 1][NR + 1]f64);
    while (t < t_end) : (t += dt) {
        // velocities from psi
        for (1..NZ) |k| for (1..NR) |i| {
            const r = @as(f64, @floatFromInt(i)) * dr;
            uz[k][i] = (p[k][i + 1] - p[k][i - 1]) / (2 * dr) / r;
            ur[k][i] = -(p[k + 1][i] - p[k - 1][i]) / (2 * dz) / r;
        };
        for (1..NZ) |k| for (1..NR) |i| {
            const r = @as(f64, @floatFromInt(i)) * dr;
            // upwind advection
            const a_r = ur[k][i];
            const a_z = uz[k][i];
            const gr = if (a_r > 0) (g[k][i] - g[k][i - 1]) / dr else (g[k][i + 1] - g[k][i]) / dr;
            const gz = if (a_z > 0) (g[k][i] - g[k - 1][i]) / dz else (g[k + 1][i] - g[k][i]) / dz;
            const lapg = (g[k][i + 1] - 2 * g[k][i] + g[k][i - 1]) / (dr * dr) - (g[k][i + 1] - g[k][i - 1]) / (2 * dr) / r + (g[k + 1][i] - 2 * g[k][i] + g[k - 1][i]) / (dz * dz);
            const zf = @as(f64, @floatFromInt(k)) / @as(f64, NZ);
            const force = (r * r * target(d, r, zf) - g[k][i]) / d.tau;
            gn[k][i] = g[k][i] + dt * (-a_r * gr - a_z * gz + nu * lapg + force);
            const er = if (a_r > 0) (e[k][i] - e[k][i - 1]) / dr else (e[k][i + 1] - e[k][i]) / dr;
            const ez = if (a_z > 0) (e[k][i] - e[k - 1][i]) / dz else (e[k + 1][i] - e[k][i]) / dz;
            const lape = (e[k][i + 1] - 2 * e[k][i] + e[k][i - 1]) / (dr * dr) + (e[k][i + 1] - e[k][i - 1]) / (2 * dr) / r + (e[k + 1][i] - 2 * e[k][i] + e[k - 1][i]) / (dz * dz) - e[k][i] / (r * r);
            const om2r = g[k][i] * g[k][i] / (r * r * r);
            const src = (g[k + 1][i] * g[k + 1][i] - g[k - 1][i] * g[k - 1][i]) / (2 * dz) / (r * r * r) - d.ht * om2r / LAM;
            en[k][i] = e[k][i] + dt * (-a_r * er - a_z * ez + a_r * e[k][i] / r + nu * lape + src);
        };
        for (1..NZ) |k| for (1..NR) |i| {
            g[k][i] = gn[k][i];
            e[k][i] = en[k][i];
        };
        // boundaries: ends set spin; side wall stress-free (G ~ r^2 locally), eta=0
        for (0..NR + 1) |i| {
            const r = @as(f64, @floatFromInt(i)) * dr;
            g[0][i] = r * r * omegaEnd(d, r, false);
            g[NZ][i] = r * r * omegaEnd(d, r, true) * target(d, r, 1.0);
        }
        for (1..NZ) |k| {
            g[k][NR] = g[k][NR - 1] / ((1 - dr) * (1 - dr));
            g[k][0] = 0;
            e[k][NR] = 0;
            e[k][0] = 0;
        }
        // psi: SOR a few sweeps on  psi_rr - psi_r/r + psi_zz = -r eta
        for (0..6) |_| {
            for (1..NZ) |k| for (1..NR) |i| {
                const r = @as(f64, @floatFromInt(i)) * dr;
                const cr = 1 / (dr * dr);
                const cz = 1 / (dz * dz);
                const rhs = -r * e[k][i];
                const s = cr * (p[k][i + 1] + p[k][i - 1]) - (p[k][i + 1] - p[k][i - 1]) / (2 * dr) / r + cz * (p[k + 1][i] + p[k - 1][i]) - rhs;
                const pn = s / (2 * cr + 2 * cz);
                p[k][i] += 1.7 * (pn - p[k][i]);
            };
        }
        // no-slip ends: wall vorticity from psi (Thom)
        for (1..NR) |i| {
            const r = @as(f64, @floatFromInt(i)) * dr;
            e[0][i] = -2 * p[1][i] / (r * dz * dz);
            e[NZ][i] = -2 * p[NZ - 1][i] / (r * dz * dz);
        }
    }
    for (0..NZ + 1) |k| for (0..NR + 1) |i| {
        const r = @as(f64, @floatFromInt(i)) * dr;
        out.ur[k][i] = ur[k][i];
        out.uz[k][i] = uz[k][i];
        out.om[k][i] = if (i == 0) (if (k > 0 and k < NZ) g[k][1] / (dr * dr) else 1) else g[k][i] / (r * r);
    };
}

fn isotopes(f: *const Field, re: f64, E0: f64, kappa: f64, ht: f64) f64 {
    // x on the same nodes; diffusion D = 1/re (same as viscosity), radial; axial kappa*D
    const dr: f64 = 1.0 / @as(f64, NR);
    const dz: f64 = LAM / @as(f64, NZ);
    var x: [NZ + 1][NR + 1]f64 = undefined;
    var xn: [NZ + 1][NR + 1]f64 = undefined;
    for (0..NZ + 1) |k| for (0..NR + 1) |i| {
        x[k][i] = 0.075;
    };
    const D = 1.0 / re;
    var umax: f64 = 0;
    for (0..NZ + 1) |k| for (0..NR + 1) |i| {
        umax = @max(umax, @max(@abs(f.uz[k][i]), @abs(f.ur[k][i])));
    };
    const dt = 0.3 / (2 * D / (dr * dr) + 2 * kappa * D / (dz * dz) + umax / dr + umax / dz + 4 * E0 * D / dr);
    const t_end = @min(3.0 * LAM * LAM / (kappa * D), 400.0 * LAM);
    var t: f64 = 0;
    while (t < t_end) : (t += dt) {
        for (0..NZ + 1) |k| for (0..NR + 1) |i| {
            const r = @as(f64, @floatFromInt(i)) * dr;
            const xc = x[k][i];
            const E = E0 / (1 + ht * @as(f64, @floatFromInt(k)) / @as(f64, NZ));
            // radial: flux F = -D (x_r + 2 E Om^2 r x(1-x)), finite volume in r with weight r
            var div: f64 = 0;
            const vol = if (i == 0) dr * dr / 8 else r * dr;
            if (i < NR) {
                const rf = r + dr / 2;
                const om = 0.5 * (f.om[k][i] + f.om[k][i + 1]);
                const xm = 0.5 * (xc + x[k][i + 1]);
                const fl = -D * ((x[k][i + 1] - xc) / dr + 2 * E * om * om * rf * xm * (1 - xm));
                div += rf * fl;
            }
            if (i > 0) {
                const rf = r - dr / 2;
                const om = 0.5 * (f.om[k][i] + f.om[k][i - 1]);
                const xm = 0.5 * (xc + x[k][i - 1]);
                const fl = -D * ((xc - x[k][i - 1]) / dr + 2 * E * om * om * rf * xm * (1 - xm));
                div -= rf * fl;
            }
            var dx = -div / vol;
            const xu = if (k < NZ) x[k + 1][i] else xc;
            const xd = if (k > 0) x[k - 1][i] else xc;
            dx += kappa * D * (xu - 2 * xc + xd) / (dz * dz);
            // advection (upwind), velocities are zero on walls
            const uz = f.uz[k][i];
            const ur = f.ur[k][i];
            if (k > 0 and k < NZ) dx -= if (uz > 0) uz * (xc - x[k - 1][i]) / dz else uz * (x[k + 1][i] - xc) / dz;
            if (i > 0 and i < NR) dx -= if (ur > 0) ur * (xc - x[k][i - 1]) / dr else ur * (x[k][i + 1] - xc) / dr;
            xn[k][i] = xc + dt * dx;
        };
        x = xn;
    }
    var a: f64 = 0;
    var b: f64 = 0;
    var w: f64 = 0;
    for (0..NR + 1) |i| {
        const r = @max(@as(f64, @floatFromInt(i)) * dr, dr / 4);
        a += r * x[2][i];
        b += r * x[NZ - 2][i];
        w += r;
    }
    const xb = a / w;
    const xt = b / w;
    return (xb / (1 - xb)) / (xt / (1 - xt)); // >1 means bottom end richer in Li-6
}

pub fn main() void {
    const drives = [_]Drive{
        .{ .name = "full spin, no drive" },
        .{ .name = "old: top end 50% slower", .top = 0.5, .tau = 1e9 },
        .{ .name = "heat top 20%", .ht = 0.2 },
        .{ .name = "heat top 50%", .ht = 0.5 },
        .{ .name = "heat top 100%", .ht = 1.0 },
        .{ .name = "shear top 10%: edge -30%", .shear = 0.3 },
        .{ .name = "shear top 10%: edge -60%", .shear = 0.6 },
        .{ .name = "heat 50% + shear 30%", .ht = 0.5, .shear = 0.3 },
    };
    const re = 60.0;
    std.debug.print("End-ring drive test: column 20 radii long, Re {d:.0} (edge 12 km/s, 1 eV, ~0.1 m radius)\n", .{re});
    std.debug.print("Velocities in units of edge spin speed. Separation = Li-6 odds bottom end / top end.\n\n", .{});
    std.debug.print("  {s:<28} {s:>10} {s:>10} {s:>10} {s:>12} {s:>12}\n", .{ "drive", "uz axis", "uz edge", "u max", "sep kappa=1", "sep kappa=3" });
    var fld: Field = undefined;
    for (drives) |d| {
        solveFlow(d, re, &fld);
        var umax: f64 = 0;
        for (0..NZ + 1) |k| for (0..NR + 1) |i| {
            umax = @max(umax, @abs(fld.uz[k][i]));
        };
        const mid = NZ / 2;
        const s1 = isotopes(&fld, re, 0.75, 1, d.ht);
        const s3 = isotopes(&fld, re, 0.75, 3, d.ht);
        std.debug.print("  {s:<28} {d:>10.5} {d:>10.5} {d:>10.5} {d:>12.3} {d:>12.3}\n", .{ d.name, fld.uz[mid][1], fld.uz[mid][NR - 2], umax, s1, s3 });
    }
}
