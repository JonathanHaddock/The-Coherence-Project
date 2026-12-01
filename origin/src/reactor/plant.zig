//! Power bookkeeping for the spinning straight tube, wrapped in a fission blanket.
//!
//! The particle model (spin.zig) says how long ions stay in, measured in
//! collision times. This file turns that into watts:
//!
//!   fusion out       deuterium-tritium burn rate from heat and density
//!   helium heating   the 20% of fusion energy that stays in the plasma
//!   leak loss        every ion that escapes takes an electron with it; the pair
//!                    carries off its heat plus the electron's push through the
//!                    wall's voltage layer
//!   spin drive       each escaping ion leaves with its spin energy, which the
//!                    plates must keep putting back
//!   gas drag         neutral gas near the edge trades places with fast ions,
//!                    stealing spin energy
//!   radiation        electrons swerving past ions shine light away
//!   blanket          fusion neutrons split thorium around the tube, multiplying
//!                    neutron energy
//!
//! Formulas are standard plasma-handbook fits. Numbers marked "illustrative"
//! are placeholders to argue with, not measurements.

const std = @import("std");

pub const mu0 = 4e-7 * std.math.pi;
pub const e_charge = 1.602176634e-19;
pub const amu = 1.66053906660e-27;
pub const mev = 1e6 * e_charge;

/// Deuterium-tritium burn rate per pair density (m^3/s) at ion heat t_kev.
/// Standard fit, good from 0.2 to 100 keV.
pub fn dtReactivity(t_kev: f64) f64 {
    const bg = 34.3827;
    const mrc2 = 1124656.0;
    const c1 = 1.17302e-9;
    const c2 = 1.51361e-2;
    const c3 = 7.51886e-2;
    const c4 = 4.60643e-3;
    const c5 = 1.35e-2;
    const c6 = -1.0675e-4;
    const c7 = 1.366e-5;
    const t = t_kev;
    const theta = t / (1 - t * (c2 + t * (c4 + t * c6)) / (1 + t * (c3 + t * (c5 + t * c7))));
    const xi = std.math.cbrt(bg * bg / (4 * theta));
    const cm3 = c1 * theta * @sqrt(xi / (mrc2 * t * t * t)) * @exp(-3 * xi);
    return cm3 * 1e-6;
}

/// Time for an ion's direction to get scrambled by run-ins with other ions (s).
/// Handbook formula, density in m^-3, mass in proton masses.
pub fn ionCollisionTime(n: f64, t_kev: f64, mass_amu: f64) f64 {
    const ln_lambda = 17.0;
    const t_ev = t_kev * 1e3;
    const n_cm3 = n * 1e-6;
    return 2.09e7 * std.math.pow(f64, t_ev, 1.5) * @sqrt(mass_amu) / (n_cm3 * ln_lambda);
}

/// Light shone away by electrons swerving past ions (W/m^3), hydrogen fuel.
pub fn radiation(n: f64, t_kev: f64) f64 {
    return 5.35e-37 * n * n * @sqrt(t_kev);
}

pub const Plant = struct {
    // tube
    b0: f64 = 3,
    radius: f64 = 0.3,
    length: f64 = 10,
    t_kev: f64 = 10, // ion heat
    te_kev: f64 = 0, // electron heat (0 = same as ions)
    beta: f64 = 0.3, // plasma pressure / magnet pressure (illustrative)
    // spin (from the particle run)
    volts: f64,
    loss_in_collision_times: f64, // how many collision times an ion lasts
    // gas near the edge
    shear_p: f64 = 1, // spin profile (1 = rigid, >1 = outer layers faster)
    still_frac: f64 = 0, // outer share of the plasma that does not spin
    mirror: f64 = 5, // squeeze ratio
    plate_ratio: f64 = 12.5, // middle field / plate field (plate radius^2 / middle radius^2)
    recycle: f64 = 0.5, // share of escaping ions that bounce off the plate as gas and get re-ionized there
    rf_power: f64 = 0, // W the radio wave puts into the plasma
    plug_power: f64 = 0, // W to hold the electric plugs up
    // Neutral gas at the edge of the MAIN plasma (the long middle section). Gas in
    // the end boxes is not counted: on a large real machine, end-box gas up to
    // 1e20 atoms/m^3 did not affect the main plasma. What reaches the main edge is
    // what leaks back past the squeeze. 1e14 is illustrative (a well-pumped box).
    gas_density: f64 = 1e14,
    // blanket
    blanket_k: f64 = 0.7, // how close the blanket is to self-sustaining (1 = chain reaction)
    // power conversion
    steam_eff: f64 = 0.35,
    direct_eff: f64 = 0.6, // end streams turned straight into electricity
    driver_eff: f64 = 0.7, // wall plug to spin voltage / heating
};

