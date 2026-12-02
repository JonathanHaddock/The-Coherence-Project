//! Lithium-6 enrichment by electrodialysis membrane stacks (option 3).
//! Li ions are pushed through thin ionic-conductor membranes; Li-6 moves faster.
//! Many membranes sit between ONE pair of electrodes, so each "pass" costs a
//! cheap membrane and a fraction of a volt, not an electrode.
//! Measured multistage alpha 1.044-1.051 at ~0.4 V per membrane (Hoshino, JSPF 2013).
const std = @import("std");
const faraday = 96485.0;
const li_kg_per_mol = 0.00694;

fn value(x: f64) f64 {
    return (2 * x - 1) * @log(x / (1 - x));
}

const P = struct {
    alpha: f64 = 1.05,
    volts: f64 = 0.4, // per membrane
    ma_cm2: f64 = 10,
    membrane_m2: f64 = 300, // $ per m^2 of membrane incl. frames, flow plates, pumps share
    life_yr: f64 = 2, // membrane replacement interval
    capital_rate: f64 = 0.15,
    power_price: f64 = 0.06,
    li6_t: f64 = 100,
    natural_li: f64 = 30,
};

const O = struct { area: f64, mw: f64, cost: f64, power_part: f64, membrane_part: f64, feed_part: f64 };

fn run(p: P) O {
    const xp = 0.9;
    const xf = 0.075;
    const xt = 0.03;
    const feed = (xp - xt) / (xf - xt);
    const swu = value(xp) + (feed - 1) * value(xt) - feed * value(xf);
    const eps = p.alpha - 1;
    const flow = 8 * swu / (eps * eps);
    const prod = p.li6_t * 1000 / xp;
    const amps = prod * flow / li_kg_per_mol / 3.156e7 * faraday;
    const area = amps / (p.ma_cm2 * 10);
    const watts = amps * p.volts;
    const power = watts / 1000 * 8766 * p.power_price;
    const membranes = area * p.membrane_m2 * (p.capital_rate + 1 / p.life_yr);
    const feedc = prod * feed * p.natural_li;
    const total = power + membranes + feedc;
    const k = p.li6_t * 1000;
    return .{ .area = area, .mw = watts / 1e6, .cost = total / k, .power_part = power / k, .membrane_part = membranes / k, .feed_part = feedc / k };
}

fn row(label: []const u8, p: P) void {
    const o = run(p);
    std.debug.print("  {s:<26} {d:>9.0} {d:>7.0} {d:>9.0} {d:>8.0} {d:>8.0} {d:>6.0}\n", .{ label, o.cost, o.mw, o.area / 1e6, o.power_part, o.membrane_part, o.feed_part });
}

pub fn main() void {
    std.debug.print("Li-6 by membrane electrodialysis stacks: 100 t/yr Li-6 at 90%\n", .{});
    std.debug.print("  {s:<26} {s:>9} {s:>7} {s:>9} {s:>8} {s:>8} {s:>6}\n", .{ "case", "$/kg", "MW", "Mm2 memb", "power", "membr", "feed" });
    for ([_]f64{ 1.02, 1.03, 1.044, 1.05, 1.07, 1.1 }) |a| {
        var buf: [32]u8 = undefined;
        row(std.fmt.bufPrint(&buf, "alpha {d:.3}", .{a}) catch "", .{ .alpha = a });
    }
    std.debug.print("\n alpha 1.05, varying one thing:\n", .{});
    for ([_]f64{ 0.1, 0.2, 0.4, 1.0 }) |v| {
        var buf: [32]u8 = undefined;
        row(std.fmt.bufPrint(&buf, "{d:.1} V per membrane", .{v}) catch "", .{ .volts = v });
    }
    for ([_]f64{ 1, 3, 10, 30, 100 }) |i| {
        var buf: [32]u8 = undefined;
        row(std.fmt.bufPrint(&buf, "{d:.0} mA/cm2", .{i}) catch "", .{ .ma_cm2 = i });
    }
    for ([_]f64{ 50, 100, 300, 1000 }) |c| {
        var buf: [32]u8 = undefined;
        row(std.fmt.bufPrint(&buf, "${d:.0}/m2 membrane", .{c}) catch "", .{ .membrane_m2 = c });
    }
    for ([_]f64{ 0.5, 2, 5 }) |l| {
        var buf: [32]u8 = undefined;
        row(std.fmt.bufPrint(&buf, "{d:.1} yr membrane life", .{l}) catch "", .{ .life_yr = l });
    }
    std.debug.print("\n Best plausible: alpha 1.07, 0.2 V, 30 mA/cm2, $100/m2, 5 yr, $0.04/kWh\n", .{});
    row("best plausible", .{ .alpha = 1.07, .volts = 0.2, .ma_cm2 = 30, .membrane_m2 = 100, .life_yr = 5, .power_price = 0.04 });
    row("measured alpha, good stack", .{ .alpha = 1.05, .volts = 0.2, .ma_cm2 = 30, .membrane_m2 = 100, .life_yr = 5, .power_price = 0.04 });
    std.debug.print("\nTarget $1,000-10,000/kg. Plating chain at measured alpha was ~$840,000/kg.\n", .{});
}
