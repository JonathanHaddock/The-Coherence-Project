//! Time simulation of the Li-6 membrane bench experiment (one membrane, 4 cm^2).
//! Two candidate mechanisms for where the isotopes get sorted:
//!  B "bulk": Li-6 moves ~8% faster through the membrane (diffusion ratio = sqrt(7/6),
//!     as the QST group describes). Nothing sorts at the surface.
//!  A "surface": Li-6 enters the membrane ~8% more readily than Li-7; inside, both
//!     move alike. Rejected Li-7 piles up at the feed surface and must be swept away
//!     by stirring (liquid boundary layer).
//! Feed reservoir is well mixed and effectively infinite (run moves ~0.5% of it).
//! Liquid boundary layer is treated as steady (it settles in ~seconds).
const std = @import("std");
const F = 96485.0;
const N = 50; // membrane cells
const L = 1e-3; // membrane thickness, m
const cm = 400.0; // lithium in the membrane, mol/m^3 (0.5 mol/kg ionic liquid, 60% porosity)
const d7 = 1e-11; // Li-7 diffusion in membrane, m^2/s
const dl = 1e-9; // lithium diffusion in the liquid, m^2/s
const cb = 1000.0; // feed lithium, mol/m^3 (1 M)
const x6n = 0.075; // natural Li-6 fraction
const area = 4e-4; // m^2

const Mech = enum { bulk, surface };
const Run = struct { mech: Mech, ma_cm2: f64, hours: f64, sel: f64 = 1.08, delta: f64 = 50e-6, on_s: f64 = 0, off_s: f64 = 0, windows: usize = 1 };

fn simulate(r: Run, out: []f64) void {
    const dx: f64 = L / @as(f64, N);
    const d6b: f64 = if (r.mech == .bulk) d7 * r.sel else d7;
    const s6: f64 = if (r.mech == .surface) r.sel else 1.0;
    var c6: [N]f64 = undefined;
    var c7: [N]f64 = undefined;
    for (0..N) |k| {
        c6[k] = cm * x6n;
        c7[k] = cm * (1 - x6n);
    }
    const jt_on = r.ma_cm2 * 10 / F; // mol/m^2/s
    const v_mem = jt_on / cm;
    const dt = @min(0.5 * dx / @max(v_mem * r.sel, 1e-12), 0.4 * dx * dx / (d6b * 1.1));
    const t_end = r.hours * 3600;
    const win = t_end / @as(f64, @floatFromInt(r.windows));
    var w: usize = 0;
    var n6: f64 = 0;
    var n7: f64 = 0;
    var t: f64 = 0;
    var jf6: [N + 1]f64 = undefined;
    var jf7: [N + 1]f64 = undefined;
    while (t < t_end) : (t += dt) {
        var jt: f64 = jt_on;
        if (r.on_s > 0) {
            const ph = @mod(t, r.on_s + r.off_s);
            if (ph >= r.on_s) jt = 0;
        }
        // feed surface from steady liquid layer: c_s = J/v + (c_b - J/v) e^Pe
        var xs6: f64 = x6n;
        if (jt > 0) {
            const v = jt / cb;
            const pe = v * r.delta / dl;
            // entry fluxes depend on surface fractions; iterate a few times
            var it: usize = 0;
            while (it < 8) : (it += 1) {
                const w6 = s6 * xs6 / (s6 * xs6 + (1 - xs6));
                const j6 = jt * (if (r.mech == .surface) w6 else xs6);
                const j7 = jt - j6;
                const cs6 = j6 / v + (cb * x6n - j6 / v) * @exp(pe);
                const cs7 = j7 / v + (cb * (1 - x6n) - j7 / v) * @exp(pe);
                xs6 = cs6 / (cs6 + cs7);
            }
        }
        // entry face
        if (jt > 0) {
            const w6 = if (r.mech == .surface) s6 * xs6 / (s6 * xs6 + (1 - xs6)) else xs6;
            jf6[0] = jt * w6;
            jf7[0] = jt * (1 - w6);
        } else {
            jf6[0] = 0;
            jf7[0] = 0;
        }
        // interior and exit faces: migration (upwind, field set so total = jt) + diffusion
        for (1..N + 1) |f| {
            const up = f - 1;
            const den = d6b * c6[up] + d7 * c7[up];
            const g = jt / den;
            var a6 = d6b * g * c6[up];
            var a7 = d7 * g * c7[up];
            if (f < N) {
                a6 -= d6b * (c6[f] - c6[up]) / dx;
                a7 -= d7 * (c7[f] - c7[up]) / dx;
            }
            jf6[f] = a6;
            jf7[f] = a7;
        }
        for (0..N) |k| {
            c6[k] += dt * (jf6[k] - jf6[k + 1]) / dx;
            c7[k] += dt * (jf7[k] - jf7[k + 1]) / dx;
        }
        n6 += jf6[N] * area * dt;
        n7 += jf7[N] * area * dt;
        if (t + dt >= win * @as(f64, @floatFromInt(w + 1)) and w < out.len) {
            out[w] = (n6 / n7) / (x6n / (1 - x6n)); // alpha of what was collected this window
            n6 = 0;
            n7 = 0;
            w += 1;
        }
    }
    if (w < out.len and n7 > 0) out[w] = (n6 / n7) / (x6n / (1 - x6n));
}