pub const Report = struct {
    density: f64,
    volume: f64,
    collision_time: f64,
    confinement: f64,
    fusion: f64,
    helium_heat: f64,
    radiation: f64,
    leak_heat: f64,
    spin_drive: f64,
    gas_drag: f64,
    recycle_drive: f64,
    heating_needed: f64,
    q_plasma: f64,
    edge_speed: f64,
    alfven_speed: f64, // fastest a ripple can run along the field
    sound_speed: f64,
    gas_depth: f64, // how far gas gets in before being ionized
    blanket_mult: f64,
    heat_total: f64,
    electric_gross: f64,
    electric_recirc: f64,
    electric_net: f64,
    field_inside: f64, // middle field after the plasma pushes it out
    electron_kev: f64,
    ion_to_electron: f64, // W ions hand to electrons
    heat_ions: f64, // W of outside heating ions need
    heat_electrons: f64, // W electrons need
    electron_surplus: f64, // W electrons would gain beyond their losses (they'd run hotter)
};

pub fn evaluate(p: Plant) Report {
    const m_fuel = 2.5 * amu; // average of deuterium and tritium
    const tj = p.t_kev * 1e3 * e_charge;
    const te_kev = if (p.te_kev > 0) p.te_kev else p.t_kev;
    const tej = te_kev * 1e3 * e_charge;
    const magnet_pressure = p.b0 * p.b0 / (2 * mu0);
    // pressure = n (ion heat + electron heat); colder electrons allow more density
    const n = p.beta * magnet_pressure / (tj + tej); // ions = electrons = n
    const vol = std.math.pi * p.radius * p.radius * p.length;

    const tau_c = ionCollisionTime(n, p.t_kev, 2.5);
    const tau = p.loss_in_collision_times * tau_c;

    const fusion = 0.25 * n * n * dtReactivity(p.t_kev) * 17.59 * mev * vol;
    const helium = fusion * 3.52 / 17.59;
    const rad = radiation(n, te_kev) * vol;

    // spin: rigid rotation omega; average of r^2 over a uniform column is a^2/2
    // spin rate of the outer layer, with the middle field after the plasma pushes it out
    const omega = 2 * p.volts * p.shear_p / (p.b0 * @sqrt(1 - p.beta) * p.radius * p.radius);
    // average over the column of (spin rate x radius)^2: a^2 omega^2 xs^(2p) / (2p)
    const xs = 1 - p.still_frac;
    const spin_energy = m_fuel * omega * omega * p.radius * p.radius * std.math.pow(f64, xs, 2 * p.shear_p) / (2 * p.shear_p); // per escaping ion

    const pairs_lost = n * vol / tau;
    // ion carries ~2 T_i out; electron carries ~2 T_e plus ~3.5 T_e falling
    // through the voltage layer in front of the plate
    const leak_i = pairs_lost * 2 * tj;
    // 6.8 T_e per electron: from origin's own field-line runs (reactor fieldline),
    // which give ~8.8 T per pair with ions and electrons at equal heat and a fan
    // (measured on the Russian machine: 6.3; theory: ~8).
    const leak_e = pairs_lost * 6.8 * tej;
    const leak = leak_i + leak_e;
    // Ions warmer than electrons hand them heat through collisions. Electron
    // collision time (handbook), stretched by the mass ratio for energy sharing.
    const te_ev = te_kev * 1e3;
    const tau_e = 3.44e5 * std.math.pow(f64, te_ev, 1.5) / (n * 1e-6 * 17.0);
    const tau_eq = tau_e * (2.5 * 1836.15 / 2.0);
    const p_ei = if (tj > tej) 1.5 * n * vol * (tj - tej) / tau_eq else 0;
    // Helium from fusion slows mostly on electrons; the share to ions grows with
    // electron heat (rough: crossover energy ~33 x electron heat vs 3.52 MeV).
    const e_cross = 33.0 * te_kev;
    const f_ion = e_cross / (e_cross + 3520.0);
    const drive_loss = pairs_lost * spin_energy;

    // gas: neutral atoms get ionized within a thin skin; inside that skin fast
    // ions swap with them and the new slow ion must be spun up again.
    // fastest layer: the outer edge of the spinning core
    const edge_speed = omega * p.radius * std.math.pow(f64, xs, p.shear_p - 0.5);
    const neutral_speed = 2e4; // m/s, atoms coming off the wall
    const ionize_rate = 3e-14; // m^3/s, electrons knocking electrons off atoms at keV heat
    const swap_xsec = 3e-19; // m^2, fast ion trading places with a neutral
    const depth = @min(p.radius, neutral_speed / (n * ionize_rate));
    const skin_vol = 2 * std.math.pi * p.radius * p.length * depth;
    const gas = p.gas_density * n * swap_xsec * edge_speed * skin_vol * 0.5 * m_fuel * edge_speed * edge_speed;

    // Heat each species separately. Ions lose their leak and what they hand to
    // electrons; electrons lose their leak and radiation, gain from ions.
    const h_ion = @max(0, leak_i + p_ei - f_ion * helium);
    const h_e_raw = leak_e + rad - p_ei - (1 - f_ion) * helium;
    const h_e = @max(0, h_e_raw);
    // radio-wave power goes in as heat; it covers (or exceeds) the heating needed
    const heating = @max(h_ion + h_e, p.rf_power);
    // Gas made at the plate: escaping ions hit the plate and some come back as
    // neutral atoms. Plasma near the plate ionizes them and the new ions must be
    // spun up to the local spin speed, which out at the plate is faster because
    // the field lines have spread out (radius^2 larger by plate_ratio). This is
    // the energy cost behind the "gas ionization speed" limit at the plates.
    const recycle_drive = pairs_lost * p.recycle * spin_energy * p.plate_ratio;
    const drive = drive_loss + gas + p.plug_power + recycle_drive;
    const q = fusion / (heating + drive);

    // blanket: each 14 MeV neutron causes k/(nu (1-k)) splits, nu = 2.5 neutrons per split,
    // each split ~200 MeV; lithium capture adds ~4.8 MeV per neutron.
    const splits = p.blanket_k / (2.5 * (1 - p.blanket_k));
    const mult = (14.06 + splits * 200 + 4.8) / 14.06;
    const neutron_power = fusion - helium;
    const heat_total = neutron_power * mult + rad + helium;
    // leaked particle stream goes to direct conversion; the rest is steam
    const gross = p.steam_eff * heat_total + p.direct_eff * (leak + drive_loss);
    const recirc = (heating + drive) / p.driver_eff;

    const rho = n * m_fuel;
    return .{
        .density = n,
        .volume = vol,
        .collision_time = tau_c,
        .confinement = tau,
        .fusion = fusion,
        .helium_heat = helium,
        .radiation = rad,
        .leak_heat = leak,
        .spin_drive = drive_loss,
        .gas_drag = gas,
        .recycle_drive = recycle_drive,
        .heating_needed = heating,
        .q_plasma = q,
        .edge_speed = edge_speed,
        .alfven_speed = p.b0 * @sqrt(1 - p.beta) / @sqrt(mu0 * rho),
        .sound_speed = @sqrt((tj + tej) / m_fuel),
        .gas_depth = depth,
        .blanket_mult = mult,
        .heat_total = heat_total,
        .electric_gross = gross,
        .electric_recirc = recirc,
        .electric_net = gross - recirc,
        .field_inside = p.b0 * @sqrt(1 - p.beta),
        .electron_kev = te_kev,
        .ion_to_electron = p_ei,
        .heat_ions = h_ion,
        .heat_electrons = h_e,
        .electron_surplus = @max(0, -h_e_raw),
    };
}

