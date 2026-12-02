//! Two tests of the spinning-lithium-plasma isotope separator.
//!
//! TEST 1: keep the lithium ionized between passes.
//!   Ionize each atom once; every later pass pays only spin-up plus electron upkeep.
//!   Checks: does the plasma survive the trip between stages (recombination), and
//!   what does a kg cost when the per-pass bill drops.
//!
//! TEST 2: one long spinning tube with flow both ways (countercurrent).
//!   Li-6 fraction x(r,z) in a rotating column, radius 1, length LAMBDA (units of radius).
//!   Spin pushes Li-7 out: radial Li-6 flux = -dx/dr - 2E r x(1-x)   (E = dm v_edge^2 / 2T)
//!   Axial flow w(r) = Pe (1 - 2r^2): up the middle, down the edge, zero net.
//!   Axial mixing along the field = kappa x radial mixing (magnetized plasma mixes
//!   along field lines more easily than across them).
//!   Flow turns around at each end (inner stream feeds outer stream, fully mixed there).
//!   Total reflux, no product drawn: measures the most separation the tube can make.
const std = @import("std");
const amu = 1.6605e-27;
const ev = 1.602e-19;

// ---------------------------------------------------------------- test 1
fn value(x: f64) f64 {
    return (2 * x - 1) * @log(x / (1 - x));
}

fn test1() void {
    std.debug.print("TEST 1: keep lithium ionized between passes\n\n", .{});
    // recombination: three-body rate ~ 8.75e-39 Te^-4.5 ne  (m^6/s), radiative ~ 2.7e-19 Te^-0.75 (m^3/s)
    std.debug.print(" Plasma lifetime against recombination vs trip time between stages (1 m at sound speed):\n", .{});
    std.debug.print("   Te eV   n m^-3     lifetime ms   trip ms   survives?\n", .{});
    for ([_]f64{ 0.3, 0.5, 1, 2 }) |te| {
        for ([_]f64{ 1e18, 1e19, 1e20 }) |n| {
            const rate = 8.75e-39 * std.math.pow(f64, te, -4.5) * n * n + 2.7e-19 * std.math.pow(f64, te, -0.75) * n;
            const life = 1 / rate * 1e3;
            const cs = @sqrt(2 * te * ev / (7 * amu));
            const trip = 1.0 / cs * 1e3;
            std.debug.print("   {d:>5.1} {e:>9.0} {d:>13.3} {d:>9.3}   {s}\n", .{ te, n, life, trip, if (life > 10 * trip) "yes" else if (life > trip) "partly" else "no" });
        }
    }
    // cost: one ionization per feed atom, then per-pass spin + upkeep
    std.debug.print("\n Cost of 90% Li-6, 100 t/yr. Ionize once (100 eV/atom of feed); each pass costs spin/efficiency + upkeep.\n", .{});
    std.debug.print("   pass alpha   eV/pass   ionize $/kg   passes $/kg   total $/kg   (re-ionize every pass, $/kg)\n", .{});
    const xp = 0.9;
    const xf = 0.075;
    const xt = 0.03;
    const feed = (xp - xt) / (xf - xt);
    const swu = value(xp) + (feed - 1) * value(xt) - feed * value(xf);
    const per_atom_j = ev / 3.6e6 * 0.06; // $ per eV per atom at $0.06/kWh
    const atoms_per_kg: f64 = 1.0 / 0.00694 * 6.022e23;
    for ([_]f64{ 1.3, 1.7, 2.4 }) |a| {
        const eps = @log(a);
        const flow = 8 * swu / (eps * eps);
        for ([_]f64{ 10, 20 }) |epp| {
            const ion = feed * atoms_per_kg * 100 * per_atom_j / xp;
            const passes = flow * atoms_per_kg * epp * per_atom_j / xp;
            const old = flow * atoms_per_kg * 100 * per_atom_j / xp;
            std.debug.print("   {d:>10.1} {d:>9.0} {d:>13.0} {d:>13.0} {d:>12.0}   {d:>10.0}\n", .{ a, epp, ion, passes, ion + passes + feed * 30 / xp, old + feed * 30 / xp });
        }
    }
    std.debug.print("   (10 eV/pass = 3.6 eV spin at ~50% drive efficiency + ~3 eV electron upkeep; 20 eV = pessimistic)\n", .{});
    std.debug.print("   Electricity only; plant capital not included.\n\n", .{});
}

// ---------------------------------------------------------------- test 2
const NR = 20;
const NZ = 100;

