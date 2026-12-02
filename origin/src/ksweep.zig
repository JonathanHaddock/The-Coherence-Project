const std = @import("std");
const plant = @import("reactor/plant.zig");
pub fn main() void {
    std.debug.print(" k      mult   net@20keV  net@40keV  (10 m plain mirror, ions last 0.7 collision times)\n", .{});
    for ([_]f64{ 0.85, 0.9, 0.92, 0.93, 0.94, 0.95, 0.96, 0.97, 0.98, 0.99 }) |k| {
        const a = plant.evaluate(.{ .t_kev = 20, .volts = 0, .loss_in_collision_times = 0.7, .blanket_k = k, .recycle = 0, .gas_density = 1e13 });
        const c = plant.evaluate(.{ .t_kev = 40, .volts = 0, .loss_in_collision_times = 0.7, .blanket_k = k, .recycle = 0, .gas_density = 1e13 });
        std.debug.print(" {d:.2}  {d:>6.0}  {d:>8.0}  {d:>8.0}\n", .{ k, a.blanket_mult, a.electric_net / 1e6, c.electric_net / 1e6 });
    }
}