/// Confinement (in collision times) needed for the plant to break even on electricity.
pub fn breakEvenConfinement(p: Plant) f64 {
    var lo: f64 = 0.01;
    var hi: f64 = 1e7;
    var q = p;
    q.loss_in_collision_times = hi;
    if (evaluate(q).electric_net < 0) return std.math.inf(f64);
    for (0..200) |_| {
        const mid = @sqrt(lo * hi);
        q.loss_in_collision_times = mid;
        if (evaluate(q).electric_net > 0) hi = mid else lo = mid;
    }
    return hi;
}

test "burn rate matches the handbook value at 10 keV" {
    // tabulated: 1.136e-22 m^3/s at 10 keV
    try std.testing.expectApproxEqRel(1.136e-22, dtReactivity(10), 0.01);
    // peaks near 65 keV
    try std.testing.expect(dtReactivity(65) > dtReactivity(30));
    try std.testing.expect(dtReactivity(65) > dtReactivity(120));
}

test "ion collision time handbook check" {
    // deuterium-tritium, 1e20 m^-3, 10 keV: about 20 ms
    const t = ionCollisionTime(1e20, 10, 2.5);
    try std.testing.expect(t > 0.015 and t < 0.025);
}

test "blanket at k = 0.7 multiplies neutron energy about 14x" {
    const r = evaluate(.{ .volts = 0, .loss_in_collision_times = 10 });
    try std.testing.expect(r.blanket_mult > 13 and r.blanket_mult < 16);
}

