//! Spinning lithium plasma as an isotope centrifuge: cost per kg of Li-6.
//! Ions in a rigidly spinning plasma settle as n ~ exp(m w^2 r^2 / 2T). Both isotopes
//! feel the same electric field (same charge), so only the mass difference sorts them.
//! Edge-to-axis separation: alpha_max = exp(dm v_edge^2 / 2T). Real take-off gets a
//! share of that exponent (take_off). Cascade flow uses the small-step formula with
//! eps = ln(alpha), rough for large alpha.
//! Gas runaway limit for lithium: v = sqrt(2 x 5.39 eV / m) ~ 12.2 km/s.
const std = @import("std");
const amu = 1.6605e-27;
const ev = 1.602e-19;
const navo = 6.022e23;

fn value(x: f64) f64 {
    return (2 * x - 1) * @log(x / (1 - x));
}

const P = struct {
    v_kms: f64 = 10,
    t_ev: f64 = 1,
    take_off: f64 = 0.5, // share of the ideal exponent actually collected
    ev_per_ion: f64 = 100, // make the ion, spin it, lose some to light; per pass
    power_price: f64 = 0.06,
    capital_per_mw: f64 = 3e6, // $ per MW of plasma power installed
    capital_rate: f64 = 0.15,
};

const O = struct { alpha: f64, stages: f64, flow: f64, mwh_kg: f64, cost: f64, power_part: f64 };

fn run(p: P) O {
    const dm = 1.0 * amu;
    const v = p.v_kms * 1e3;
    const expo = p.take_off * dm * v * v / (2 * p.t_ev * ev);
    const alpha = @exp(expo);
    const xp = 0.9;
    const xf = 0.075;
    const xt = 0.03;
    const feed = (xp - xt) / (xf - xt);
    const swu = value(xp) + (feed - 1) * value(xt) - feed * value(xf);
    const eps = @log(alpha);
    const flow = 8 * swu / (eps * eps); // kg lithium processed per kg product
    const stages = (@log((xp / (1 - xp)) / (xf / (1 - xf))) + @log((xf / (1 - xf)) / (xt / (1 - xt)))) / eps;
    const ions = flow / 0.00694 * navo; // per kg product
    const joules = ions * p.ev_per_ion * ev;
    const mwh = joules / 3.6e9;
    const per_kg_li6: f64 = 1.0 / xp;
    const power_cost = mwh * 1000 * p.power_price * per_kg_li6;
    // capital: plant power for 100 t/yr Li-6
    const mw = mwh * (100e3 / xp) / 8766;
    const cap_cost = mw * p.capital_per_mw * p.capital_rate / 100e3;
    const feed_cost = feed * 30 * per_kg_li6;
    return .{ .alpha = alpha, .stages = stages, .flow = flow, .mwh_kg = mwh * per_kg_li6, .cost = power_cost + cap_cost + feed_cost, .power_part = power_cost };
}

fn row(lbl: []const u8, p: P) void {
    const o = run(p);
    std.debug.print("  {s:<28} {d:>6.3} {d:>6.1} {d:>8.0} {d:>8.1} {d:>9.0}\n", .{ lbl, o.alpha, o.stages, o.flow, o.mwh_kg, o.cost });
}

pub fn main() void {
    std.debug.print("Li-6 by spinning lithium plasma, 90% product, 100 t/yr\n", .{});
    std.debug.print("  {s:<28} {s:>6} {s:>6} {s:>8} {s:>8} {s:>9}\n", .{ "case", "alpha", "stages", "kg/kg", "MWh/kg", "$/kg Li6" });
    var buf: [40]u8 = undefined;
    std.debug.print(" edge speed (1 eV ions, half the ideal take-off, 100 eV/ion):\n", .{});
    for ([_]f64{ 4, 6, 8, 10, 12 }) |v| row(std.fmt.bufPrint(&buf, "{d:.0} km/s", .{v}) catch "", .{ .v_kms = v });
    std.debug.print(" ion temperature (10 km/s):\n", .{});
    for ([_]f64{ 0.3, 0.5, 1, 2, 5 }) |t| row(std.fmt.bufPrint(&buf, "{d:.1} eV", .{t}) catch "", .{ .t_ev = t });
    std.debug.print(" energy per ion per pass (10 km/s, 1 eV):\n", .{});
    for ([_]f64{ 20, 50, 100, 300, 1000 }) |e| row(std.fmt.bufPrint(&buf, "{d:.0} eV/ion", .{e}) catch "", .{ .ev_per_ion = e });
    std.debug.print(" take-off share (10 km/s, 1 eV):\n", .{});
    for ([_]f64{ 0.2, 0.35, 0.5, 0.8 }) |s| row(std.fmt.bufPrint(&buf, "{d:.0}% of ideal", .{s * 100}) catch "", .{ .take_off = s });
    std.debug.print("\n Rotational energy per ion at 10 km/s: {d:.1} eV (small next to making the ion)\n", .{7.0 * amu * 1e8 / 2.0 / ev});
    std.debug.print(" Gas runaway limit for lithium: {d:.1} km/s\n", .{@sqrt(2 * 5.39 * ev / (7.0 * amu)) / 1e3});
    std.debug.print(" Target $1,000-10,000/kg. Membrane stack best case ~$3,700; plating ~$840,000.\n", .{});
}
