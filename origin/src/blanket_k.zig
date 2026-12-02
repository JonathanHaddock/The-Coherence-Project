//! Thorium molten-salt blanket around the 10 m plain-mirror tube: how close to
//! critical it is. Two-group constants built from rough microscopic cross
//! sections (barns), homogenized salt + graphite. ILLUSTRATIVE, not design data.
//! Infinite cylinder: axial leakage out the tube ends is ignored (raises k a bit).
const std = @import("std");
const diff = @import("reactor/diffusion.zig");
const Material = @import("reactor/materials.zig").Material;

const b = 1e-24; // barn in cm^2
const lethargy = 15.0; // fast group width (2 MeV down to 0.625 eV)

/// salt_frac: salt volume share in the blanket (rest graphite)
/// u: U-233 share of heavy metal; temp_k: salt/graphite temperature
/// li6: Li-6 share of lithium (enriched Li-7 = 5e-5; set higher to breed tritium)
fn blanket(salt_frac: f64, u: f64, temp_k: f64, li6: f64) Material {
    // FLiBe + 12.3 mol% heavy-metal fluoride, ~3.3 g/cc at 900 K, -0.07%/K
    const rho = 3.3 * (1 - 6.7e-4 * (temp_k - 900));
    const units = rho / 64.05 * 6.022e23 * salt_frac; // formula units per cc of blanket
    const n_li = 0.717 * units;
    const n_be = 0.16 * units;
    const n_hm = 0.123 * units;
    const n_th = n_hm * (1 - u);
    const n_u = n_hm * u;
    const n_f = (0.717 + 0.32 + 4 * 0.123) * units;
    const n_c = 9.03e22 * (1 - salt_frac); // graphite 1.8 g/cc
    // thermal: 1/v absorbers averaged over a Maxwellian at temp_k
    const v = 0.886 * @sqrt(293.0 / temp_k);
    const sa2 = v * b * (n_th * 7.35 + n_u * 578 + n_li * (0.045 * (1 - li6) + 940 * li6) + n_be * 0.0076 + n_f * 0.0096 + n_c * 0.0035);
    const nsf2 = v * b * n_u * 531 * 2.49;
    const str2 = b * (n_c * 4.44 + n_f * 3.6 + n_li * 1.4 + n_be * 6.1 + n_th * 13 + n_u * 13);
    // fast: slowing down (xi * scatter), resonance capture from resonance integrals
    const xs = b * (n_c * 0.158 * 4.7 + n_f * 0.1 * 3.6 + n_be * 0.209 * 6 + n_li * 0.26 * 1.4 + n_hm * 0.0084 * 12);
    const s12 = xs / lethargy;
    // Th resonance integral self-shields: dilution = other scatter per Th atom
    const sig0 = (xs / 0.1) / (n_th * b + 1e-30);
    const ri_th = 85.0 * sig0 / (sig0 + 150.0);
    const sa1 = b * (n_th * ri_th + n_u * 138 + n_u * 764) / lethargy + b * n_th * 0.01;
    const nsf1 = b * (n_u * 764 * 2.49) / lethargy + b * n_th * 0.08 * 2.4 * 0.05;
    const str1 = b * (n_c * 2.6 + n_f * 2.5 + n_li * 1.2 + n_be * 3.5 + n_hm * 7);
    return .{ .name = "salt", .note = "", .d1 = 1 / (3 * str1), .d2 = 1 / (3 * str2), .sa1 = sa1, .sa2 = sa2, .s12 = s12, .nsf1 = nsf1, .nsf2 = nsf2, .sf1 = nsf1 / 2.49, .sf2 = nsf2 / 2.49 };
}

const cavity = Material{ .name = "cavity", .note = "plasma, vacuum and wall: neutrons stream across", .d1 = 300, .d2 = 300, .sa1 = 1e-7, .sa2 = 1e-7, .s12 = 0, .nsf1 = 0, .nsf2 = 0, .sf1 = 0, .sf2 = 0 };
const graphite = @import("reactor/materials.zig").graphite;

fn kOf(gpa: std.mem.Allocator, m: Material, thick: f64) !f64 {
    var r = try diff.solve(gpa, .cylinder, &.{ .{ .mat = cavity, .thickness = 50 }, .{ .mat = m, .thickness = thick }, .{ .mat = graphite, .thickness = 50 } }, .{ .cell_size = 1 });
    defer r.deinit(gpa);
    return r.k;
}

pub fn main() !void {
    var dbg = std.heap.DebugAllocator(.{}){};
    const gpa = dbg.allocator();
    const fracs = [_]f64{ 0.05, 0.1, 0.15, 0.25, 0.4 };
    const us = [_]f64{ 0, 0.005, 0.01, 0.02, 0.03, 0.05 };
    std.debug.print("Blanket k: 50 cm cavity, 100 cm blanket, 50 cm graphite, 900 K, enriched Li-7\n\n salt%  \\ U-233 share of heavy metal\n       ", .{});
    for (us) |u| std.debug.print("{d:>8.1}%", .{u * 100});
    std.debug.print("     k_inf at 2%\n", .{});
    for (fracs) |f| {
        std.debug.print("  {d:>4.0}% ", .{f * 100});
        for (us) |u| std.debug.print("{d:>9.3}", .{try kOf(gpa, blanket(f, u, 900, 5e-5), 100)});
        std.debug.print("     {d:.3}\n", .{blanket(f, 0.02, 900, 5e-5).kInf()});
    }
    std.debug.print("\nThickness (15% salt, 2% U-233):\n", .{});
    for ([_]f64{ 30, 50, 100, 150, 200 }) |t| std.debug.print("  {d:>4.0} cm  k = {d:.3}\n", .{ t, try kOf(gpa, blanket(0.15, 0.02, 900, 5e-5), t) });
    std.debug.print("\nU-233 share needed (15% salt, 100 cm):\n", .{});
    for ([_]f64{ 0.7, 0.9, 0.95, 1.0 }) |target| {
        var lo: f64 = 0;
        var hi: f64 = 0.2;
        for (0..50) |_| {
            const mid = 0.5 * (lo + hi);
            if (try kOf(gpa, blanket(0.15, mid, 900, 5e-5), 100) < target) lo = mid else hi = mid;
        }
        std.debug.print("  k={d:.2}: {d:.2}%\n", .{ target, 50 * (lo + hi) });
    }
    std.debug.print("\nHeat feedback (15% salt, 2% U-233, 100 cm):\n", .{});
    for ([_]f64{ 800, 900, 1000, 1100 }) |t| std.debug.print("  {d:>5.0} K  k = {d:.4}\n", .{ t, try kOf(gpa, blanket(0.15, 0.02, t, 5e-5), 100) });
    std.debug.print("\nLithium-6 for tritium breeding (15% salt, 2% U-233):\n", .{});
    for ([_]f64{ 5e-5, 0.01, 0.075, 0.3 }) |l| std.debug.print("  Li-6 {d:>6.3}%  k = {d:.3}\n", .{ l * 100, try kOf(gpa, blanket(0.15, 0.02, 900, l), 100) });
}