fn test2run(E: f64, pe: f64, kappa: f64, lambda: f64) f64 {
    const dr: f64 = 1.0 / @as(f64, NR);
    const dz: f64 = lambda / @as(f64, NZ);
    var x: [NZ][NR]f64 = undefined;
    var nx: [NZ][NR]f64 = undefined;
    for (0..NZ) |k| for (0..NR) |i| {
        x[k][i] = 0.075;
    };
    var rc: [NR]f64 = undefined;
    var vol: [NR]f64 = undefined;
    var w: [NR]f64 = undefined;
    for (0..NR) |i| {
        rc[i] = (@as(f64, @floatFromInt(i)) + 0.5) * dr;
        vol[i] = rc[i] * dr;
        w[i] = pe * (1 - 2 * rc[i] * rc[i]);
    }
    const dt = 0.4 / (2 / (dr * dr) + 2 * kappa / (dz * dz) + @abs(pe) / dz);
    const t_end = @max(6.0, @min(4 * lambda * lambda / kappa, 60 * lambda / @max(pe, 0.1)));
    var t: f64 = 0;
    while (t < t_end) : (t += dt) {
        // advective in/out of end layers: turnaround mixing
        var up_flux: f64 = 0;
        var up_amt: f64 = 0;
        var dn_flux: f64 = 0;
        var dn_amt: f64 = 0;
        for (0..NR) |i| {
            if (w[i] > 0) {
                up_flux += w[i] * vol[i];
                up_amt += w[i] * vol[i] * x[NZ - 1][i];
            } else {
                dn_flux += -w[i] * vol[i];
                dn_amt += -w[i] * vol[i] * x[0][i];
            }
        }
        const x_top = if (up_flux > 0) up_amt / up_flux else 0.075;
        const x_bot = if (dn_flux > 0) dn_amt / dn_flux else 0.075;
        for (0..NZ) |k| for (0..NR) |i| {
            const xc = x[k][i];
            // radial fluxes at faces (r-weighted)
            var fin: f64 = 0;
            if (i > 0) {
                const rf = rc[i] - dr / 2;
                const xm = 0.5 * (xc + x[k][i - 1]);
                const j = -(xc - x[k][i - 1]) / dr - 2 * E * rf * xm * (1 - xm);
                fin += rf * j;
            }
            if (i < NR - 1) {
                const rf = rc[i] + dr / 2;
                const xm = 0.5 * (xc + x[k][i + 1]);
                const j = -(x[k][i + 1] - xc) / dr - 2 * E * rf * xm * (1 - xm);
                fin -= rf * j;
            }
            var d = fin / vol[i];
            // axial mixing
            const xu = if (k + 1 < NZ) x[k + 1][i] else xc;
            const xd = if (k > 0) x[k - 1][i] else xc;
            d += kappa * (xu - 2 * xc + xd) / (dz * dz);
            // axial flow, upwind, with turnaround at the ends
            if (w[i] > 0) {
                const xin = if (k > 0) x[k - 1][i] else x_bot;
                d -= w[i] * (xc - xin) / dz;
            } else {
                const xin = if (k + 1 < NZ) x[k + 1][i] else x_top;
                d -= -w[i] * (xc - xin) / dz;
            }
            nx[k][i] = xc + dt * d;
        };
        x = nx;
    }
    // separation between the two ends (flow-weighted end mixes)
    var a1: f64 = 0;
    var a2: f64 = 0;
    var v1: f64 = 0;
    for (0..NR) |i| {
        a1 += vol[i] * x[NZ - 1][i];
        a2 += vol[i] * x[0][i];
        v1 += vol[i];
    }
    const xt_ = a1 / v1;
    const xb = a2 / v1;
    return (xt_ / (1 - xt_)) / (xb / (1 - xb));
}

fn test2() void {
    std.debug.print("TEST 2: long spinning tube with flow both ways (total reflux, no product drawn)\n", .{});
    std.debug.print(" End-to-end separation (top end vs bottom end). Single radial pass, axis vs edge, for comparison.\n\n", .{});
    for ([_]f64{ 0.75 }) |E| {
        std.debug.print(" E = {d:.2}  (12 km/s edge, 1 eV ions): one radial pass gives {d:.2}\n", .{ E, @exp(E) });
        for ([_]f64{ 20 }) |lam| {
            std.debug.print("   length {d:.0} radii\n   axial mix kappa \\ flow Pe:", .{lam});
            const pes = [_]f64{ 0, 1, 3, 10, 30 };
            for (pes) |p| std.debug.print(" {d:>8.0}", .{p});
            std.debug.print("\n", .{});
            for ([_]f64{ 1, 10, 100 }) |kap| {
                std.debug.print("   {d:>26.0}", .{kap});
                for (pes) |p| std.debug.print(" {d:>8.2}", .{test2run(E, p, kap, lam)});
                std.debug.print("\n", .{});
            }
        }
    }
    std.debug.print("\n Longer tube, kappa 1:\n", .{});
    for ([_]f64{ 10, 40 }) |lam| {
        std.debug.print("   length {d:.0}:", .{lam});
        for ([_]f64{ 1, 3, 10 }) |p| std.debug.print("  Pe {d:.0} -> {d:.2}", .{ p, test2run(0.75, p, 1, lam) });
        std.debug.print("\n", .{});
    }
}

pub fn main() void {
    test1();
    test2();
}