pub fn main() void {
    const cases = [_][2]f64{ .{ 0.1, 24 }, .{ 1, 8.4 }, .{ 3, 2.8 }, .{ 10, 50.0 / 60.0 }, .{ 30, 17.0 / 60.0 } };
    std.debug.print("Simulated bench runs (protocol run times), alpha of collected catholyte lithium\n", .{});
    std.debug.print("  mA/cm2   hours   bulk-sorting   surface-sorting (50 um layer)   surface (200 um layer)\n", .{});
    for (cases) |c| {
        var a: [1]f64 = undefined;
        var b: [1]f64 = undefined;
        var s2: [1]f64 = undefined;
        simulate(.{ .mech = .bulk, .ma_cm2 = c[0], .hours = c[1] }, &a);
        simulate(.{ .mech = .surface, .ma_cm2 = c[0], .hours = c[1] }, &b);
        simulate(.{ .mech = .surface, .ma_cm2 = c[0], .hours = c[1], .delta = 200e-6 }, &s2);
        std.debug.print("  {d:>6.1} {d:>7.2} {d:>13.4} {d:>18.4} {d:>27.4}\n", .{ c[0], c[1], a[0], b[0], s2[0] });
    }
    std.debug.print("\nDurability, 10 mA/cm2, 200 h, alpha per ~25 h catholyte batch:\n  bulk:    ", .{});
    var dur: [8]f64 = undefined;
    simulate(.{ .mech = .bulk, .ma_cm2 = 10, .hours = 200, .windows = 8 }, &dur);
    for (dur) |x| std.debug.print("{d:.4} ", .{x});
    std.debug.print("\n  surface: ", .{});
    simulate(.{ .mech = .surface, .ma_cm2 = 10, .hours = 200, .windows = 8 }, &dur);
    for (dur) |x| std.debug.print("{d:.4} ", .{x});
    std.debug.print("\n\nEarly fade, bulk-sorting at 10 mA/cm2, alpha per 5-min window over first hour:\n  ", .{});
    var early: [12]f64 = undefined;
    simulate(.{ .mech = .bulk, .ma_cm2 = 10, .hours = 1, .windows = 12 }, &early);
    for (early) |x| std.debug.print("{d:.4} ", .{x});
    std.debug.print("\n\nPulsed (1 min on / 1 min off), 10 mA/cm2, 4 h, alpha per hour:\n  bulk:    ", .{});
    var pul: [4]f64 = undefined;
    simulate(.{ .mech = .bulk, .ma_cm2 = 10, .hours = 4, .windows = 4, .on_s = 60, .off_s = 60 }, &pul);
    for (pul) |x| std.debug.print("{d:.4} ", .{x});
    std.debug.print("\n  surface: ", .{});
    simulate(.{ .mech = .surface, .ma_cm2 = 10, .hours = 4, .windows = 4, .on_s = 60, .off_s = 60 }, &pul);
    for (pul) |x| std.debug.print("{d:.4} ", .{x});
    std.debug.print("\n", .{});
}