/// Highest main-edge gas density that keeps gas drag under `frac` of fusion power.
pub fn gasAllowed(p: Plant, frac: f64) f64 {
    var q = p;
    q.gas_density = 1;
    const per_unit = evaluate(q).gas_drag;
    if (per_unit <= 0) return std.math.inf(f64);
    return frac * evaluate(p).fusion / per_unit;
}

pub const PlugCost = struct {
    density: f64, // plug density needed
    ratio: f64, // plug density / main density
    pressure_frac: f64, // plug pressure / plug magnet pressure (must stay under ~0.5)
    power: f64, // W for both plugs
    volume: f64, // m^3 for both plugs
};

/// Simple end-plug bookkeeping (no thermal barrier): the plug's voltage comes
/// from piling up extra plasma there, density rising as exp(voltage / electron
/// heat). Plug ions are only magnetically trapped, so they leak in about one of
/// their own collision times and must be replaced (by beams), each carrying
/// roughly the plug voltage plus their heat.
/// barrier_ratio > 0 switches to a thermal-barrier plug: hot electrons trapped
/// in the plug raise its voltage without piling up density, so the plug only
/// needs barrier_ratio x the main density. The power to keep those hot
/// electrons hot is NOT counted, so that case is a lower bound.
pub fn plugCost(n_main: f64, t_kev: f64, plug_volts: f64, plug_field: f64, plug_radius: f64, plug_len: f64, barrier_ratio: f64) PlugCost {
    return plugCostTe(n_main, t_kev, t_kev, plug_volts, plug_field, plug_radius, plug_len, barrier_ratio);
}

/// Plug cost with separate electron heat. Simple plug: density piles up as
/// exp(voltage / electron heat). Thermal-barrier plug (barrier_ratio > 0): plug
/// density held at barrier_ratio x main, and the voltage comes from electrons in
/// the plug kept hot (about half the plug voltage) by microwaves; that heating
/// is counted here: hot electrons are mirror-trapped and leak in about one of
/// their collision times (stretched ~1.6x by the squeeze).
pub fn plugCostTe(n_main: f64, t_kev: f64, te_kev: f64, plug_volts: f64, plug_field: f64, plug_radius: f64, plug_len: f64, barrier_ratio: f64) PlugCost {
    const te_ev = te_kev * 1e3;
    const ratio = if (barrier_ratio > 0) barrier_ratio else @exp(@min(plug_volts / te_ev, 600));
    const n_p = n_main * ratio;
    const e_ion_kev = plug_volts / 1e3 + 3 * t_kev;
    const tau = ionCollisionTime(n_p, e_ion_kev / 1.5, 2.5);
    const vol = 2 * std.math.pi * plug_radius * plug_radius * plug_len;
    var power = n_p * vol * e_ion_kev * 1e3 * e_charge / tau;
    var pressure = n_p * (e_ion_kev / 1.5 + te_kev) * 1e3 * e_charge;
    if (barrier_ratio > 0) {
        const tep_ev = 0.5 * plug_volts;
        const tau_ep = 1.6 * 3.44e5 * std.math.pow(f64, tep_ev, 1.5) / (n_p * 1e-6 * 17.0);
        power += n_p * vol * 1.5 * tep_ev * e_charge / tau_ep;
        pressure += n_p * tep_ev * e_charge;
    }
    return .{
        .density = n_p,
        .ratio = ratio,
        .pressure_frac = pressure / (plug_field * plug_field / (2 * mu0)),
        .power = power,
        .volume = vol,
    };
}

// ------------------------------------------------------------ stability checklist
//
// Rules of thumb from experiments and theory, reported as margins (how far from
// each limit), not as a simulation. "margin" > 1 means on the safe side.

pub const Check = struct {
    name: []const u8,
    value: f64,
    limit: f64,
    margin: f64, // >1 safe
    note: []const u8,
    soft: bool = false, // a cost already counted in the power, not a hard limit
};

