//! Lithium-6 enrichment by electrochemical plating: cost of a cascade of cells.
//! Each cell plates lithium from electrolyte onto metal; Li-6 plates slightly
//! faster, so the plated metal is a little richer (separation factor alpha).
//! Many cells in a row ("ideal cascade") build 7.5% natural up to 90%.
//! Single-cell alphas: measured 1.02-1.054, modeled best 1.128 (Wild et al. 2022).
const std = @import("std");

const faraday = 96485.0; // coulombs per mole of lithium moved
const li_kg_per_mol = 0.00694;

/// Value function for separative work (standard cascade bookkeeping).
fn value(x: f64) f64 {
    return (2 * x - 1) * @log(x / (1 - x));
}

const Plant = struct {
    alpha: f64,
    volts: f64 = 0.2, // cell voltage while plating (overpotential + resistance)
    ma_cm2: f64 = 3, // current density
    cell_cost_m2: f64 = 2000, // $ per m^2 of electrode, installed
    capital_rate: f64 = 0.15, // capital paid back per year
    power_price: f64 = 0.06, // $/kWh
    upkeep: f64 = 0.10, // electrolyte/electrode replacement, fraction of capital per year
    product_x: f64 = 0.90,
    feed_x: f64 = 0.075,
    tails_x: f64 = 0.03,
    li6_tonnes_yr: f64 = 100, // Li-6 contained in product
    natural_li_price: f64 = 30, // $/kg lithium (as salt)
};

const Out = struct { stages: f64, flow_per_kg: f64, area_m2: f64, power_mw: f64, cost_kg: f64, power_share: f64, feed_t: f64 };

fn evaluate(p: Plant) Out {
    const eps = p.alpha - 1;
    // per kg of product (lithium mixture)
    const feed = (p.product_x - p.tails_x) / (p.feed_x - p.tails_x);
    const tails = feed - 1;
    const swu = value(p.product_x) + tails * value(p.tails_x) - feed * value(p.feed_x);
    const flow = 8 * swu / (eps * eps); // kg lithium plated across all cells per kg product
    const odds = (p.product_x / (1 - p.product_x)) / (p.feed_x / (1 - p.feed_x));
    const odds_t = (p.feed_x / (1 - p.feed_x)) / (p.tails_x / (1 - p.tails_x));
    const stages = (@log(odds) + @log(odds_t)) / @log(p.alpha);

    const product_kg_yr = p.li6_tonnes_yr * 1000 / p.product_x;
    const mol_s = product_kg_yr * flow / li_kg_per_mol / 3.156e7;
    const amps = mol_s * faraday;
    const area = amps / (p.ma_cm2 * 10); // mA/cm^2 *10 = A/m^2
    const watts = amps * p.volts;
    const capital = area * p.cell_cost_m2;
    const yearly = capital * (p.capital_rate + p.upkeep) + watts / 1000 * 8766 * p.power_price + product_kg_yr * feed * p.natural_li_price;
    const per_kg_li6 = yearly / (p.li6_tonnes_yr * 1000);
    return .{ .stages = stages, .flow_per_kg = flow, .area_m2 = area, .power_mw = watts / 1e6, .cost_kg = per_kg_li6, .power_share = (watts / 1000 * 8766 * p.power_price) / yearly, .feed_t = product_kg_yr * feed / 1000 };
}

pub fn main() void {
    const alphas = [_]f64{ 1.02, 1.03, 1.04, 1.054, 1.08, 1.128 };
    std.debug.print("Li-6 by electrochemical plating, 100 t/yr Li-6 at 90%, tails 3%\n", .{});
    std.debug.print("defaults: 0.2 V, 3 mA/cm2, $2000/m2 cells, $0.06/kWh\n\n", .{});
    std.debug.print(" alpha  stages  plated kg/kg  electrode m2   power MW   $/kg Li-6  power share\n", .{});
    for (alphas) |a| {
        const o = evaluate(.{ .alpha = a });
        std.debug.print(" {d:.3} {d:>6.0} {d:>12.0} {d:>13.0} {d:>10.0} {d:>10.0} {d:>10.0}%\n", .{ a, o.stages, o.flow_per_kg, o.area_m2, o.power_mw, o.cost_kg, 100 * o.power_share });
    }
    std.debug.print("\nfeed: {d:.0} t natural lithium per year\n", .{evaluate(.{ .alpha = 1.04 }).feed_t});

    std.debug.print("\nCurrent density (alpha 1.04 vs 1.128; higher current = less electrode, but alpha may drop):\n", .{});
    for ([_]f64{ 1, 3, 10, 30 }) |i| {
        std.debug.print("  {d:>4.0} mA/cm2   $/kg  {d:>7.0}  {d:>7.0}\n", .{ i, evaluate(.{ .alpha = 1.04, .ma_cm2 = i }).cost_kg, evaluate(.{ .alpha = 1.128, .ma_cm2 = i }).cost_kg });
    }
    std.debug.print("\nCell cost per m2 (alpha 1.04 vs 1.128, 3 mA/cm2):\n", .{});
    for ([_]f64{ 200, 500, 2000, 5000 }) |c| {
        std.debug.print("  ${d:>5.0}/m2   $/kg  {d:>7.0}  {d:>7.0}\n", .{ c, evaluate(.{ .alpha = 1.04, .cell_cost_m2 = c }).cost_kg, evaluate(.{ .alpha = 1.128, .cell_cost_m2 = c }).cost_kg });
    }
    std.debug.print("\nCell voltage (alpha 1.04 vs 1.128):\n", .{});
    for ([_]f64{ 0.05, 0.2, 0.5, 1.0 }) |v| {
        std.debug.print("  {d:>4.2} V   $/kg  {d:>7.0}  {d:>7.0}\n", .{ v, evaluate(.{ .alpha = 1.04, .volts = v }).cost_kg, evaluate(.{ .alpha = 1.128, .volts = v }).cost_kg });
    }
    std.debug.print("\nTarget band: $1,000-10,000/kg (fusion-viable); today ~$50,000/kg small lots.\n", .{});
}
