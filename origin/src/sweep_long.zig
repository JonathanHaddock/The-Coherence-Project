const std = @import("std");
const plant = @import("reactor/plant.zig");
pub fn main() void {
    const lens = [_]f64{ 10, 30, 100, 300, 1000 };
    const temps = [_]f64{ 5, 10, 20, 40 };
    const ks = [_]f64{ 0.7, 0.9, 0.95 };
    const confs = [_]f64{ 0.7, 1.5 };
    for (confs) |c| {
        std.debug.print("\n=== plain mirror, ions last {d:.1} collision times ===\n", .{c});
        for (ks) |k| {
            std.debug.print("\n blanket k={d:.2}   net MWe (Q in brackets)\n  len\\T", .{k});
            for (temps) |t| std.debug.print("  {d:>12.0} keV", .{t});
            std.debug.print("\n", .{});
            for (lens) |L| {
                std.debug.print("  {d:>5.0}m", .{L});
                for (temps) |t| {
                    const r = plant.evaluate(.{ .length = L, .t_kev = t, .volts = 0, .loss_in_collision_times = c, .blanket_k = k, .recycle = 0, .gas_density = 1e13 });
                    std.debug.print("  {d:>8.0} ({d:.2})", .{ r.electric_net / 1e6, r.q_plasma });
                }
                std.debug.print("\n", .{});
            }
        }
    }
}