pub const StabilityInput = struct {
    plant: Plant,
    plate_edge_speed: f64, // m/s: fastest plasma where it meets the plate
    plug_pressure_frac: f64 = 0, // 0 if no plug
};

pub fn stability(si: StabilityInput, out: *[6]Check) void {
    const p = si.plant;
    const r = evaluate(p);
    const tj = p.t_kev * 1e3 * e_charge;
    const m_fuel = 2.5 * amu;
    const b_in = p.b0 * @sqrt(1 - p.beta);
    const a = p.radius;
    const xs_s = 1 - p.still_frac;
    const u = r.edge_speed;
    const omega = u / (a * @sqrt(xs_s)); // spin rate of the fastest layer
    const cs = @sqrt(2 * tj / m_fuel);

    // 1. Sideways bulging (layers swapping places). Two pushes drive it: pressure
    // against outward-curving field lines, and the spin flinging plasma outward.
    // Field-line curvature at the edge of the middle: a (R-1) (pi/L)^2.
    const k = std.math.pi / p.length;
    const curv = a * (p.mirror - 1) * k * k;
    const lp = 0.5 * a; // how quickly pressure falls toward the edge
    const growth = @sqrt(cs * cs * curv / lp + u * u / (a * lp));
    const shear = @abs(2 * (p.shear_p - 1) * omega); // r d(omega)/dr at the edge
    out[0] = .{ .name = "sideways bulging", .value = shear, .limit = growth, .margin = shear / growth, .note = "layer speed difference vs. how fast bulges grow (1/s)" };

    // 2. Spin speed: experiments never got the spin past the ripple speed.
    out[1] = .{ .name = "spin speed", .value = u, .limit = r.alfven_speed, .margin = r.alfven_speed / u, .note = "edge speed vs. ripple speed along the field (m/s)" };

    // 3. Pressure: plasma pushing the field aside. A large Russian machine held 0.6 stably.
    out[2] = .{ .name = "plasma pressure", .value = p.beta, .limit = 0.6, .margin = 0.6 / p.beta, .note = "plasma / magnet pressure; 0.6 held in experiments" };

    // 4. Fast-ion ripples: driven by a lopsided ion mix in big plasmas (radius many
    // ion orbits across). A plugged middle keeps the mix even, which helps.
    const orbit = m_fuel * cs / (e_charge * b_in);
    const size = a / orbit;
    out[3] = .{ .name = "fast-ion ripples", .value = size, .limit = 50, .margin = 50 / size, .note = "plasma radius in ion orbits; risk grows above ~50 (rough)" };

    // 5. Plug pressure vs its magnet.
    if (si.plug_pressure_frac > 0) {
        out[4] = .{ .name = "plug pressure", .value = si.plug_pressure_frac, .limit = 0.5, .margin = 0.5 / si.plug_pressure_frac, .note = "plug plasma / magnet pressure" };
    } else {
        out[4] = .{ .name = "plug pressure", .value = 0, .limit = 0.5, .margin = std.math.inf(f64), .note = "no plug" };
    }

    // 6. Gas ionization at the plate edge (soft). Experiments got ~2x past it once
    // the plasma pulled away from the insulators.
    const civ = @sqrt(2 * 13.6 * e_charge / (2.0 * amu));
    // From origin's own particle runs (reactor civ): below ~5x the gas threshold the
    // runaway does not start; at 10x it is mild; at 30x any heat-driven gas release
    // runs away. Use 10x as the line.
    out[5] = .{ .name = "gas runaway at plate", .value = si.plate_edge_speed, .limit = 10 * civ, .margin = 10 * civ / si.plate_edge_speed, .note = "fastest plate speed vs. 10x gas threshold (from reactor civ runs)" };
}

/// Electron heat where electrons' gains (from ions and helium) match their losses
/// (leaking with ions, radiation), with no outside electron heating. Returns the
/// ion heat if electrons would need heating even when as hot as the ions.
pub fn selfElectronHeat(p: Plant) f64 {
    var lo: f64 = 0.05;
    var hi: f64 = p.t_kev;
    var q = p;
    q.te_kev = hi;
    if (evaluate(q).electron_surplus <= 0) return hi;
    for (0..80) |_| {
        const mid = 0.5 * (lo + hi);
        q.te_kev = mid;
        if (evaluate(q).electron_surplus > 0) lo = mid else hi = mid;
    }
    return 0.5 * (lo + hi);
}
