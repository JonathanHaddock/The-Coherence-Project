const std = @import("std");
const detector = @import("visualization/detector.zig");

const constants = @import("science/constants.zig");
const units = @import("science/units.zig");
const particles = @import("science/particles.zig");
const observations = @import("science/observations.zig");
const koide = @import("analysis/koide.zig");
const projector = @import("analysis/projector.zig");
const weak = @import("analysis/weak.zig");
const charge = @import("analysis/charge.zig");
const majorana = @import("analysis/majorana.zig");
const selection = @import("analysis/selection.zig");
const universality = @import("analysis/universality.zig");
const generations = @import("analysis/generations.zig");
const export_ = @import("dataset/export.zig");
const weak_svg = @import("visualization/weak_svg.zig");
const kinematics = @import("analysis/kinematics.zig");
const manifest = @import("dataset/manifest.zig");
const events = @import("dataset/events.zig");
const store = @import("dataset/store.zig");
const spectrum = @import("analysis/spectrum.zig");
const spectrum_svg = @import("visualization/spectrum_svg.zig");
const projector_svg = @import("visualization/projector_svg.zig");
const engine = @import("engine/pixel.zig");
const clocks = @import("engine/clocks.zig");
const grid3 = @import("engine/grid3.zig");
const lepton = @import("engine/lepton.zig");
const record = @import("engine/record.zig");
const photo = @import("engine/photo.zig");
const reactor_mat = @import("reactor/materials.zig");
const diffusion = @import("reactor/diffusion.zig");
const kinetics = @import("reactor/kinetics.zig");
const diffusion2d = @import("reactor/diffusion2d.zig");
const rdesign = @import("reactor/design.zig");
const spin = @import("reactor/spin.zig");
const plant = @import("reactor/plant.zig");
const civ = @import("reactor/civ.zig");
const fieldline = @import("reactor/fieldline.zig");
const heatmap_svg = @import("visualization/heatmap_svg.zig");
const reactor_svg = @import("visualization/reactor_svg.zig");

test {
    _ = reactor_mat;
    _ = diffusion;
    _ = kinetics;
    _ = diffusion2d;
    _ = rdesign;
    _ = spin;
    _ = plant;
    _ = civ;
    _ = fieldline;
    _ = koide;
    _ = projector;
    _ = weak;
    _ = charge;
    _ = majorana;
    _ = selection;
    _ = universality;
    _ = generations;
    _ = export_;
    _ = weak_svg;
    _ = kinematics;
    _ = manifest;
    _ = events;
    _ = store;
    _ = spectrum;
    _ = detector;
    _ = projector_svg;
    _ = engine;
    _ = clocks;
    _ = grid3;
    _ = lepton;
    _ = record;
    _ = photo;
    _ = @import("visualization/labels.zig");
}

fn header() void {
    std.debug.print(
        \\
        \\========================================
        \\                 ORIGIN
        \\       PARTICLE OBSERVATION ENGINE
        \\========================================
        \\
    , .{});
}

fn help() void {
    std.debug.print(
        \\
        \\USAGE:
        \\  origin info
        \\  origin science
        \\  origin catalogue
        \\  origin constants
        \\  origin observe <particle>
        \\  origin dataset
        \\  origin analyze [dataset]
        \\  origin koide
        \\  origin project [a b c]
        \\  origin chart [a b c] [--no-open]
        \\  origin app [--no-open]
        \\  origin weak [--no-open]
        \\  origin charge
        \\  origin majorana
        \\  origin export
        \\  origin universality
        \\  origin generations
        \\  origin display [dataset] [event]
        \\  origin engine [ticks] [seed]
        \\  origin clocks [seed]
        \\  origin lattice3 [display] [update] [core] [ticks] [gravity]
        \\  origin lepton [core] [ticks] [v1|signed|turing]
        \\  origin structure [--no-open]
        \\  origin possibility [--no-open]
        \\  origin photo [all7|next] [ticks] [none|same|unreal]
        \\  origin pixel [--no-open]
        \\  origin record mode=lattice|v1|signed|turing|control core=.. p=.. ticks=.. every=.. [display=.. update=.. gravity=on seed=..]
        \\  origin reactor core [geom=slab|cyl|sphere] [fuel=cm] [refl=water|graphite|none] [rt=cm] [--no-open]
        \\  origin reactor critical [geom=..] [refl=..] [rt=cm]
        \\  origin reactor kinetics [rho=dollars] [t=s] [feedback=on|off] [--no-open]
        \\  origin reactor lattice [rods=out|all|center|ring|checker] [h=cm] [ins=0..1] [boron=ppm] [fuel=cm] [refl=..] [rt=cm] [cell=cm] [--no-open]
        \\  origin reactor boron [rods=..] [h=cm] [ins=0..1] [fuel=cm] [refl=..] [rt=cm] [cell=cm]
        \\  origin reactor design <file.json> [--no-open]
        \\  origin reactor optimize <file.json> [--no-open]
        \\  origin reactor materials
        \\  origin reactor fieldline [expansion=x] [yield=y] [backscatter=b] [steps=n]   (no options: benchmark sweep)
        \\  origin reactor civ [mi=ion_mass_in_electrons] [steps=n] [kion=rate] [desorb=0..1] [pump=time] [speed=x]
        \\  origin reactor spin [kv=volts_k] [mirror=ratio] [b=tesla] [tk=keV] [nu=kHz] [us=microseconds] [gap=kV_per_mm] [rings=n] [--no-open]
        \\  origin reactor fan [b=tesla] [mirror=ratio] [fan=plate_tesla] [tk=keV] [nu=kHz] [us=microseconds] [gap=kV_per_mm] [--no-open]
        \\  origin reactor plant [b=tesla] [mirror=ratio] [fan=plate_tesla] [tk=keV] [beta=0..1] [gas=atoms_per_m3] [k=0..1] [plug=tesla] [ring=cm] [cells=n] [cell=m] [dip=0..1] [gate=tesla] [rf=kV_per_m] [res=0..1] [eplug=kV] [barrier=density_ratio] [spincap=0..1] [shear=p] [still=0..0.5] [plate=auto|fixed] [recycle=0..1] [helix=0..1] [hm=1|2] [hl=m] [hs=1|-1] [simnu=kHz] [gap=kV_per_mm] [us=microseconds]
        \\  origin help
        \\
    , .{});
}

fn info() void {
    std.debug.print(
        \\
        \\ORIGIN SYSTEM INFORMATION
        \\
        \\Version:       0.4.0
        \\Language:      Zig 0.17.0
        \\Platform:      macOS
        \\Storage:       Local
        \\Interface:     Terminal
        \\
        \\Scientific modules: ONLINE
        \\Particle catalogue: ONLINE
        \\Dataset engine:     ONLINE (CMS open data, adler32 verified)
        \\Analysis engine:    ONLINE (Koide, invariant mass)
        \\Event display:      ONLINE
        \\
    , .{});
}

fn catalogue() void {
    std.debug.print(
        \\
        \\========================================
        \\          PARTICLE CATALOGUE
        \\========================================
        \\
    , .{});

    for (std.enums.values(particles.Family)) |family| {
        std.debug.print("\n{s}\n", .{family.label()});
        for (particles.catalogue) |p| {
            if (p.family == family) std.debug.print("  {s:<9} {s}\n", .{ p.name, p.symbol });
        }
    }

    std.debug.print("\nTotal registered particles: {d}\n", .{particles.catalogue.len});
}

fn printConstants() void {
    std.debug.print(
        \\
        \\========================================
        \\          PHYSICAL CONSTANTS
        \\========================================
        \\
        \\Speed of light:       {} m/s
        \\Planck constant:      {} J*s
        \\Elementary charge:    {} C
        \\Electron mass:        {} kg
        \\Proton mass:          {} kg
        \\Neutron mass:         {} kg
        \\Gravitational const:  {}
        \\Boltzmann constant:   {}
        \\Avogadro constant:    {}
        \\
    , .{
        constants.speed_of_light,
        constants.planck_constant,
        constants.elementary_charge,
        constants.electron_mass,
        constants.proton_mass,
        constants.neutron_mass,
        constants.gravitational_constant,
        constants.boltzmann_constant,
        constants.avogadro_constant,
    });
}

fn observe(p: particles.Particle) void {
    std.debug.print(
        \\
        \\========================================
        \\          PARTICLE OBSERVATION
        \\========================================
        \\
        \\Particle:       {s}
        \\Symbol:         {s}
        \\Rest mass:      {} kg
        \\Charge:         {} elementary charges
        \\
    , .{
        p.name,
        p.symbol,
        p.mass_kg,
        p.charge_e,
    });

    if (p.mass_kg == 0.0) {
        std.debug.print(
            \\
            \\Particle classification: Massless boson
            \\Rest mass: zero
            \\Energy: depends on frequency
            \\Momentum: depends on energy
            \\
        , .{});
    } else {
        std.debug.print(
            \\
            \\Particle classification: Massive particle
            \\
        , .{});
    }

    std.debug.print(
        \\
        \\Observation status: THEORETICAL
        \\
    , .{});
}

fn science() void {
    const vector = observations.Vector3{
        .x = 3.0,
        .y = 4.0,
        .z = 0.0,
    };

    std.debug.print(
        \\
        \\========================================
        \\          ORIGIN SCIENCE ENGINE
        \\========================================
        \\
        \\MEASUREMENT SYSTEM
        \\
        \\Length: meters
        \\Mass: kilograms
        \\Time: seconds
        \\Momentum: kg*m/s
        \\Energy: joules
        \\
        \\1000 meters = {} kilometers
        \\
        \\OBSERVATION FRAMEWORK
        \\
        \\Test vector magnitude: {}
        \\
        \\Scientific modules: ONLINE
        \\Particle entries: {d}
        \\
    , .{
        units.metersToKilometers(1000.0),
        observations.positionMagnitude(vector),
        particles.catalogue.len,
    });
}

fn dataset(io: std.Io, gpa: std.mem.Allocator) !void {
    std.debug.print(
        \\
        \\========================================
        \\          DATASET ENGINE
        \\========================================
        \\
        \\Manifests: {s}/   Raw data: {s}/
        \\
        \\  {s:<22} {s:>10}  {s:>9}  {s:>8}  {s}
        \\
    , .{ store.manifests_dir, store.raw_dir, "DATASET", "BYTES", "EVENTS", "ADLER32", "STATUS" });

    var cat = try store.Catalogue.load(io, gpa);
    defer cat.deinit();

    var missing: usize = 0;
    for (cat.entries) |entry| {
        const check = try store.verify(io, gpa, entry);
        switch (check.status) {
            .missing => {
                missing += 1;
                std.debug.print("  {s:<22} {d:>10}  {s:>9}  {x:0>8}  MISSING\n", .{ entry.name, entry.size, "-", entry.adler32 });
            },
            .wrong_size => std.debug.print("  {s:<22} {d:>10}  {s:>9}  {x:0>8}  WRONG SIZE (expected {d})\n", .{ entry.name, check.actual_size, "-", check.actual_adler32, entry.size }),
            .bad_checksum => std.debug.print("  {s:<22} {d:>10}  {s:>9}  {x:0>8}  BAD CHECKSUM (expected {x:0>8})\n", .{ entry.name, check.actual_size, "-", check.actual_adler32, entry.adler32 }),
            .ok => {
                const evs = try store.loadEvents(io, gpa, entry);
                defer gpa.free(evs);
                std.debug.print("  {s:<22} {d:>10}  {d:>9}  {x:0>8}  VERIFIED\n", .{ entry.name, check.actual_size, evs.len, check.actual_adler32 });
            },
        }
    }

    if (missing > 0) {
        std.debug.print("\n{d} dataset(s) missing. Download with: scripts/fetch.sh\n", .{missing});
    }
}

const default_dataset = "Dimuon_DoubleMu";

fn analyze(io: std.Io, gpa: std.mem.Allocator, name: []const u8) !void {
    var cat = try store.Catalogue.load(io, gpa);
    defer cat.deinit();
    const entry = cat.find(name) orelse {
        std.debug.print("\nUnknown dataset: {s}. Run 'origin dataset' to list them.\n", .{name});
        return;
    };

    const evs = try store.loadEvents(io, gpa, entry);
    defer gpa.free(evs);

    // Opposite-charge pairs only: a neutral resonance decays to mu+ mu-.
    var masses: std.ArrayList(f64) = .empty;
    defer masses.deinit(gpa);
    for (evs) |ev| {
        if (ev.oppositeCharge()) try masses.append(gpa, ev.mass());
    }
    std.mem.sort(f64, masses.items, {}, std.sort.asc(f64));

    std.debug.print(
        \\
        \\========================================
        \\          DIMUON MASS ANALYSIS
        \\========================================
        \\
        \\Dataset:            {s} (verified)
        \\Events:             {d}
        \\Opposite-charge:    {d}
        \\Mass range:         {d:.3} - {d:.1} GeV
        \\
        \\SPECTRUM (log scale, # = factor of ~1.25 in events)
        \\
    , .{ entry.name, evs.len, masses.items.len, masses.items[0], masses.items[masses.items.len - 1] });

    var terminal = try spectrum.LogHistogram.init(gpa, 0.5, 200, 40);
    defer terminal.deinit(gpa);
    for (masses.items) |m| terminal.fill(m);
    const scale = 50.0 / @log(@as(f64, @floatFromInt(@max(terminal.max(), 2))) + 1);
    for (terminal.counts, 0..) |count, i| {
        const bar: usize = @intFromFloat(@log(@as(f64, @floatFromInt(count)) + 1) * scale);
        std.debug.print("  {d:>7.2} GeV {d:>6} ", .{ terminal.edge(i), count });
        for (0..bar) |_| std.debug.print("#", .{});
        std.debug.print("\n", .{});
    }

    std.debug.print(
        \\
        \\RESONANCES (measured peak vs PDG 2024)
        \\
        \\  {s:<12} {s:>10} {s:>10} {s:>9} {s:>8} {s:>9}
        \\
    , .{ "PARTICLE", "PDG GeV", "FOUND GeV", "DIFF %", "EVENTS", "PEAK/BKG" });

    var labels: std.ArrayList(spectrum_svg.Label) = .empty;
    defer labels.deinit(gpa);
    for (spectrum.known) |r| {
        // Detector resolution grows with mass; the Z needs a wider window.
        const half_width: f64 = if (r.pdg_mass > 50) 0.04 else 0.015;
        const peak = spectrum.findPeak(masses.items, r.pdg_mass, half_width) orelse continue;
        if (peak.significance_ratio < 1.5) continue;
        std.debug.print("  {s:<12} {d:>10.4} {d:>10.4} {d:>9.3} {d:>8} {d:>9.1}\n", .{
            r.name, r.pdg_mass, peak.mass, 100 * (peak.mass - r.pdg_mass) / r.pdg_mass, peak.events, peak.significance_ratio,
        });
        try labels.append(gpa, .{ .name = r.name, .mass = peak.mass });
    }
    if (labels.items.len == 0) std.debug.print("  none found above background\n", .{});

    // Results: a fine histogram as CSV and SVG.
    var fine = try spectrum.LogHistogram.init(gpa, 0.25, 300, 300);
    defer fine.deinit(gpa);
    for (masses.items) |m| fine.fill(m);

    const stem = entry.name[0 .. std.mem.lastIndexOfScalar(u8, entry.name, '.') orelse entry.name.len];
    try std.Io.Dir.cwd().createDirPath(io, store.results_dir);

    var csv: std.Io.Writer.Allocating = .init(gpa);
    defer csv.deinit();
    try csv.writer.print("mass_lo_gev,mass_hi_gev,events\n", .{});
    for (fine.counts, 0..) |count, i| try csv.writer.print("{d:.5},{d:.5},{d}\n", .{ fine.edge(i), fine.edge(i + 1), count });
    const csv_path = try std.fmt.allocPrint(gpa, "{s}/{s}-mass.csv", .{ store.results_dir, stem });
    defer gpa.free(csv_path);
    try std.Io.Dir.cwd().writeFile(io, .{ .sub_path = csv_path, .data = csv.written() });

    const title = try std.fmt.allocPrint(gpa, "CMS 2011 {s}: DIMUON MASS SPECTRUM ({d} pairs)", .{ stem, masses.items.len });
    defer gpa.free(title);
    const svg = try spectrum_svg.render(gpa, title, fine, labels.items);
    defer gpa.free(svg);
    const svg_path = try std.fmt.allocPrint(gpa, "{s}/{s}-mass.svg", .{ store.results_dir, stem });
    defer gpa.free(svg_path);
    try std.Io.Dir.cwd().writeFile(io, .{ .sub_path = svg_path, .data = svg });

    std.debug.print("\nWrote {s}\nWrote {s}\n", .{ csv_path, svg_path });
}

fn display(io: std.Io, gpa: std.mem.Allocator, name: []const u8, index_arg: ?[]const u8) !void {
    var cat = try store.Catalogue.load(io, gpa);
    defer cat.deinit();
    const entry = cat.find(name) orelse {
        std.debug.print("\nUnknown dataset: {s}. Run 'origin dataset' to list them.\n", .{name});
        return;
    };

    const evs = try store.loadEvents(io, gpa, entry);
    defer gpa.free(evs);

    // Default: the first opposite-charge event near the Z mass, the cleanest
    // picture of a heavy particle decaying to two muons.
    const index: usize = if (index_arg) |text| std.fmt.parseInt(usize, text, 10) catch {
        std.debug.print("\nEvent number must be a non-negative integer, got: {s}\n", .{text});
        return;
    } else for (evs, 0..) |ev, i| {
        if (ev.oppositeCharge() and @abs(ev.mass() - 91.19) < 3) break i;
    } else 0;

    if (index >= evs.len) {
        std.debug.print("\nEvent {d} out of range; {s} has {d} events (0-{d}).\n", .{ index, entry.name, evs.len, evs.len - 1 });
        return;
    }
    const ev = evs[index];

    const stem = entry.name[0 .. std.mem.lastIndexOfScalar(u8, entry.name, '.') orelse entry.name.len];
    const title = try std.fmt.allocPrint(gpa, "ORIGIN EVENT DISPLAY: CMS 2011 {s} #{d}", .{ stem, index });
    defer gpa.free(title);
    const svg = try detector.render(gpa, title, ev);
    defer gpa.free(svg);

    try std.Io.Dir.cwd().createDirPath(io, store.results_dir);
    const path = try std.fmt.allocPrint(gpa, "{s}/event-{s}-{d}.svg", .{ store.results_dir, stem, index });
    defer gpa.free(path);
    try std.Io.Dir.cwd().writeFile(io, .{ .sub_path = path, .data = svg });

    std.debug.print(
        \\
        \\========================================
        \\          EVENT DISPLAY
        \\========================================
        \\
        \\Dataset:  {s}, event {d} of {d}
        \\Run {d}, event {d}
        \\Muon 1:   charge {d:>2}  pt {d:>7.2} GeV
        \\Muon 2:   charge {d:>2}  pt {d:>7.2} GeV
        \\Mass:     {d:.3} GeV
        \\
        \\Wrote {s}
        \\
    , .{ entry.name, index, evs.len, ev.run, ev.event, ev.mu1.charge, ev.mu1.p.pt(), ev.mu2.charge, ev.mu2.p.pt(), ev.mass(), path });
}

fn projectRow(label: []const u8, v: [3]f64) void {
    const s = projector.split(v);
    std.debug.print("  {s:<26} {d:>7.4} {d:>7.4} {d:>7.4}   {d:>6.3} {d:>6.3} {d:>6.3} {d:>6.3}\n", .{
        label, v[0], v[1], v[2], s.identity, s.q, s.d, s.omega,
    });
}

fn projectHeader(title: []const u8) void {
    std.debug.print("\n{s}\n  {s:<26} {s:>7} {s:>7} {s:>7}   {s:>6} {s:>6} {s:>6} {s:>6}\n", .{ title, "VECTOR", "v1", "v2", "v3", "IDENT", "Q", "D", "OMEGA" });
}

fn projectReport(args: *std.process.Args.Iterator) void {
    std.debug.print(
        \\
        \\========================================
        \\          PROJECTOR ANALYSIS
        \\========================================
        \\
        \\Splits a 3-vector v between two projectors:
        \\  P1 = J/3      identity (the democratic direction 1,1,1)
        \\  P2 = I - J/3  differentiation (the plane orthogonal to it)
        \\IDENT = |P1 v|^2/|v|^2.  Q = 1/(3 IDENT).  D = (Q - 1/3)/(2/3).  OMEGA = 4D(1-D).
        \\D = 0 pure identity, 1 pure differentiation. No assumption that v is a mass.
        \\
    , .{});

    // Custom vector: origin project a b c
    if (args.next()) |first| {
        var v: [3]f64 = undefined;
        v[0] = std.fmt.parseFloat(f64, first) catch return badVector(first);
        for (1..3) |k| {
            const text = args.next() orelse {
                std.debug.print("\nUsage: origin project [a b c]\n", .{});
                return;
            };
            v[k] = std.fmt.parseFloat(f64, text) catch return badVector(text);
        }
        projectHeader("YOUR VECTOR");
        projectRow("input", v);
        return;
    }

    projectHeader("MASS VECTORS v = sqrt(m)  (reproduces Koide; included for comparison)");
    const sq = struct {
        fn of(a: particles.Particle, b: particles.Particle, c: particles.Particle) [3]f64 {
            // Normalise so the components are readable; the split is scale-free.
            const n = @sqrt(a.mass_kg) + @sqrt(b.mass_kg) + @sqrt(c.mass_kg);
            return .{ @sqrt(a.mass_kg) / n, @sqrt(b.mass_kg) / n, @sqrt(c.mass_kg) / n };
        }
    }.of;
    projectRow("charged leptons e,mu,tau", sq(particles.electron, particles.muon, particles.tau));
    projectRow("down quarks d,s,b", sq(particles.down, particles.strange, particles.bottom));
    projectRow("up quarks u,c,t", sq(particles.up, particles.charm, particles.top));

    const u = projector.pmns();
    const v = projector.ckm;
    projectHeader("MIXING VECTORS, NO MASS: |U| neutrino (PMNS), |V| quark (CKM) amplitudes");
    const lepton_rows = [_][]const u8{ "PMNS row e", "PMNS row mu", "PMNS row tau" };
    const nu_cols = [_][]const u8{ "PMNS column nu1", "PMNS column nu2", "PMNS column nu3" };
    const up_rows = [_][]const u8{ "CKM row u", "CKM row c", "CKM row t" };
    const down_cols = [_][]const u8{ "CKM column d", "CKM column s", "CKM column b" };
    var lepton_d: f64 = 0;
    var quark_d: f64 = 0;
    for (0..3) |i| {
        projectRow(lepton_rows[i], projector.row(u, i));
        lepton_d += projector.split(projector.row(u, i)).d;
    }
    for (0..3) |i| {
        projectRow(nu_cols[i], projector.column(u, i));
        lepton_d += projector.split(projector.column(u, i)).d;
    }
    for (0..3) |i| {
        projectRow(up_rows[i], projector.row(v, i));
        quark_d += projector.split(projector.row(v, i)).d;
    }
    for (0..3) |i| {
        projectRow(down_cols[i], projector.column(v, i));
        quark_d += projector.split(projector.column(v, i)).d;
    }
    lepton_d /= 6;
    quark_d /= 6;

    std.debug.print(
        \\
        \\SECTOR SUMMARY (mean D over rows and columns)
        \\  lepton sector (PMNS)  D = {d:.3}
        \\  quark sector (CKM)    D = {d:.3}
        \\
        \\  Each mixing row belongs to one family (PMNS rows: charged leptons,
        \\  columns: neutrinos; CKM rows: up quarks, columns: down quarks), but a
        \\  mixing matrix is shared by its two families, so sector D is the
        \\  cleanest mass-free comparison.
        \\
        \\Sources: CKM PDG 2024 global fit; PMNS from PDG 2024 normal-ordering
        \\angles (sin^2 t12 = 0.307, sin^2 t23 = 0.558, sin^2 t13 = 0.0219, delta = 1.19 pi).
        \\
    , .{ lepton_d, quark_d });
}

/// Mass-free points for each entity, from the mixing matrices.
fn mixingPoints(buf: *[12]projector_svg.Point) [3][]const projector_svg.Point {
    const u = projector.pmns();
    const v = projector.ckm;
    const nu = [_][]const u8{ "nu1", "nu2", "nu3" };
    const lep = [_][]const u8{ "e", "mu", "tau" };
    const up = [_][]const u8{ "u", "c", "t" };
    const down = [_][]const u8{ "d", "s", "b" };
    for (0..3) |i| {
        buf[i] = .{ .label = nu[i], .v = projector.column(u, i), .entity = projector_svg.neutrinos };
        buf[3 + i] = .{ .label = lep[i], .v = projector.row(u, i), .entity = projector_svg.charged_leptons };
        buf[6 + i] = .{ .label = up[i], .v = projector.row(v, i), .entity = projector_svg.quarks };
        buf[9 + i] = .{ .label = down[i], .v = projector.column(v, i), .entity = projector_svg.quarks };
    }
    return .{ buf[0..3], buf[3..6], buf[6..12] };
}

fn writeAndOpen(io: std.Io, gpa: std.mem.Allocator, name: []const u8, svg: []const u8, open_it: bool) !void {
    try std.Io.Dir.cwd().createDirPath(io, store.results_dir);
    const path = try std.fmt.allocPrint(gpa, "{s}/{s}", .{ store.results_dir, name });
    defer gpa.free(path);
    try std.Io.Dir.cwd().writeFile(io, .{ .sub_path = path, .data = svg });
    std.debug.print("Wrote {s}\n", .{path});
    if (!open_it) return;
    // macOS: show the chart in the default viewer.
    const result = std.process.run(gpa, io, .{ .argv = &.{ "open", path } }) catch {
        std.debug.print("  (could not open it automatically; open the file above)\n", .{});
        return;
    };
    gpa.free(result.stdout);
    gpa.free(result.stderr);
}

fn chart(io: std.Io, gpa: std.mem.Allocator, args: *std.process.Args.Iterator) !void {
    std.debug.print(
        \\
        \\========================================
        \\          CHARTS
        \\========================================
        \\
        \\
    , .{});

    var open_it = true;
    var custom: ?[3]f64 = null;
    var values: [3]f64 = undefined;
    var n: usize = 0;
    while (args.next()) |arg| {
        if (std.mem.eql(u8, arg, "--no-open")) {
            open_it = false;
            continue;
        }
        if (n == 3) return badVector(arg);
        values[n] = std.fmt.parseFloat(f64, arg) catch return badVector(arg);
        n += 1;
    }
    if (n == 3) custom = values else if (n != 0) {
        std.debug.print("Usage: origin chart [a b c] [--no-open]\n", .{});
        return;
    }

    var buf: [12]projector_svg.Point = undefined;
    const groups = mixingPoints(&buf);

    var points: [13]projector_svg.Point = undefined;
    @memcpy(points[0..12], &buf);
    var count: usize = 12;
    var entities: [4]projector_svg.Entity = .{ projector_svg.neutrinos, projector_svg.charged_leptons, projector_svg.quarks, projector_svg.user };
    var entity_count: usize = 3;
    if (custom) |v| {
        points[12] = .{ .label = "yours", .v = v, .entity = projector_svg.user };
        count = 13;
        entity_count = 4;
        const s = projector.split(v);
        std.debug.print("Your vector ({d}, {d}, {d}): D = {d:.3}, identity share = {d:.3}\n\n", .{ v[0], v[1], v[2], s.d, s.identity });
    }

    const tri = try projector_svg.triangle(gpa, points[0..count], entities[0..entity_count]);
    defer gpa.free(tri);
    try writeAndOpen(io, gpa, "triangle.svg", tri, open_it);

    var rows_buf: [4][]const projector_svg.Point = .{ groups[0], groups[1], groups[2], points[12..13] };
    const rows = rows_buf[0 .. if (custom != null) 4 else 3];
    const ax = try projector_svg.axis(gpa, rows);
    defer gpa.free(ax);
    try writeAndOpen(io, gpa, "axis.svg", ax, open_it);
}

const app_template = @embedFile("app/app.html");
const structure_template = @embedFile("app/structure.html");
const possibility_template = @embedFile("app/possibility.html");
const pixel_template = @embedFile("app/pixel.html");

/// One pixel: quark node, the three lepton points, neutrino node. Driven by hand.
fn pixelPage(io: std.Io, gpa: std.mem.Allocator, args: *std.process.Args.Iterator) !void {
    var open_it = true;
    while (args.next()) |arg| {
        if (std.mem.eql(u8, arg, "--no-open")) open_it = false;
    }
    try writeAndOpen(io, gpa, "pixel.html", pixel_template, open_it);
}

/// Unrealized-possibility model: a flash realizes 1 of the 8 three-cell
/// patterns; the neutrino is the other 7. Compared with measured PMNS columns.
fn possibilityPage(io: std.Io, gpa: std.mem.Allocator, args: *std.process.Args.Iterator) !void {
    var open_it = true;
    while (args.next()) |arg| {
        if (std.mem.eql(u8, arg, "--no-open")) open_it = false;
    }
    const u = projector.pmns();
    var cols_u: [3][3]f64 = undefined;
    for (0..3) |i| cols_u[i] = projector.column(u, i);
    var json: std.Io.Writer.Allocating = .init(gpa);
    defer json.deinit();
    const w = &json.writer;
    try w.print("{{", .{});
    try writeVectors(w, "pmns_rows", u, false);
    try writeVectors(w, "pmns_columns", cols_u, false);
    try w.print("\"source\":\"Mixing amplitudes |U| (PMNS), PDG 2024, from ORIGIN.\"}}", .{});
    const html = try std.mem.replaceOwned(u8, gpa, possibility_template, "/*ORIGIN_DATA*/{}", json.written());
    defer gpa.free(html);
    try writeAndOpen(io, gpa, "possibility.html", html, open_it);
}

/// Model page: the charged-lepton family in the mass view (Koide) and the
/// coupling view (1/3 split), plus where each holds in energy.
fn structurePage(io: std.Io, gpa: std.mem.Allocator, args: *std.process.Args.Iterator) !void {
    var open_it = true;
    while (args.next()) |arg| {
        if (std.mem.eql(u8, arg, "--no-open")) open_it = false;
    }
    const g = generations;
    const rule = weak.solve(1.0 / 3.0);
    const mz = weak.measured[0];
    // E158 Moller scattering, MS-bar at Q^2 = 0.026 GeV^2 (Q = 0.161 GeV):
    // 0.2381 +- 0.0015 (stat) +- 0.0014 (syst), Mastromarino, Caltech thesis 2004.
    const e158_v: f64 = 0.2381;
    const e158_e: f64 = @sqrt(0.0015 * 0.0015 + 0.0014 * 0.0014);
    const q_e158: f64 = @sqrt(0.026);
    var j: std.Io.Writer.Allocating = .init(gpa);
    defer j.deinit();
    try j.writer.print(
        \\{{"m_e":{d},"m_mu":{d},"m_tau":{d},"rule_s":{d:.6},"pull_z":{d:.3},"pull_e158":{d:.3},
        \\"running":[[0.0003,0.2387],[{d:.4},0.2387],[91.1876,{d}],[172.5,0.23462]],
        \\"points":[{{"q":{d:.4},"v":{d},"err":{d:.5},"label":"E158 (e⁻e⁻), MS-bar","ok":false,"left":true}},
        \\{{"q":91.1876,"v":{d},"err":{d},"label":"Z mass, PDG 2025","ok":true,"left":true}},
        \\{{"q":172.5,"v":0.23462,"err":0.00012,"label":"top mass (SM calc.)","ok":false,"left":false}}]}}
    , .{ g.m_e, g.m_mu, g.tau_measurements[0].value, rule, (rule - mz.value) / mz.err, (rule - e158_v) / e158_e, q_e158, mz.value, q_e158, e158_v, e158_e, mz.value, mz.err });
    const html = try std.mem.replaceOwned(u8, gpa, structure_template, "/*DATA*/{}", j.written());
    defer gpa.free(html);
    try writeAndOpen(io, gpa, "structure.html", html, open_it);
}

fn writeVectors(w: *std.Io.Writer, name: []const u8, vs: [3][3]f64, last: bool) !void {
    try w.print("\"{s}\":[", .{name});
    for (vs, 0..) |v, i| {
        try w.print("[{d:.6},{d:.6},{d:.6}]{s}", .{ v[0], v[1], v[2], if (i < 2) "," else "" });
    }
    try w.print("]{s}", .{if (last) "" else ","});
}

/// Interactive explorer: the HTML template with ORIGIN's mixing data
/// injected, written to results/ and opened in the browser.
fn app(io: std.Io, gpa: std.mem.Allocator, args: *std.process.Args.Iterator) !void {
    var open_it = true;
    while (args.next()) |arg| {
        if (std.mem.eql(u8, arg, "--no-open")) open_it = false;
    }
    const u = projector.pmns();
    const v = projector.ckm;
    var cols_u: [3][3]f64 = undefined;
    var cols_v: [3][3]f64 = undefined;
    for (0..3) |i| {
        cols_u[i] = projector.column(u, i);
        cols_v[i] = projector.column(v, i);
    }

    var json: std.Io.Writer.Allocating = .init(gpa);
    defer json.deinit();
    const w = &json.writer;
    try w.print("{{", .{});
    try writeVectors(w, "pmns_rows", u, false);
    try writeVectors(w, "pmns_columns", cols_u, false);
    try writeVectors(w, "ckm_rows", v, false);
    try writeVectors(w, "ckm_columns", cols_v, false);
    try w.print("\"source\":\"Mixing amplitudes |U| (PMNS) and |V| (CKM), PDG 2024, from ORIGIN.\"}}", .{});

    const html = try std.mem.replaceOwned(u8, gpa, app_template, "/*ORIGIN_DATA*/", json.written());
    defer gpa.free(html);

    std.debug.print(
        \\
        \\========================================
        \\          ORIGIN EXPLORER
        \\========================================
        \\
        \\
    , .{});
    try writeAndOpen(io, gpa, "app.html", html, open_it);
}

fn generationsReport() void {
    const g = generations;
    std.debug.print(
        \\
        \\========================================
        \\          MASS WITHIN AN ENTITY
        \\========================================
        \\
        \\sqrt(m_k) = mu (1 + A cos(delta + 2 pi k/3))
        \\  mu    identity scale (the (1,1,1) part)
        \\  A     how differentiated the copies are (A = sqrt 2 is Koide's Q = 2/3)
        \\  delta direction of differentiation
        \\
        \\  {s:<20} {s:>10} {s:>9} {s:>9} {s:>9}
        \\
    , .{ "ENTITY", "mu (MeV^.5)", "A", "delta", "Q" });
    const lep = g.fit(1776.93, g.m_e, g.m_mu);
    const fermions = [_]struct { name: []const u8, p: g.Params }{
        .{ .name = "charged leptons", .p = lep },
        .{ .name = "down quarks", .p = g.fit(particles.bottom.mass_kg / particles.mev_to_kg, particles.down.mass_kg / particles.mev_to_kg, particles.strange.mass_kg / particles.mev_to_kg) },
        .{ .name = "up quarks", .p = g.fit(particles.top.mass_kg / particles.mev_to_kg, particles.up.mass_kg / particles.mev_to_kg, particles.charm.mass_kg / particles.mev_to_kg) },
    };
    for (fermions) |f| {
        std.debug.print("  {s:<20} {d:>10.4} {d:>9.5} {d:>9.5} {d:>9.5}\n", .{ f.name, f.p.mu, f.p.a, f.p.delta, f.p.q });
    }
    std.debug.print("  (quark masses are scheme-dependent; quark rows are indicative)\n", .{});

    const t = g.koideTau(g.m_e, g.m_mu);
    std.debug.print(
        \\
        \\TAU MASS: Koide's prediction from the electron and muon alone
        \\  prediction (Q = 2/3 exactly)       {d:.4} MeV
        \\
        \\  {s:<20} {s:>12} {s:>9} {s:>9}
        \\
    , .{ t, "MEASUREMENT", "MeV", "ERROR", "PULL" });
    for (g.tau_measurements) |m| {
        std.debug.print("  {s:<20} {d:>12.3} {d:>9.3} {d:>8.2}s\n", .{ m.name, m.value, m.err, (m.value - t) / m.err });
    }

    // delta and its uncertainty from the tau mass (electron, muon errors negligible).
    const lo = g.fit(1776.93 - 0.09, g.m_e, g.m_mu).delta;
    const hi = g.fit(1776.93 + 0.09, g.m_e, g.m_mu).delta;
    const d_err = @abs(hi - lo) / 2;
    const r = g.ratiosFrom(2.0 / 9.0);
    std.debug.print(
        \\
        \\DIRECTION: Brannen's delta = 2/9 for charged leptons
        \\  measured delta = {d:.7} +- {d:.7}    2/9 = {d:.7}    pull {d:.2}s
        \\  With A = sqrt 2 and delta = 2/9 exactly, mass ratios are fixed:
        \\    m_mu / m_e  predicted {d:.3}   measured {d:.3}
        \\    m_tau / m_e predicted {d:.2}  measured {d:.2}
        \\
        \\  Caveat: 2/9 was noticed after the fact, among many simple fractions.
        \\
    , .{ lep.delta, d_err, 2.0 / 9.0, (lep.delta - 2.0 / 9.0) / d_err, r.mu_over_e, g.m_mu / g.m_e, r.tau_over_e, 1776.93 / g.m_e });
}

fn universalityReport() void {
    const r = universality.cmsRatio();
    std.debug.print(
        \\
        \\========================================
        \\          LEPTON UNIVERSALITY
        \\========================================
        \\
        \\Are electrons, muons and taus identical by force? Three tests:
        \\
        \\1. ORIGIN, CMS open data (peak position only)
        \\   Z peak: electrons 90.799 +- 0.080 GeV, muons 90.817 +- 0.037 GeV
        \\   difference -0.019 +- 0.088 GeV (0.2 sigma, statistical)
        \\   Event counts cannot be compared: the outreach files are subsets
        \\   capped at fixed event counts, with no published efficiencies.
        \\
        \\2. CMS, efficiency-corrected (arXiv:1107.4789, 2010 data, 36 pb^-1)
        \\   sigma x B(Z -> ee)     = {d:.3} +- {d:.3} (stat) +- {d:.3} (syst) nb
        \\   sigma x B(Z -> mumu)   = {d:.3} +- {d:.3} (stat) +- {d:.3} (syst) nb
        \\   acceptance: ee {d:.4}, mumu {d:.4};  ee selection efficiency {d:.1}%
        \\   ratio ee / mumu        = {d:.3} +- {d:.3} (exp)  +- {d:.3} (incl. theory)
        \\   (luminosity cancels; theory treated as uncorrelated, conservative)
        \\
        \\3. LEP, Z partial widths (PDG), the precision test
        \\   Gamma(ee)     = {d:.2} +- {d:.2} MeV
        \\   Gamma(mumu)   = {d:.2} +- {d:.2} MeV
        \\   Gamma(tautau) = {d:.2} +- {d:.2} MeV
        \\   Gamma(mumu) / Gamma(ee) = {d:.4} +- {d:.4}
        \\
        \\All three agree: the Z couples to electrons, muons and taus equally,
        \\to 0.3% at LEP. Identical by force, as the framework says.
        \\
    , .{
        universality.cms_ee.value,    universality.cms_ee.stat,    universality.cms_ee.syst,
        universality.cms_mumu.value,  universality.cms_mumu.stat,  universality.cms_mumu.syst,
        universality.cms_acceptance_ee, universality.cms_acceptance_mumu, universality.cms_efficiency_ee * 100,
        r.value, r.err_no_theory, r.err_all,
        universality.lep_ee[0], universality.lep_ee[1],
        universality.lep_mumu[0], universality.lep_mumu[1],
        universality.lep_tautau[0], universality.lep_tautau[1],
        universality.lep_mumu_over_ee[0], universality.lep_mumu_over_ee[1],
    });
}

fn majoranaReport() void {
    std.debug.print(
        \\
        \\========================================
        \\          MAJORANA TEST
        \\========================================
        \\
        \\Framework: neutrinos are a pole carrying no charge of any kind, so
        \\they are their own antiparticles (Majorana). Majorana neutrinos also
        \\force charge quantization (eps = 0, target 1; Babu-Mohapatra 1989).
        \\
        \\Signal: neutrinoless double-beta decay, at a rate set by the effective
        \\Majorana mass m_bb. Its range, scanning the two unknown phases:
        \\
        \\  {s:>10}   {s:>22}   {s:>22}
        \\
    , .{ "lightest", "normal ordering (meV)", "inverted ordering (meV)" });
    for ([_]f64{ 0, 0.001, 0.003, 0.005, 0.01, 0.03, 0.1 }) |l| {
        const n = majorana.band(l, .normal);
        const i = majorana.band(l, .inverted);
        std.debug.print("  {d:>7.3} eV   {d:>9.2} to {d:>9.2}   {d:>9.2} to {d:>9.2}\n", .{ l, n.min * 1e3, n.max * 1e3, i.min * 1e3, i.max * 1e3 });
    }
    std.debug.print("\nEXPERIMENTS (reach in m_bb; range = nuclear-model uncertainty)\n", .{});
    for (majorana.experiments) |e| {
        std.debug.print("  {s:<26} {d:>6.1} to {d:>6.1} meV   {s}\n", .{ e.name, e.lo * 1e3, e.hi * 1e3, e.status });
    }
    const io = majorana.band(0, .inverted);
    std.debug.print(
        \\
        \\  Inverted ordering never drops below {d:.1} meV: within reach of
        \\  LEGEND-1000 and nEXO for most nuclear models, just out of reach for the
        \\  most pessimistic ones (24 and 20.3 meV). Normal ordering can cancel to
        \\  zero for a lightest mass of a few meV, beyond any planned experiment.
        \\
        \\  A signal would confirm the framework's Majorana neutrinos (and eps = 0).
        \\  No signal refutes it only if the inverted ordering is established;
        \\  in normal ordering, Majorana neutrinos can still hide.
        \\
    , .{io.min * 1e3});
}

fn chargeReport() void {
    std.debug.print(
        \\
        \\========================================
        \\          NEUTRINO CHARGE TEST
        \\========================================
        \\
        \\With right-handed neutrinos, anomaly cancellation leaves one free
        \\shift of all electric charges along B - L:  Q = Q_SM + eps (B - L).
        \\
        \\  Standard Model + right-handed neutrinos:  eps free (must be measured)
        \\  Selection framework:                       eps = 0 exactly
        \\     (neutrinos select only the weak force, so carry no charge)
        \\
        \\CHARGES AS A FUNCTION OF eps (checked by ORIGIN's tests)
        \\  neutrino         -eps
        \\  electron         -1 - eps
        \\  up quark         2/3 + eps/3
        \\  down quark      -1/3 + eps/3
        \\  proton           1 + eps
        \\  neutron          eps
        \\  hydrogen atom    0 for every eps
        \\  one generation   0 for every eps
        \\
        \\MEASUREMENTS CONVERTED TO eps (units of e)
        \\
        \\  {s:<34} {s:>12} {s:>11} {s:>8}
        \\
    , .{ "MEASUREMENT", "eps", "1 sigma", "PULL"});
    for (charge.bounds) |b| {
        if (!b.constrains) {
            std.debug.print("  {s:<34} {s:>12} {s:>11} {s:>8}\n", .{ b.name, "no limit", "-", "-" });
            continue;
        }
        std.debug.print("  {s:<34} {e:>12.2} {e:>11.2} {d:>7.2}s\n", .{ b.name, b.central, b.err, (b.central - 0) / b.err });
    }
    std.debug.print("\nSources:\n", .{});
    for (charge.bounds) |b| std.debug.print("  {s}: {s}\n", .{ b.name, b.source });
    std.debug.print(
        \\
        \\The framework's eps = 0 is consistent with every measurement. The best
        \\test is the neutron's charge: |eps| below about 2e-21 e (2 sigma).
        \\Matter neutrality (hydrogen) cannot test this shift at all.
        \\Limitation: the minimal Standard Model (no right-handed neutrinos)
        \\already forces eps = 0, so this separates the framework only from
        \\the extended Standard Model.
        \\
    , .{});
}

fn weakReport(io: std.Io, gpa: std.mem.Allocator, args: *std.process.Args.Iterator) !void {
    var open_it = true;
    while (args.next()) |arg| {
        if (std.mem.eql(u8, arg, "--no-open")) open_it = false;
    }
    const sol = weak.solve(1.0 / 3.0);
    std.debug.print(
        \\
        \\========================================
        \\          WEAK MIXING ANGLE TEST
        \\========================================
        \\
        \\Charged-lepton interaction vector (EM, weak) depends on one free
        \\Standard Model parameter, s = sin^2(theta_W):
        \\  weak / EM = (1/4 - s + 2 s^2) / (s (1 - s))
        \\
        \\Rule tested: charged leptons carry 2/3 on their dominant axis and
        \\1/3 projected (mirroring Koide's 2/3).
        \\
        \\  Rule fixes sin^2(theta_W) = {d:.6}
        \\
        \\  {s:<28} {s:>9} {s:>9} {s:>9}
        \\
    , .{ sol, "MEASURED DEFINITION", "VALUE", "ERROR", "PULL" });
    for (weak.measured) |m| {
        std.debug.print("  {s:<28} {d:>9.5} {d:>9.5} {d:>8.1}s\n", .{ m.name, m.value, m.err, (sol - m.value) / m.err });
    }
    std.debug.print(
        \\
        \\  Pull = (rule - measured) / error. Within about 2 sigma is consistent.
        \\  The rule matches only the MS-bar definition at the Z mass, and the
        \\  angle changes with energy, so it holds at one scale only. Treat as a
        \\  candidate, chosen after seeing the data.
        \\
        \\
    , .{});
    const svg = try weak_svg.render(gpa);
    defer gpa.free(svg);
    try writeAndOpen(io, gpa, "weak-angle.svg", svg, open_it);
}

fn badVector(text: []const u8) void {
    std.debug.print("\nNot a number: {s}. Usage: origin project [a b c]\n", .{text});
}

fn koideFamily(label: []const u8, a: particles.Particle, b: particles.Particle, c: particles.Particle) void {
    const q = koide.ratio(a.mass_kg, b.mass_kg, c.mass_kg);
    const d = koide.organization(q);
    std.debug.print("  {s:<18} {d:>8.5} {d:>8.3} {d:>8.3} {d:>9.3}\n", .{
        label, q, d, koide.equilibrium(d), koide.angleDegrees(a.mass_kg, b.mass_kg, c.mass_kg),
    });
}

fn neutrinoRow(n: [3]f64, lightest: f64) void {
    const q = koide.ratio(n[0], n[1], n[2]);
    const d = koide.organization(q);
    std.debug.print("  {d:<8.3} {d:<9.5} {d:<9.5} {d:<9.5} {d:>8.4} {d:>7.3} {d:>7.3}\n", .{ lightest, n[0], n[1], n[2], q, d, koide.equilibrium(d) });
}

const Triplet = struct {
    names: [3][]const u8,
    sign: [3]f64,
    q: f64,

    fn distance(self: Triplet) f64 {
        return @abs(self.q - 2.0 / 3.0);
    }

    fn closer(_: void, a: Triplet, b: Triplet) bool {
        return a.distance() < b.distance();
    }
};

fn koideReport() void {
    std.debug.print(
        \\
        \\========================================
        \\          KOIDE ANALYSIS
        \\========================================
        \\
        \\Q = (m1+m2+m3) / (sqrt m1 + sqrt m2 + sqrt m3)^2, from 1/3 (equal) to 1.
        \\D = (Q - 1/3) / (2/3)   organizational coordinate, 0 identity .. 1 differentiation
        \\Omega = 4 D (1 - D)     equilibrium, 1 at D = 1/2 (Q = 2/3, a 45 degree angle)
        \\
        \\FERMION FAMILIES (PDG 2024)
        \\
        \\  {s:<18} {s:>8} {s:>8} {s:>8} {s:>9}
        \\
    , .{ "FAMILY", "Q", "D", "OMEGA", "ANGLE" });

    koideFamily("Charged leptons", particles.electron, particles.muon, particles.tau);
    koideFamily("Down-type quarks", particles.down, particles.strange, particles.bottom);
    koideFamily("Up-type quarks", particles.up, particles.charm, particles.top);

    // Quarks are confined, so also treat them as one bound entity: merge
    // each generation's up and down partner (u+d, c+s, t+b).
    const g1 = particles.up.mass_kg + particles.down.mass_kg;
    const g2 = particles.charm.mass_kg + particles.strange.mass_kg;
    const g3 = particles.top.mass_kg + particles.bottom.mass_kg;
    const qq = koide.ratio(g1, g2, g3);
    const dq = koide.organization(qq);
    std.debug.print("  {s:<18} {d:>8.5} {d:>8.3} {d:>8.3} {d:>9.3}   (u+d, c+s, t+b)\n", .{
        "Quarks, bound", qq, dq, koide.equilibrium(dq), koide.angleDegrees(g1, g2, g3),
    });

    std.debug.print(
        \\
        \\NEUTRINOS: absolute masses unknown, so Q depends on the lightest mass.
        \\NuFIT 6.0 splittings: dm21^2 = {e:.3} eV^2, |dm31^2| = {e:.3} eV^2
        \\
        \\Normal ordering (m1 lightest)
        \\  {s:<8} {s:<9} {s:<9} {s:<9} {s:>8} {s:>7} {s:>7}
        \\
    , .{ koide.nu_dm21_sq, koide.nu_dm31_sq, "m1 eV", "m1", "m2", "m3", "Q", "D", "OMEGA" });
    const scan = [_]f64{ 0.0, 0.001, 0.003, 0.01, 0.03, 0.1 };
    for (scan) |m| neutrinoRow(koide.neutrinoMasses(m), m);
    std.debug.print("\nInverted ordering (m3 lightest)\n  {s:<8} {s:<9} {s:<9} {s:<9} {s:>8} {s:>7} {s:>7}\n", .{ "m3 eV", "m1", "m2", "m3", "Q", "D", "OMEGA" });
    for (scan) |m| neutrinoRow(koide.neutrinoMassesInverted(m), m);
    std.debug.print(
        \\
        \\  Neutrino Q is at most 0.585 (normal) or 0.500 (inverted) and falls toward
        \\  1/3 as the lightest mass grows. Its place on the D axis is not yet measured.
        \\
    , .{});

    // Every triplet of the nine charged fermions, with all-positive roots or
    // one negative root (the signed-root extension).
    const fermions = [_]particles.Particle{
        particles.electron, particles.muon,    particles.tau,
        particles.up,       particles.charm,   particles.top,
        particles.down,     particles.strange, particles.bottom,
    };
    var triplets: [84 * 4]Triplet = undefined;
    var n: usize = 0;
    for (0..fermions.len) |i| for (i + 1..fermions.len) |j| for (j + 1..fermions.len) |k| {
        const m = [3]f64{ fermions[i].mass_kg, fermions[j].mass_kg, fermions[k].mass_kg };
        const signs = [_][3]f64{ .{ 1, 1, 1 }, .{ -1, 1, 1 }, .{ 1, -1, 1 }, .{ 1, 1, -1 } };
        for (signs) |sign| {
            triplets[n] = .{ .names = .{ fermions[i].symbol, fermions[j].symbol, fermions[k].symbol }, .sign = sign, .q = koide.signedRatio(m, sign) };
            n += 1;
        }
    };
    std.mem.sort(Triplet, &triplets, {}, Triplet.closer);

    var near: usize = 0;
    for (triplets) |t| {
        if (t.distance() < 0.01) near += 1;
    }

    std.debug.print(
        \\
        \\TRIPLETS CLOSEST TO Q = 2/3 ({d} triplets of 9 charged fermions, a minus sign marks a negative root)
        \\
        \\  {s:<20} {s:>9} {s:>10} {s:>7}
        \\
    , .{ triplets.len, "TRIPLET", "Q", "Q - 2/3", "D" });
    for (triplets[0..12]) |t| {
        var label_buf: [40]u8 = undefined;
        const label = std.fmt.bufPrint(&label_buf, "{s}{s} {s}{s} {s}{s}", .{
            if (t.sign[0] < 0) "-" else "", t.names[0],
            if (t.sign[1] < 0) "-" else "", t.names[1],
            if (t.sign[2] < 0) "-" else "", t.names[2],
        }) catch "?";
        std.debug.print("  {s:<20} {d:>9.5} {e:>10.2} {d:>7.3}\n", .{ label, t.q, t.q - 2.0 / 3.0, koide.organization(t.q) });
    }

    std.debug.print(
        \\
        \\  {d} of {d} triplets fall within 0.01 of 2/3, so near-2/3 values occur by chance.
        \\  The charged leptons stand out by precision ({e:.1} from 2/3), not by being near it.
        \\
        \\NOTE: quark masses are scheme-dependent (MS-bar vs pole); treat quark Q as indicative.
        \\
    , .{ near, triplets.len, @abs(koide.ratio(particles.electron.mass_kg, particles.muon.mass_kg, particles.tau.mass_kg) - 2.0 / 3.0) });
}

fn fail(err: anyerror) void {
    switch (err) {
        error.FileNotFound => std.debug.print("\nError: file not found. Run origin from the origin/ project folder.\n", .{}),
        error.DatasetMissing => std.debug.print("\nError: dataset not downloaded. Run scripts/fetch.sh\n", .{}),
        error.DatasetCorrupt => std.debug.print("\nError: dataset failed verification. Delete it from data/raw/ and re-run scripts/fetch.sh\n", .{}),
        else => std.debug.print("\nError: {s}\n", .{@errorName(err)}),
    }
}

var engine_grid: engine.Grid = undefined;

fn engineReport(args: anytype) void {
    const ticks = std.fmt.parseInt(i64, args.next() orelse "2000", 10) catch 2000;
    const seed = std.fmt.parseInt(u64, args.next() orelse "20261110", 10) catch 20261110;

    std.debug.print("\n--- STEP 1: one pixel, one beta decay ---\n", .{});
    for ([_]u3{ 0b001, 0b010, 0b100 }) |pat| {
        var p = engine.Pixel{ .pattern = pat };
        const e = engine.betaDecay(&p).?;
        std.debug.print(
            "  {b:0>3} -> {b:0>3}  quark flash (cell {d})  q: {d}/3 -> {d}/3 + e {d}/3 + nu {d}/3  {s}\n",
            .{ e.before, e.after, e.flipped_cell, e.quark_q[0], e.quark_q[1], e.electron_q, e.neutrino_q, if (e.balanced()) "BALANCED" else "FAIL" },
        );
    }

    std.debug.print("\n--- STEP 2: two pixels, flash rule ---\n", .{});
    var a = engine.Pixel{ .pattern = 0b101 };
    var b = engine.Pixel{ .pattern = 0b011 };
    var t: i64 = 0;
    while (t < 6) : (t += 1) {
        const src = if (@mod(t, 2) == 0) &a else &b;
        const dst = if (@mod(t, 2) == 0) &b else &a;
        dst.receive(src.pattern);
        std.debug.print("  t={d} {s} shows {b:0>3} -> {s} reinforce {any} conserved {any}", .{ t, if (src == &a) "A" else "B", src.pattern, if (dst == &a) "A" else "B", dst.reinforce, dst.conserved });
        if (dst.ready()) {
            const nu = dst.flash(t);
            std.debug.print("  FLASH -> {b:0>3}, neutrino carries {d}", .{ dst.pattern, nu });
        }
        std.debug.print("\n", .{});
    }

    std.debug.print("\n--- STEP 3: {d}x{d} torus, {d} ticks, seed {d} ---\n", .{ engine.side, engine.side, ticks, seed });
    engine_grid = engine.Grid.init(seed);
    std.debug.print("  tick   flashes  neutrino  agreement\n", .{});
    var total: u64 = 0;
    var last_active: i64 = -1;
    t = 0;
    while (t < ticks) : (t += 1) {
        const st = engine_grid.tick(t, if (t == 0) @as(?usize, engine.n / 2) else null);
        total += st.flashes;
        if (st.flashes > 0) last_active = t;
        if (t < 10 or @mod(t, @max(1, @divTrunc(ticks, 20))) == 0)
            std.debug.print("  {d:>5}  {d:>7}  {d:>8}  {d:.4}\n", .{ @as(u64, @intCast(t)), st.flashes, st.neutrino, st.agreement });
    }
    std.debug.print("  total flashes {d}; last active tick {d}\n", .{ total, last_active });

    std.debug.print("\n  Constant-hazard test (section 5): h(k) = P(flash at gap k | no flash before k)\n", .{});
    var remaining: u64 = 0;
    for (engine_grid.intervals) |c| remaining += c;
    if (remaining == 0) {
        std.debug.print("  no repeat flashes: nothing to test\n", .{});
        return;
    }
    var k: usize = 1;
    while (k < 16) : (k += 1) {
        const c = engine_grid.intervals[k];
        if (remaining == 0) break;
        std.debug.print("  gap {d:>2}: {d:>8}  h = {d:.3}\n", .{ k, c, @as(f64, @floatFromInt(c)) / @as(f64, @floatFromInt(remaining)) });
        remaining -= c;
    }
}

fn fmtR(r: ?f64, buf: []u8) []const u8 {
    if (r) |v| return std.fmt.bufPrint(buf, "{d:>6.2}", .{v}) catch "?";
    return "   n/a";
}

fn clocksReport(args: anytype) void {
    const seed = std.fmt.parseInt(u64, args.next() orelse "20261110", 10) catch 20261110;
    std.debug.print(
        \\
        \\--- REGION CLOCKS (section 11) ---
        \\{d} regions of {d}x{d}. Per window: mean coherence, mean flashes per region per tick
        \\(raw, and merged = coherent co-flashing group counts as one tick), and the
        \\correlation r across regions between coherence and clock rate.
        \\Section 11 predicts r < 0 (coherent regions run slow). seed {d}
        \\
        \\
    , .{ clocks.regions, clocks.block, clocks.block, seed });
    const windows = [_][2]i64{ .{ 0, 25 }, .{ 25, 100 }, .{ 100, 400 } };
    for ([_]engine.Start{ .random, .{ .core = 20 } }) |start| {
        for ([_]engine.Update{ .sync, .sweep }) |upd| {
            for ([_]engine.Display{ .fill_empty, .hold, .one_cell, .flip_all }) |disp| {
                engine_grid = engine.Grid.initWith(.{ .display = disp, .update = upd, .start = start, .seed = seed });
                std.debug.print("{s:<6} {s:<5} {s:<10}", .{ if (start == .random) "random" else "core20", @tagName(upd), @tagName(disp) });
                var t: i64 = 0;
                for (windows) |win| {
                    var w: clocks.Window = .{};
                    while (t < win[1]) : (t += 1) {
                        _ = engine_grid.tick(t, if (t == 0) @as(?usize, engine.n / 2) else null);
                        w.record(&engine_grid);
                    }
                    const s = clocks.summarize(&w);
                    var b1: [16]u8 = undefined;
                    var b2: [16]u8 = undefined;
                    std.debug.print(" | t{d}-{d}: coh {d:.2} raw {d:>5.1} mrg {d:>5.1} r {s}/{s}", .{ win[0], win[1], s.mean_coherence, s.mean_raw, s.mean_merged, fmtR(s.r_raw, &b1), fmtR(s.r_merged, &b2) });
                }
                std.debug.print("\n", .{});
            }
        }
    }
    std.debug.print("\n  r shown as raw/merged. n/a = no spread (all regions identical or silent).\n", .{});
}

var lattice: grid3.Grid3 = undefined;

fn lattice3Report(args: anytype) void {
    const disp = std.meta.stringToEnum(engine.Display, args.next() orelse "hold") orelse .hold;
    const upd = std.meta.stringToEnum(engine.Update, args.next() orelse "sync") orelse .sync;
    const core = std.fmt.parseInt(u32, args.next() orelse "8", 10) catch 8;
    const ticks = std.fmt.parseInt(i64, args.next() orelse "1500", 10) catch 1500;
    const gravity = std.mem.eql(u8, args.next() orelse "off", "gravity");
    const from = @divTrunc(ticks * 2, 3);
    std.debug.print(
        \\
        \\--- 3D LATTICE {d}^3, 6 neighbors ---
        \\display {s}, update {s}, core sphere radius {d}, {d} ticks, averages over ticks {d}-{d}
        \\carrier: released neutrino units, one hop per tick, lost at box edge, feedback {s}
        \\
        \\  dist   pixels  flash rate  agreement  carrier      carrier*dist
        \\
    , .{ grid3.side, @tagName(disp), @tagName(upd), core, ticks, from, ticks, if (gravity) "ON (rule 6: 3 units -> +1 reinforce per cell)" else "off" });
    lattice.init(.{ .display = disp, .update = upd, .start = if (core == 0) .random else .{ .core = core } });
    lattice.gravity = gravity;
    const bins = grid3.side / 2;
    var rate: [bins]f64 = @splat(0);
    var car: [bins]f64 = @splat(0);
    var cnt: [bins]f64 = @splat(0);
    var agr: [bins]f64 = @splat(0);
    for (0..grid3.n) |i| {
        const b: usize = @intFromFloat(@floor(grid3.radius(i)));
        if (b < bins) cnt[b] += 1;
    }
    var t: i64 = 0;
    var total: u64 = 0;
    while (t < ticks) : (t += 1) {
        total += lattice.tick(t, if (t == 0) @as(?usize, grid3.index(grid3.side / 2, grid3.side / 2, grid3.side / 2)) else null);
        if (t < from) continue;
        for (0..grid3.n) |i| {
            const b: usize = @intFromFloat(@floor(grid3.radius(i)));
            if (b >= bins) continue;
            if (lattice.fired[i]) rate[b] += 1;
            car[b] += lattice.carrier[i];
            agr[b] += lattice.agreement(i);
        }
    }
    const w: f64 = @floatFromInt(ticks - from);
    // log-log slope of carrier vs distance, outside the core and away from the edge
    var sx: f64 = 0;
    var sy: f64 = 0;
    var sxx: f64 = 0;
    var sxy: f64 = 0;
    var k: f64 = 0;
    for (1..bins) |b| {
        const r = rate[b] / (cnt[b] * w);
        const c = car[b] / (cnt[b] * w);
        const d: f64 = @as(f64, @floatFromInt(b)) + 0.5;
        std.debug.print("  {d:>4}  {d:>7}  {d:>10.3}  {d:>9.3}  {e:>11.3}  {e:>11.3}\n", .{ b, @as(u64, @intFromFloat(cnt[b])), r, agr[b] / (cnt[b] * w), c, c * d });
        if (b > core + 2 and b < bins - 4 and c > 0) {
            sx += @log(d);
            sy += @log(c);
            sxx += @log(d) * @log(d);
            sxy += @log(d) * @log(c);
            k += 1;
        }
    }
    std.debug.print("  total flashes {d}\n", .{total});
    if (k > 2) {
        const slope = (k * sxy - sx * sy) / (k * sxx - sx * sx);
        std.debug.print("  carrier falloff exponent outside core: {d:.2}  (1/distance = -1.00)\n", .{slope});
    }
}

var lep_grid: lepton.Lepton = undefined;

fn leptonReport(args: anytype) void {
    const core = std.fmt.parseInt(u32, args.next() orelse "0", 10) catch 0;
    const ticks = std.fmt.parseInt(i64, args.next() orelse "1500", 10) catch 1500;
    const mode_s = args.next() orelse "v1";
    const signed = std.mem.eql(u8, mode_s, "signed");
    const turing = std.mem.eql(u8, mode_s, "turing");
    std.debug.print(
        \\
        \\--- LEPTON MODE {s} 48^3 (rule choices 7-9) ---
        \\cells = e, mu, tau. Carrier: 3 channels, wrapped edges, absorbed per whole unit as the flash rule.
        \\core {d}, {d} ticks, display one_cell, sync
        \\
        \\  tick  flashing   agree   carrier     memory    e      mu     tau   (fraction filled)
        \\
    , .{ if (turing) "turing (rule 11)" else if (signed) "signed (rule 10)" else "v1 (rule 9)", core, ticks });
    lep_grid.init(20261110, core);
    lep_grid.signed = signed;
    lep_grid.turing = turing;
    const c = grid3.index(grid3.side / 2, grid3.side / 2, grid3.side / 2);
    var t: i64 = 0;
    const bins = grid3.side / 2;
    var rate: [bins]f64 = @splat(0);
    var agr: [bins]f64 = @splat(0);
    var cnt: [bins]f64 = @splat(0);
    var w: f64 = 0;
    while (t < ticks) : (t += 1) {
        const f = lep_grid.tick(t, if (t == 0) c else null);
        const every = @max(1, @divTrunc(ticks, 15));
        if (@mod(t, every) == 0 or t == ticks - 1) {
            var a: f64 = 0;
            var mem: u64 = 0;
            var gen: [3]f64 = .{ 0, 0, 0 };
            for (0..lepton.n) |i| {
                a += lep_grid.agreement(i);
                mem += lep_grid.px[i].memoryTotal();
                for (0..3) |k| {
                    if (lep_grid.px[i].pattern & (@as(u3, 1) << @intCast(k)) != 0) gen[k] += 1;
                }
            }
            const nf: f64 = lepton.n;
            std.debug.print("  {d:>5}  {d:>7.4}  {d:>6.4}  {e:>9.3}  {d:>9}  {d:.3}  {d:.3}  {d:.3}\n", .{ t, @as(f64, @floatFromInt(f)) / nf, a / nf, lep_grid.carrierTotal(), mem, gen[0] / nf, gen[1] / nf, gen[2] / nf });
        }
        if (t >= @divTrunc(ticks * 2, 3)) {
            w += 1;
            for (0..lepton.n) |i| {
                const b: usize = @intFromFloat(@floor(grid3.radius(i)));
                if (b >= bins) continue;
                cnt[b] += 1;
                if (lep_grid.fired[i]) rate[b] += 1;
                agr[b] += lep_grid.agreement(i);
            }
        }
    }
    std.debug.print("\n  profile, last third:  dist  flash  agree\n", .{});
    for (1..bins) |b| std.debug.print("                        {d:>4}  {d:.3}  {d:.3}\n", .{ b, rate[b] / cnt[b], agr[b] / cnt[b] });
}

var control_grid: record.Control = undefined;

fn recordRun(io: std.Io, gpa: std.mem.Allocator, args: anytype) !void {
    var mode: []const u8 = "lattice";
    var disp_s: []const u8 = "one_cell";
    var update: []const u8 = "sync";
    var core: u32 = 0;
    var ticks: i64 = 1500;
    var every: i64 = 10;
    var gravity = false;
    var seed: u64 = 20261110;
    var p: f64 = 0.2;
    while (args.next()) |a| {
        const eq = std.mem.indexOfScalar(u8, a, '=') orelse continue;
        const k = a[0..eq];
        const v = a[eq + 1 ..];
        if (std.mem.eql(u8, k, "mode")) mode = v
        else if (std.mem.eql(u8, k, "display")) disp_s = v
        else if (std.mem.eql(u8, k, "update")) update = v
        else if (std.mem.eql(u8, k, "core")) core = try std.fmt.parseInt(u32, v, 10)
        else if (std.mem.eql(u8, k, "ticks")) ticks = try std.fmt.parseInt(i64, v, 10)
        else if (std.mem.eql(u8, k, "every")) every = @max(1, try std.fmt.parseInt(i64, v, 10))
        else if (std.mem.eql(u8, k, "gravity")) gravity = std.mem.eql(u8, v, "on")
        else if (std.mem.eql(u8, k, "seed")) seed = try std.fmt.parseInt(u64, v, 10)
        else if (std.mem.eql(u8, k, "p")) p = try std.fmt.parseFloat(f64, v);
    }
    const is_lattice = std.mem.eql(u8, mode, "lattice");
    if (!is_lattice) {
        disp_s = "one_cell";
        update = "sync";
        gravity = false;
    }
    if (std.mem.eql(u8, mode, "control")) {
        const cname = try std.fmt.allocPrint(gpa, "control_p{d}_t{d}_s{d}", .{ p, ticks, seed });
        defer gpa.free(cname);
        const cmeta: record.Meta = .{ .name = cname, .mode = "control", .display = "none", .update = "none", .core = 0, .gravity = false, .seed = seed, .ticks = ticks, .every = every, .rules = "CONTROL: fixed chance p per pixel per tick, not the engine" };
        control_grid.init(seed, p);
        const cdir = try record.run(io, gpa, &control_grid, cmeta, "results/runs");
        defer gpa.free(cdir);
        std.debug.print("wrote {s}/\n", .{cdir});
        return;
    }
    const name = if (is_lattice)
        try std.fmt.allocPrint(gpa, "lattice_{s}_{s}_core{d}_{s}_t{d}_s{d}", .{ disp_s, update, core, if (gravity) "grav" else "nograv", ticks, seed })
    else
        try std.fmt.allocPrint(gpa, "{s}_core{d}_t{d}_s{d}", .{ mode, core, ticks, seed });
    defer gpa.free(name);
    const rules = if (is_lattice)
        (if (gravity) "1-5 + 6 (gravity: 3 carrier units -> +1 reinforce per cell); carrier lost at box edge" else "1-5; carrier lost at box edge, no feedback")
    else if (std.mem.eql(u8, mode, "v1")) "1-4, 7, 8, 9 (carrier always 'electron')"
    else if (std.mem.eql(u8, mode, "signed")) "1-4, 7, 8, 10 (signed carrier)"
    else if (std.mem.eql(u8, mode, "turing")) "1-4, 7, 8, 11 (carrier cancels memory)"
    else return error.UnknownMode;
    const meta: record.Meta = .{ .name = name, .mode = mode, .display = disp_s, .update = update, .core = core, .gravity = gravity, .seed = seed, .ticks = ticks, .every = every, .rules = rules };
    const start: engine.Start = if (core == 0) .random else .{ .core = core };
    const dir = if (is_lattice) blk: {
        lattice.init(.{
            .display = std.meta.stringToEnum(engine.Display, disp_s) orelse return error.UnknownDisplay,
            .update = std.meta.stringToEnum(engine.Update, update) orelse return error.UnknownUpdate,
            .start = start,
            .seed = seed,
        });
        lattice.gravity = gravity;
        break :blk try record.run(io, gpa, &lattice, meta, "results/runs");
    } else blk: {
        lep_grid.init(seed, core);
        lep_grid.signed = std.mem.eql(u8, mode, "signed");
        lep_grid.turing = std.mem.eql(u8, mode, "turing");
        break :blk try record.run(io, gpa, &lep_grid, meta, "results/runs");
    };
    defer gpa.free(dir);
    std.debug.print("wrote {s}/ (meta.json series.csv shells.csv gaps.csv slice.csv)\n", .{dir});
}

var photo_sim: photo.Photo = undefined;

fn photoReport(args: anytype) void {
    const w = std.meta.stringToEnum(photo.Weight, args.next() orelse "all7") orelse .all7;
    const ticks = std.fmt.parseInt(i64, args.next() orelse "1500", 10) catch 1500;
    const deliver = std.meta.stringToEnum(photo.Deliver, args.next() orelse "none") orelse .none;
    photo_sim.init(w, 20261110);
    photo_sim.deliver = deliver;
    var t: i64 = 0;
    var flashes: u64 = 0;
    while (t < ticks) : (t += 1) flashes += photo_sim.tick(t);
    const P = &photo_sim;
    std.debug.print(
        \\
        \\--- PHOTOGRAPH MODE (rules 12-14) ---
        \\48^3, one_cell, sweep, random start, no core, no gravity; {d} ticks; neutrino weighting {s}; delivery {s} (rules 15-16)
        \\total flash events {d}
        \\
        \\QUARK FLASH (change)
        \\
    , .{ ticks, @tagName(w), @tagName(deliver), flashes });
    const ev: f64 = @floatFromInt(@max(P.emitted, 1));
    for (0..3) |k| std.debug.print("  position {d}: empty->filled {d:>10}   filled->empty {d:>10}\n", .{ k + 1, P.flips[k][0], P.flips[k][1] });
    std.debug.print("  no flip {d} ({d:.1}%)\n  filled-count change per event: -1 {d:.1}%   0 {d:.1}%   +1 {d:.1}%\n", .{
        P.no_flip, 100 * @as(f64, @floatFromInt(P.no_flip)) / ev,
        100 * @as(f64, @floatFromInt(P.charge_steps[0])) / ev, 100 * @as(f64, @floatFromInt(P.charge_steps[1])) / ev, 100 * @as(f64, @floatFromInt(P.charge_steps[2])) / ev,
    });
    std.debug.print("\nELECTRON FLASH (display): realized photographs\n", .{});
    for (0..8) |q| std.debug.print("  {b:0>3}  {d:>5.2}%\n", .{ q, 100 * @as(f64, @floatFromInt(P.realized[q])) / ev });
    std.debug.print("  mean D of displayed pattern (000 excluded) {d:.4}\n", .{P.elec_d_sum / @as(f64, @floatFromInt(@max(P.elec_n, 1)))});
    std.debug.print("\nNEUTRINO FLASH (conserve): unrealized possibility\n", .{});
    std.debug.print("  emitted D: mean {d:.4}  max {d:.4}\n", .{ P.emitted_d_sum / ev, P.emitted_d_max });
    const tt = P.totals[0] + P.totals[1] + P.totals[2];
    std.debug.print("  channel totals as shares: {d:.4} {d:.4} {d:.4}  (identity = 0.3333 each)\n", .{ P.totals[0] / tt, P.totals[1] / tt, P.totals[2] / tt });
    var dmax: f64 = 0;
    var dsum: f64 = 0;
    var hist: [6]u64 = @splat(0);
    for (P.field) |v| {
        const d = photo.dOf(v);
        dmax = @max(dmax, d);
        dsum += d;
        hist[@min(5, @as(usize, @intFromFloat(d / 0.02)))] += 1;
    }
    std.debug.print("  field D at sites: mean {d:.5}  max {d:.5}\n  sites by D: <0.02 {d}  0.02-0.04 {d}  0.04-0.06 {d}  0.06-0.08 {d}  0.08-0.10 {d}  >=0.10 {d}\n", .{ dsum / @as(f64, photo.n), dmax, hist[0], hist[1], hist[2], hist[3], hist[4], hist[5] });
    if (deliver != .none) {
        var rs: f64 = 0;
        var rm: f64 = 0;
        var rn: f64 = 0;
        for (P.recv) |v| {
            if (v[0] + v[1] + v[2] == 0) continue;
            const d = photo.dOf(v);
            rs += d;
            rm = @max(rm, d);
            rn += 1;
        }
        std.debug.print("  received neutrino D per pixel: mean {d:.4}  max {d:.4}\n", .{ rs / @max(rn, 1), rm });
    }
    std.debug.print("\nBOOKKEEPING: events where display + unrealized != whole: {d}\n", .{P.whole_fail});
    std.debug.print("MEASURED (PMNS columns, D): nu1 0.083  nu2 0.001  nu3 0.129\n", .{});
}

// ------------------------------------------------------------ reactor

const ReactorArgs = struct {
    sub: []const u8 = "core",
    geom: diffusion.Geometry = .cylinder,
    fuel_cm: f64 = 40,
    refl: ?reactor_mat.Material = reactor_mat.water,
    refl_cm: f64 = 20,
    rho: f64 = 0.1,
    t_end: f64 = 30,
    feedback: bool = true,
    rods: diffusion2d.RodPattern = .all,
    cell: ?f64 = null,
    height: f64 = 0,
    insertion: f64 = 1.0,
    boron: f64 = 0,
    file: ?[]const u8 = null,
    kv: f64 = 100,
    mirror: f64 = 5,
    b0: f64 = 1,
    tkev: f64 = 1,
    nu_khz: f64 = 50,
    run_us: f64 = 100,
    gap_kvmm: f64 = 10,
    rings: usize = 8,
    b_plate: f64 = 0.2,
    beta: f64 = 0.3,
    gas: f64 = 1e14,
    blanket_k: f64 = 0.7,
    plug_t: f64 = 0,
    ring_cm: f64 = 4,
    gate_t: f64 = 0,
    rf_kvm: f64 = 0,
    eplug_kv: f64 = 0,
    spincap: f64 = 0,
    civ_mi: f64 = 100,
    civ_steps: usize = 25000,
    civ_k: f64 = 1e-4,
    civ_desorb: f64 = -1,
    civ_pump: f64 = 1500,
    civ_speed: f64 = 0,
    fl_k: f64 = -1,
    fl_yield: f64 = 0,
    fl_back: f64 = 0,
    fl_steps: usize = 80000,
    fl_free: bool = false,
    fl_fine: bool = false,
    fl_dt: f64 = 0,
    fl_ppu: f64 = 0,
    shear_p: f64 = 1,
    still_frac: f64 = 0,
    plate_auto: bool = true,
    recycle: f64 = 0.5,
    barrier: f64 = 0,
    helix_amp: f64 = 0,
    helix_m: u32 = 1,
    helix_lambda: f64 = 1,
    helix_sign: f64 = 1,
    rf_res: f64 = 0.8,
    cells: usize = 0,
    cell_len: f64 = 1,
    cell_dip: f64 = 0.5,
    nu_sim_khz: f64 = 20,
    fuel_set: bool = false,
    open_it: bool = true,
};

fn parseReactorArgs(args: *std.process.Args.Iterator) !ReactorArgs {
    var ra = ReactorArgs{};
    var first = true;
    while (args.next()) |arg| {
        if (std.mem.eql(u8, arg, "--no-open")) {
            ra.open_it = false;
            continue;
        }
        const eq = std.mem.indexOfScalar(u8, arg, '=') orelse {
            if (first) ra.sub = arg else ra.file = arg;
            first = false;
            continue;
        };
        first = false;
        const k = arg[0..eq];
        const v = arg[eq + 1 ..];
        if (std.mem.eql(u8, k, "geom")) {
            ra.geom = diffusion.Geometry.parse(v) orelse return error.BadGeometry;
        } else if (std.mem.eql(u8, k, "fuel")) {
            ra.fuel_cm = try std.fmt.parseFloat(f64, v);
            ra.fuel_set = true;
        } else if (std.mem.eql(u8, k, "rods")) {
            ra.rods = diffusion2d.RodPattern.parse(v) orelse return error.UnknownRodPattern;
        } else if (std.mem.eql(u8, k, "cell")) {
            const c = try std.fmt.parseFloat(f64, v);
            if (c < 0.25) return error.BadValue;
            ra.cell = c;
        } else if (std.mem.eql(u8, k, "h")) {
            ra.height = try std.fmt.parseFloat(f64, v);
            if (ra.height < 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "ins")) {
            ra.insertion = try std.fmt.parseFloat(f64, v);
            if (ra.insertion < 0 or ra.insertion > 1) return error.BadValue;
        } else if (std.mem.eql(u8, k, "boron")) {
            ra.boron = try std.fmt.parseFloat(f64, v);
            if (ra.boron < 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "refl")) {
            ra.refl = if (std.ascii.eqlIgnoreCase(v, "none")) null else (reactor_mat.find(v) orelse return error.UnknownMaterial);
        } else if (std.mem.eql(u8, k, "rt")) {
            ra.refl_cm = try std.fmt.parseFloat(f64, v);
        } else if (std.mem.eql(u8, k, "rho")) {
            ra.rho = try std.fmt.parseFloat(f64, v);
        } else if (std.mem.eql(u8, k, "t")) {
            ra.t_end = try std.fmt.parseFloat(f64, v);
        } else if (std.mem.eql(u8, k, "kv")) {
            ra.kv = try std.fmt.parseFloat(f64, v);
        } else if (std.mem.eql(u8, k, "mirror")) {
            ra.mirror = try std.fmt.parseFloat(f64, v);
            if (ra.mirror < 1) return error.BadValue;
        } else if (std.mem.eql(u8, k, "b")) {
            ra.b0 = try std.fmt.parseFloat(f64, v);
            if (ra.b0 <= 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "tk")) {
            ra.tkev = try std.fmt.parseFloat(f64, v);
            if (ra.tkev <= 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "nu")) {
            ra.nu_khz = try std.fmt.parseFloat(f64, v);
            if (ra.nu_khz < 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "still")) {
            ra.still_frac = try std.fmt.parseFloat(f64, v);
            if (ra.still_frac < 0 or ra.still_frac > 0.5) return error.BadValue;
        } else if (std.mem.eql(u8, k, "plate")) {
            ra.plate_auto = std.mem.eql(u8, v, "auto");
        } else if (std.mem.eql(u8, k, "recycle")) {
            ra.recycle = try std.fmt.parseFloat(f64, v);
            if (ra.recycle < 0 or ra.recycle > 1) return error.BadValue;
        } else if (std.mem.eql(u8, k, "mi")) {
            ra.civ_mi = try std.fmt.parseFloat(f64, v);
            if (ra.civ_mi < 16) return error.BadValue;
        } else if (std.mem.eql(u8, k, "steps")) {
            ra.civ_steps = try std.fmt.parseInt(usize, v, 10);
        } else if (std.mem.eql(u8, k, "desorb")) {
            ra.civ_desorb = try std.fmt.parseFloat(f64, v);
            if (ra.civ_desorb < 0 or ra.civ_desorb > 1) return error.BadValue;
        } else if (std.mem.eql(u8, k, "expansion")) {
            ra.fl_k = try std.fmt.parseFloat(f64, v);
            if (ra.fl_k < 1) return error.BadValue;
        } else if (std.mem.eql(u8, k, "yield")) {
            ra.fl_yield = try std.fmt.parseFloat(f64, v);
            if (ra.fl_yield < 0 or ra.fl_yield > 5) return error.BadValue;
        } else if (std.mem.eql(u8, k, "backscatter")) {
            ra.fl_back = try std.fmt.parseFloat(f64, v);
            if (ra.fl_back < 0 or ra.fl_back >= 1) return error.BadValue;
        } else if (std.mem.eql(u8, k, "fldt")) {
            ra.fl_dt = try std.fmt.parseFloat(f64, v);
        } else if (std.mem.eql(u8, k, "flppu")) {
            ra.fl_ppu = try std.fmt.parseFloat(f64, v);
        } else if (std.mem.eql(u8, k, "fine")) {
            ra.fl_fine = std.mem.eql(u8, v, "on");
        } else if (std.mem.eql(u8, k, "freete")) {
            ra.fl_free = std.mem.eql(u8, v, "on");
        } else if (std.mem.eql(u8, k, "flsteps")) {
            ra.fl_steps = try std.fmt.parseInt(usize, v, 10);
        } else if (std.mem.eql(u8, k, "speed")) {
            ra.civ_speed = try std.fmt.parseFloat(f64, v);
        } else if (std.mem.eql(u8, k, "pump")) {
            ra.civ_pump = try std.fmt.parseFloat(f64, v);
            if (ra.civ_pump <= 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "kion")) {
            ra.civ_k = try std.fmt.parseFloat(f64, v);
        } else if (std.mem.eql(u8, k, "shear")) {
            ra.shear_p = try std.fmt.parseFloat(f64, v);
            if (ra.shear_p < 1 or ra.shear_p > 6) return error.BadValue;
        } else if (std.mem.eql(u8, k, "spincap")) {
            ra.spincap = try std.fmt.parseFloat(f64, v);
            if (ra.spincap < 0 or ra.spincap > 2) return error.BadValue;
        } else if (std.mem.eql(u8, k, "barrier")) {
            ra.barrier = try std.fmt.parseFloat(f64, v);
            if (ra.barrier < 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "eplug")) {
            ra.eplug_kv = try std.fmt.parseFloat(f64, v);
            if (ra.eplug_kv < 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "helix")) {
            ra.helix_amp = try std.fmt.parseFloat(f64, v);
            if (ra.helix_amp < 0 or ra.helix_amp > 1) return error.BadValue;
        } else if (std.mem.eql(u8, k, "hm")) {
            ra.helix_m = try std.fmt.parseInt(u32, v, 10);
            if (ra.helix_m < 1 or ra.helix_m > 3) return error.BadValue;
        } else if (std.mem.eql(u8, k, "hl")) {
            ra.helix_lambda = try std.fmt.parseFloat(f64, v);
            if (ra.helix_lambda < 0.1) return error.BadValue;
        } else if (std.mem.eql(u8, k, "hs")) {
            ra.helix_sign = if ((try std.fmt.parseFloat(f64, v)) < 0) -1 else 1;
        } else if (std.mem.eql(u8, k, "rf")) {
            ra.rf_kvm = try std.fmt.parseFloat(f64, v);
            if (ra.rf_kvm < 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "res")) {
            ra.rf_res = try std.fmt.parseFloat(f64, v);
            if (ra.rf_res <= 0.2 or ra.rf_res >= 1) return error.BadValue;
        } else if (std.mem.eql(u8, k, "gate")) {
            ra.gate_t = try std.fmt.parseFloat(f64, v);
            if (ra.gate_t < 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "cells")) {
            ra.cells = try std.fmt.parseInt(usize, v, 10);
            if (ra.cells > 20) return error.BadValue;
        } else if (std.mem.eql(u8, k, "cell")) {
            ra.cell_len = try std.fmt.parseFloat(f64, v);
            if (ra.cell_len < 0.1) return error.BadValue;
        } else if (std.mem.eql(u8, k, "dip")) {
            ra.cell_dip = try std.fmt.parseFloat(f64, v);
            if (ra.cell_dip <= 0 or ra.cell_dip > 1) return error.BadValue;
        } else if (std.mem.eql(u8, k, "simnu")) {
            ra.nu_sim_khz = try std.fmt.parseFloat(f64, v);
            if (ra.nu_sim_khz <= 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "plug")) {
            ra.plug_t = try std.fmt.parseFloat(f64, v);
            if (ra.plug_t < 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "ring")) {
            ra.ring_cm = try std.fmt.parseFloat(f64, v);
            if (ra.ring_cm < 1.5 or ra.ring_cm > 12) return error.BadValue;
        } else if (std.mem.eql(u8, k, "beta")) {
            ra.beta = try std.fmt.parseFloat(f64, v);
            if (ra.beta <= 0 or ra.beta >= 1) return error.BadValue;
        } else if (std.mem.eql(u8, k, "gas")) {
            ra.gas = try std.fmt.parseFloat(f64, v);
            if (ra.gas < 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "k")) {
            ra.blanket_k = try std.fmt.parseFloat(f64, v);
            if (ra.blanket_k < 0 or ra.blanket_k >= 0.98) return error.BadValue;
        } else if (std.mem.eql(u8, k, "fan")) {
            ra.b_plate = try std.fmt.parseFloat(f64, v);
            if (ra.b_plate <= 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "gap")) {
            ra.gap_kvmm = try std.fmt.parseFloat(f64, v);
            if (ra.gap_kvmm <= 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "rings")) {
            ra.rings = try std.fmt.parseInt(usize, v, 10);
            if (ra.rings < 2 or ra.rings > 64) return error.BadValue;
        } else if (std.mem.eql(u8, k, "us")) {
            ra.run_us = try std.fmt.parseFloat(f64, v);
            if (ra.run_us <= 0) return error.BadValue;
        } else if (std.mem.eql(u8, k, "feedback")) {
            ra.feedback = !std.mem.eql(u8, v, "off");
        } else return error.UnknownOption;
    }
    if (ra.fuel_cm <= 0 or ra.refl_cm < 0 or ra.t_end <= 0) return error.BadValue;
    return ra;
}

fn reactorBanner(title: []const u8) void {
    std.debug.print("\n========================================\n          {s}\n========================================\n\n", .{title});
}

fn reactorReport(io: std.Io, gpa: std.mem.Allocator, args: *std.process.Args.Iterator) !void {
    const ra = try parseReactorArgs(args);
    if (std.mem.eql(u8, ra.sub, "materials")) {
        reactorBanner("REACTOR MATERIALS");
        std.debug.print("Two-group homogenized constants (illustrative teaching values, 1/cm)\n\n", .{});
        std.debug.print("  {s:<9} {s:>6} {s:>6} {s:>8} {s:>8} {s:>8} {s:>8} {s:>7} {s:>8}\n", .{ "NAME", "D1", "D2", "Sa1", "Sa2", "S12", "nuSf2", "k_inf", "M^2 cm2" });
        for (reactor_mat.all) |m| {
            std.debug.print("  {s:<9} {d:>6.2} {d:>6.2} {d:>8.5} {d:>8.5} {d:>8.5} {d:>8.4} {d:>7.4} {d:>8.1}\n", .{ m.name, m.d1, m.d2, m.sa1, m.sa2, m.s12, m.nsf2, m.kInf(), m.migrationArea() });
        }
        std.debug.print("\n", .{});
        return;
    }
    if (std.mem.eql(u8, ra.sub, "kinetics")) return reactorKinetics(io, gpa, ra);
    if (std.mem.eql(u8, ra.sub, "spin")) return reactorSpin(io, gpa, ra);
    if (std.mem.eql(u8, ra.sub, "fan")) return reactorFan(io, gpa, ra);
    if (std.mem.eql(u8, ra.sub, "plant")) return reactorPlant(gpa, ra);
    if (std.mem.eql(u8, ra.sub, "civ")) return reactorCiv(gpa, ra);
    if (std.mem.eql(u8, ra.sub, "fieldline")) return reactorFieldline(gpa, ra);
    if (std.mem.eql(u8, ra.sub, "lattice")) return reactorLattice(io, gpa, ra);
    if (std.mem.eql(u8, ra.sub, "boron")) return reactorBoron(gpa, ra);
    if (std.mem.eql(u8, ra.sub, "design")) return reactorDesign(io, gpa, ra, false);
    if (std.mem.eql(u8, ra.sub, "optimize")) return reactorDesign(io, gpa, ra, true);

    var regions_buf: [2]diffusion.Region = undefined;
    regions_buf[0] = .{ .mat = reactor_mat.lwr_fuel, .thickness = ra.fuel_cm };
    var nreg: usize = 1;
    if (ra.refl) |m| if (ra.refl_cm > 0) {
        regions_buf[1] = .{ .mat = m, .thickness = ra.refl_cm };
        nreg = 2;
    };
    const regions = regions_buf[0..nreg];
    const size_word = if (ra.geom == .slab) "half-thickness" else "radius";
    const refl_name = if (nreg == 2) regions[1].mat.name else "none";

    if (std.mem.eql(u8, ra.sub, "critical")) {
        reactorBanner("CRITICAL SIZE SEARCH");
        const crit = try diffusion.criticalSize(gpa, ra.geom, regions, 1.0);
        regions[0].thickness = 1000;
        var bare = [_]diffusion.Region{.{ .mat = reactor_mat.lwr_fuel, .thickness = 1 }};
        const crit_bare = try diffusion.criticalSize(gpa, ra.geom, &bare, 1.0);
        std.debug.print("  geometry {s}, fuel lwr, reflector {s} ({d:.1} cm)\n\n", .{ @tagName(ra.geom), refl_name, if (nreg == 2) ra.refl_cm else 0 });
        std.debug.print("  critical {s}, reflected: {d:>7.2} cm\n", .{ size_word, crit });
        std.debug.print("  critical {s}, bare:      {d:>7.2} cm\n", .{ size_word, crit_bare });
        std.debug.print("  reflector savings:            {d:>7.2} cm\n\n", .{crit_bare - crit});
        std.debug.print("  A reflector returns leaking neutrons, so less fuel is needed.\n\n", .{});
        return;
    }

    if (!std.mem.eql(u8, ra.sub, "core")) return error.UnknownSubcommand;
    reactorBanner("REACTOR CORE (2-group diffusion)");
    var res = try diffusion.solve(gpa, ra.geom, regions, .{});
    defer res.deinit(gpa);
    const beta = kinetics.betaTotal();
    const rho = (res.k - 1) / res.k;
    std.debug.print("  geometry   {s}\n  fuel       lwr, {s} {d:.1} cm  (k_inf {d:.4})\n  reflector  {s}", .{ @tagName(ra.geom), size_word, ra.fuel_cm, reactor_mat.lwr_fuel.kInf(), refl_name });
    if (nreg == 2) std.debug.print(", {d:.1} cm", .{ra.refl_cm});
    std.debug.print("\n\n  k_eff      {d:.5}   ({d} power iterations, {d} cells)\n", .{ res.k, res.iterations, res.r.len });
    std.debug.print("  reactivity {d:.0} pcm = {d:.2} $\n", .{ rho * 1e5, rho / beta });
    std.debug.print("  leakage    {d:.1}% of neutrons lost vs infinite medium\n", .{100 * (1 - res.k / reactor_mat.lwr_fuel.kInf())});
    std.debug.print("  peaking    {d:.3} (max / mean fission rate in fuel)\n", .{res.peaking});
    const state = if (@abs(res.k - 1) < 1e-3) "about critical" else if (res.k > 1) "supercritical: needs control absorber" else "subcritical: chain reaction dies out";
    std.debug.print("  state      {s}\n\n", .{state});

    const subtitle = try std.fmt.allocPrint(gpa, "{s}, fuel {d:.0} cm, reflector {s}: k_eff = {d:.4}, peaking {d:.2}", .{ @tagName(ra.geom), ra.fuel_cm, refl_name, res.k, res.peaking });
    defer gpa.free(subtitle);
    const svg = try reactor_svg.render(gpa, .{
        .title = "Neutron flux and power across the core",
        .subtitle = subtitle,
        .x_label = if (ra.geom == .slab) "distance from midplane (cm)" else "radius (cm)",
        .y_label = "relative value",
        .x = res.r,
        .series = &.{
            .{ .name = "thermal flux", .color = reactor_svg.blue, .y = res.phi2 },
            .{ .name = "fast flux", .color = reactor_svg.orange, .y = res.phi1 },
            .{ .name = "power / mean", .color = reactor_svg.green, .y = res.power },
        },
        .marker_x = if (nreg == 2) res.fuel_edge else null,
        .marker_label = "fuel | reflector",
        .y_min = 0,
    });
    defer gpa.free(svg);
    try writeAndOpen(io, gpa, "reactor-core.svg", svg, ra.open_it);
}

const Slice = struct {
    field: []f64,
    kind: []diffusion2d.Kind,
    fn deinit(self: Slice, gpa: std.mem.Allocator) void {
        gpa.free(self.field);
        gpa.free(self.kind);
    }
};

/// Horizontal x-y slice at z cell k.
fn sliceXY(gpa: std.mem.Allocator, r: diffusion2d.Result, src: []const f64, k: usize) !Slice {
    const n = r.n;
    const f = try gpa.alloc(f64, n * n);
    const kd = try gpa.alloc(diffusion2d.Kind, n * n);
    for (0..n) |j| for (0..n) |i| {
        f[j * n + i] = src[r.idx(i, j, k)];
        kd[j * n + i] = r.kind[r.idx(i, j, k)];
    };
    return .{ .field = f, .kind = kd };
}

/// Vertical x-z slice at y cell j.
fn sliceXZ(gpa: std.mem.Allocator, r: diffusion2d.Result, src: []const f64, j: usize) !Slice {
    const n = r.n;
    const f = try gpa.alloc(f64, n * r.nz);
    const kd = try gpa.alloc(diffusion2d.Kind, n * r.nz);
    for (0..r.nz) |k| for (0..n) |i| {
        f[k * n + i] = src[r.idx(i, j, k)];
        kd[k * n + i] = r.kind[r.idx(i, j, k)];
    };
    return .{ .field = f, .kind = kd };
}

fn latticeLayout(ra: ReactorArgs) diffusion2d.Layout {
    return .{
        .half_width = if (ra.fuel_set) ra.fuel_cm else 60,
        .reflector = if (ra.refl != null) ra.refl_cm else 0,
        .refl_mat = ra.refl orelse reactor_mat.water,
        .cell = ra.cell orelse (if (ra.height > 0) 2.5 else 1.0),
        .height = ra.height,
        .insertion = ra.insertion,
        .boron_ppm = ra.boron,
    };
}

fn printLayout(lay: diffusion2d.Layout, ra: ReactorArgs) void {
    std.debug.print("  core       {d:.0} x {d:.0} cm fuel", .{ 2 * lay.half_width, 2 * lay.half_width });
    if (lay.height > 0) std.debug.print(" x {d:.0} cm tall (3D, {d:.0} cm axial reflectors)", .{ lay.height, lay.axial_reflector }) else std.debug.print(" (2D, infinitely tall)", .{});
    std.debug.print("\n  assemblies {d:.0} cm, rod channels {d:.0} cm, mesh {d:.2} cm\n", .{ lay.assembly, lay.rod_width, lay.cell });
    std.debug.print("  reflector  {s}, {d:.0} cm\n", .{ if (ra.refl) |m| m.name else "none", lay.reflector });
    std.debug.print("  rods       {s}", .{@tagName(lay.rods)});
    if (lay.height > 0 and lay.rods != .out) std.debug.print(", inserted {d:.0}% from the top", .{lay.insertion * 100});
    std.debug.print("\n  boron      {d:.0} ppm\n\n", .{lay.boron_ppm});
}

fn reactorLattice(io: std.Io, gpa: std.mem.Allocator, ra: ReactorArgs) !void {
    reactorBanner(if (ra.height > 0) "REACTOR LATTICE (3D quarter core)" else "REACTOR LATTICE (2D quarter core)");
    const base = latticeLayout(ra);
    var lay = base;
    lay.rods = ra.rods;
    const beta = kinetics.betaTotal();
    printLayout(lay, ra);

    var out_r = try diffusion2d.solve(gpa, base);
    defer out_r.deinit(gpa);
    var res = try diffusion2d.solve(gpa, lay);
    defer res.deinit(gpa);

    const worth = 1 / res.k - 1 / out_r.k; // reactivity removed by the rods, > 0
    const rho = (res.k - 1) / res.k;
    std.debug.print("  k_eff rods out    {d:.5}   peaking {d:.3}\n", .{ out_r.k, out_r.peaking });
    std.debug.print("  k_eff as set      {d:.5}   peaking {d:.3}   ({d} outer iterations)\n", .{ res.k, res.peaking, res.outer });
    std.debug.print("  rod worth         {d:.0} pcm = {d:.2} $ removed\n", .{ worth * 1e5, worth / beta });
    std.debug.print("  excess reactivity {d:.0} pcm = {d:.2} $\n", .{ rho * 1e5, rho / beta });
    const state = if (@abs(res.k - 1) < 1e-3) "about critical" else if (res.k > 1) "supercritical: add boron or insert rods" else "subcritical";
    std.debug.print("  state             {s}\n", .{state});

    if (res.nz > 1) {
        const ap = try res.axialPower(gpa);
        defer gpa.free(ap);
        const ao = try res.axialOffset(gpa);
        std.debug.print("\n  axial offset      {d:.3}  (top minus bottom; negative = bottom-heavy)\n\n", .{ao});
        std.debug.print("  axial power (fuel mean per slice, top to bottom)\n", .{});
        var pmax: f64 = 0;
        for (ap) |v| pmax = @max(pmax, v);
        const step = @max(1, ap.len / 16);
        var z: usize = ap.len;
        while (z >= step) {
            z -= step;
            const height_cm = (@as(f64, @floatFromInt(z)) + 0.5) * res.hz;
            const bars: usize = @intFromFloat(@round(ap[z] / pmax * 40));
            std.debug.print("  {d:>6.0} cm {d:>6.3} ", .{ height_cm, ap[z] });
            for (0..bars) |_| std.debug.print("#", .{});
            std.debug.print("\n", .{});
        }
    }
    std.debug.print("\n  Rods dig holes in the thermal flux and shift power to unrodded fuel.\n", .{});
    if (res.nz > 1) std.debug.print("  Rods entering from the top push power toward the bottom of the core.\n", .{});
    std.debug.print("\n", .{});

    const subtitle = try std.fmt.allocPrint(gpa, "rods {s}{s}, boron {d:.0} ppm: k_eff {d:.4} (rods out {d:.4}), worth {d:.2} $, peaking {d:.2}", .{
        @tagName(ra.rods), if (res.nz > 1) " (partial)" else "", lay.boron_ppm, res.k, out_r.k, worth / beta, res.peaking,
    });
    defer gpa.free(subtitle);
    const extent = res.h * @as(f64, @floatFromInt(res.n));
    var svg: []u8 = undefined;
    if (res.nz == 1) {
        svg = try heatmap_svg.render(gpa, "2D core: thermal flux and power", subtitle, &.{
            .{ .title = "thermal flux", .nx = res.n, .ny = res.n, .w_cm = extent, .h_cm = extent, .field = res.phi2, .kind = res.kind },
            .{ .title = "power / mean", .nx = res.n, .ny = res.n, .w_cm = extent, .h_cm = extent, .field = res.power, .kind = res.kind },
        });
    } else {
        const mid = (res.z_active[0] + res.z_active[1]) / 2;
        const xy = try sliceXY(gpa, res, res.power, mid);
        defer xy.deinit(gpa);
        const xz = try sliceXZ(gpa, res, res.power, 0);
        defer xz.deinit(gpa);
        const xzf = try sliceXZ(gpa, res, res.phi2, 0);
        defer xzf.deinit(gpa);
        const zext = res.hz * @as(f64, @floatFromInt(res.nz));
        svg = try heatmap_svg.render(gpa, "3D core: power and flux slices", subtitle, &.{
            .{ .title = "power, horizontal slice at mid-height", .nx = res.n, .ny = res.n, .w_cm = extent, .h_cm = extent, .field = xy.field, .kind = xy.kind },
            .{ .title = "power, vertical slice through centre", .nx = res.n, .ny = res.nz, .w_cm = extent, .h_cm = zext, .field = xz.field, .kind = xz.kind, .y_label = "z" },
            .{ .title = "thermal flux, vertical slice", .nx = res.n, .ny = res.nz, .w_cm = extent, .h_cm = zext, .field = xzf.field, .kind = xzf.kind, .y_label = "z" },
        });
    }
    defer gpa.free(svg);
    const name = try std.fmt.allocPrint(gpa, "reactor-lattice{s}-{s}.svg", .{ if (res.nz > 1) "3d" else "", @tagName(ra.rods) });
    defer gpa.free(name);
    try writeAndOpen(io, gpa, name, svg, ra.open_it);
}

fn printMap(des: rdesign.Design) void {
    var r: usize = des.na;
    while (r > 0) {
        r -= 1;
        std.debug.print("    ", .{});
        for (des.grid[r]) |c| std.debug.print("{c} ", .{c});
        std.debug.print("\n", .{});
    }
}

fn printScore(sc: rdesign.Score) void {
    std.debug.print("  k_eff rods out    {d:.5}\n", .{sc.k_out});
    std.debug.print("  k_eff as set      {d:.5}\n", .{sc.k_set});
    std.debug.print("  k_eff all rods in {d:.5}\n", .{sc.k_in});
    std.debug.print("  rod worth         {d:.2} $\n", .{sc.worth_dollars});
    std.debug.print("  peaking (as set)  {d:.3}\n", .{sc.peaking});
    if (sc.axial_offset) |a| std.debug.print("  axial offset      {d:.3}\n", .{a});
    std.debug.print("  fuel fraction     {d:.2} of map positions\n\n", .{sc.fuel_fraction});
    var any = false;
    for (sc.checks) |ch| if (ch) |x| {
        if (!any) std.debug.print("  CONSTRAINTS\n", .{});
        any = true;
        std.debug.print("    {s:<4} {s:<22} {d:>9.4}  limit {d:.4}\n", .{ if (x.pass) "PASS" else "FAIL", x.name, x.value, x.limit });
    };
    if (any) std.debug.print("    => {s}\n\n", .{if (sc.pass) "design meets all constraints" else "design FAILS constraints"});
}

fn reactorDesign(io: std.Io, gpa: std.mem.Allocator, ra: ReactorArgs, do_opt: bool) !void {
    const path = ra.file orelse {
        std.debug.print("Usage: origin reactor {s} <design.json>\n", .{if (do_opt) "optimize" else "design"});
        return;
    };
    var arena = std.heap.ArenaAllocator.init(gpa);
    defer arena.deinit();
    const text = try std.Io.Dir.cwd().readFileAlloc(io, path, arena.allocator(), .limited(1 << 20));
    var des = rdesign.parse(gpa, arena.allocator(), text) catch |err| {
        std.debug.print("Could not read design {s}: {s}\n", .{ path, @errorName(err) });
        return err;
    };
    defer des.deinit(gpa);
    const sp = des.spec;

    reactorBanner(if (do_opt) "DESIGN OPTIMIZATION" else "DESIGN EVALUATION");
    std.debug.print("  {s}\n", .{sp.name});
    if (sp.notes.len > 0) std.debug.print("  {s}\n", .{sp.notes});
    std.debug.print("\n  quarter-core map (centre at bottom-left), {d:.0} cm assemblies", .{sp.assembly_cm});
    if (sp.height_cm > 0) std.debug.print(", {d:.0} cm tall", .{sp.height_cm});
    std.debug.print(", boron {d:.0} ppm\n", .{sp.boron_ppm});
    printMap(des);
    std.debug.print("\n  legend\n", .{});
    var it = sp.legend.map.iterator();
    while (it.next()) |e| {
        const v = e.value_ptr.*;
        std.debug.print("    {s}  {s}", .{ e.key_ptr.*, v.mat });
        if (v.fission_scale != 1) std.debug.print(", fission x{d:.2}", .{v.fission_scale});
        if (v.extra_sa2 != 0) std.debug.print(", absorber +{d:.4}/cm", .{v.extra_sa2});
        if (v.rod) std.debug.print(", control rod", .{});
        std.debug.print("\n", .{});
    }
    std.debug.print("\n", .{});

    var sc = try rdesign.score(gpa, des);
    printScore(sc);

    if (do_opt) {
        const o = sp.optimize;
        std.debug.print("  SEARCH  objective: {s}   swappable:", .{o.objective});
        for (o.swappable) |x| std.debug.print(" {s}", .{x});
        std.debug.print("\n  deterministic steepest descent over pairwise swaps\n\n", .{});
        const before = sc.objective(o.objective, sp.constraints);
        var log: std.ArrayList(rdesign.Step) = .empty;
        defer log.deinit(gpa);
        sc = try rdesign.optimize(gpa, &des, &log);
        if (log.items.len == 0) {
            std.debug.print("  No single swap improves the design: it is a local optimum.\n\n", .{});
        } else {
            std.debug.print("    {s:>4}  {s:<22}  {s:>10}\n", .{ "pass", "swap (col,row from centre)", "objective" });
            std.debug.print("    {s:>4}  {s:<22}  {d:>10.4}\n", .{ "0", "start", before });
            for (log.items) |st| {
                std.debug.print("    {d:>4}  ({d},{d}) <-> ({d},{d})            {d:>10.4}\n", .{ st.pass, st.a[0], st.a[1], st.b[0], st.b[1], st.objective });
            }
            std.debug.print("\n  optimized map\n", .{});
            printMap(des);
            std.debug.print("\n", .{});
            printScore(sc);
        }
        const js = try rdesign.toJson(gpa, des);
        defer gpa.free(js);
        try std.Io.Dir.cwd().createDirPath(io, store.results_dir);
        const base = std.fs.path.stem(path);
        const out_path = try std.fmt.allocPrint(gpa, "{s}/{s}-optimized.json", .{ store.results_dir, base });
        defer gpa.free(out_path);
        try std.Io.Dir.cwd().writeFile(io, .{ .sub_path = out_path, .data = js });
        std.debug.print("Wrote {s}\n", .{out_path});
    }

    // Picture of the as-set state.
    var res = try rdesign.solve(gpa, des, .{ .insertion = sp.rod_insertion });
    defer res.deinit(gpa);
    const subtitle = try std.fmt.allocPrint(gpa, "{s}: k_eff {d:.4} rods out, {d:.4} as set, peaking {d:.2}{s}", .{ sp.name, sc.k_out, sc.k_set, sc.peaking, if (sc.pass) "" else "  (FAILS constraints)" });
    defer gpa.free(subtitle);
    const extent = res.h * @as(f64, @floatFromInt(res.n));
    var svg: []u8 = undefined;
    if (res.nz == 1) {
        svg = try heatmap_svg.render(gpa, "Design: thermal flux and power", subtitle, &.{
            .{ .title = "thermal flux", .nx = res.n, .ny = res.n, .w_cm = extent, .h_cm = extent, .field = res.phi2, .kind = res.kind },
            .{ .title = "power / mean", .nx = res.n, .ny = res.n, .w_cm = extent, .h_cm = extent, .field = res.power, .kind = res.kind },
        });
    } else {
        const mid = (res.z_active[0] + res.z_active[1]) / 2;
        const xy = try sliceXY(gpa, res, res.power, mid);
        defer xy.deinit(gpa);
        const xz = try sliceXZ(gpa, res, res.power, 0);
        defer xz.deinit(gpa);
        const zext = res.hz * @as(f64, @floatFromInt(res.nz));
        svg = try heatmap_svg.render(gpa, "Design: power slices", subtitle, &.{
            .{ .title = "power, mid-height", .nx = res.n, .ny = res.n, .w_cm = extent, .h_cm = extent, .field = xy.field, .kind = xy.kind },
            .{ .title = "power, vertical through centre", .nx = res.n, .ny = res.nz, .w_cm = extent, .h_cm = zext, .field = xz.field, .kind = xz.kind, .y_label = "z" },
        });
    }
    defer gpa.free(svg);
    const name = try std.fmt.allocPrint(gpa, "design-{s}{s}.svg", .{ std.fs.path.stem(path), if (do_opt) "-optimized" else "" });
    defer gpa.free(name);
    try writeAndOpen(io, gpa, name, svg, ra.open_it);
}

fn reactorBoron(gpa: std.mem.Allocator, ra: ReactorArgs) !void {
    reactorBanner("CRITICAL BORON SEARCH");
    var lay = latticeLayout(ra);
    lay.rods = ra.rods;
    printLayout(lay, ra);
    const ppm = try diffusion2d.criticalBoron(gpa, lay, 1.0) orelse {
        std.debug.print("  Already subcritical with no boron: no boron needed.\n\n", .{});
        return;
    };
    var r0 = try diffusion2d.solve(gpa, blk: {
        var l0 = lay;
        l0.boron_ppm = 0;
        break :blk l0;
    });
    defer r0.deinit(gpa);
    var r100 = try diffusion2d.solve(gpa, blk: {
        var l1 = lay;
        l1.boron_ppm = 100;
        break :blk l1;
    });
    defer r100.deinit(gpa);
    const worth = (1 / r100.k - 1 / r0.k) * 1e5 / 100;
    std.debug.print("  k_eff, no boron   {d:.5}\n", .{r0.k});
    std.debug.print("  boron worth       {d:.1} pcm/ppm (first 100 ppm)\n", .{worth});
    std.debug.print("  critical boron    {d:.0} ppm\n\n", .{ppm});
    std.debug.print("  Boron in the coolant soaks up thermal neutrons evenly everywhere, so it\n  cancels excess reactivity without the flux holes rods make. Operators\n  dilute it as fuel burns up to hold the core critical.\n\n", .{});
}

fn reactorSpin(io: std.Io, gpa: std.mem.Allocator, ra: ReactorArgs) !void {
    reactorBanner("SPINNING STRAIGHT TUBE");
    const base = spin.Params{
        .b0 = ra.b0,
        .mirror = ra.mirror,
        .t_kev = ra.tkev,
        .nu_hz = ra.nu_khz * 1e3,
        .t_end = ra.run_us * 1e-6,
    };
    std.debug.print("  tube        {d:.1} m long, {d:.2} m radius\n", .{ base.length, base.radius });
    std.debug.print("  field       {d:.2} T middle, {d:.2} T at the ends (squeeze x{d:.1})\n", .{ base.b0, base.b0 * base.mirror, base.mirror });
    std.debug.print("  ions        {d} deuterons at {d:.2} keV, collisions {d:.0} kHz, {d:.0} us run\n\n", .{ base.ions, base.t_kev, base.nu_hz / 1e3, ra.run_us });

    const fracs = [_]f64{ 0, 0.25, 0.5, 1.0 };
    const colors = [_][]const u8{ "#8a8983", reactor_svg.orange, reactor_svg.green, reactor_svg.blue };
    var kept_series: [fracs.len][]f64 = undefined;
    var names: [fracs.len][]u8 = undefined;
    var t_axis: []f64 = &.{};
    const pp = spin.PlateParams{ .gap_field = ra.gap_kvmm * 1e6, .rings = ra.rings };
    const plate0 = spin.plate(base, pp);
    std.debug.print("  {s:>8} {s:>10} {s:>13} {s:>9} {s:>10} {s:>9}  {s}\n", .{ "kV", "spin kHz", "hill keV (r=a/2)", "kept", "out ends", "to wall", "end plate" });
    for (fracs, 0..) |fr, k| {
        var p = base;
        p.volts = ra.kv * fr * 1e3;
        const r = try spin.run(gpa, p);
        defer gpa.free(r.t);
        kept_series[k] = r.kept;
        if (k == 0) t_axis = try gpa.dupe(f64, r.t);
        names[k] = try std.fmt.allocPrint(gpa, "{d:.0} kV", .{p.volts / 1e3});
        const flag: []const u8 = if (p.volts > plate0.v_arc) "ARCS" else if (p.volts > plate0.v_gas) "past gas limit" else "ok";
        std.debug.print("  {d:>8.0} {d:>10.1} {d:>16.2} {d:>8.0}% {d:>10} {d:>9}  {s}\n", .{
            p.volts / 1e3,
            r.omega / (2 * std.math.pi) / 1e3,
            spin.spinBarrierKev(p, 0.5 * p.radius),
            100 * r.kept[r.kept.len - 1],
            r.lost_ends,
            r.lost_wall,
            flag,
        });
    }
    defer gpa.free(t_axis);
    defer for (0..fracs.len) |k| {
        gpa.free(kept_series[k]);
        gpa.free(names[k]);
    };
    std.debug.print("\n  The hill is the extra energy the spin makes an ion climb to reach an end.\n  Once it is a few times the ion temperature, the ends stop leaking.\n  Not modelled: the plasma's own instabilities, which cap how fast it can spin.\n\n", .{});

    // ---- end plate
    reactorBanner("END PLATE");
    var full = base;
    full.volts = ra.kv * 1e3;
    const pr = spin.plate(full, pp);
    std.debug.print("  plate       {d} rings over {d:.1} cm radius (field lines squeeze {d:.1}x by the end)\n", .{ pp.rings, pr.r_end * 100, base.mirror });
    std.debug.print("  gaps        {d:.0}% of ring pitch, hold {d:.1} kV/mm before arcing (illustrative)\n\n", .{ pp.gap_frac * 100, pp.gap_field / 1e6 });
    var ring_v: [64]f64 = undefined;
    var gap_v: [64]f64 = undefined;
    spin.ringVolts(full, pp, ring_v[0..pp.rings], gap_v[0..pp.rings]);
    const gap_w = pp.gap_frac * pr.r_end / @as(f64, @floatFromInt(pp.rings));
    std.debug.print("  at {d:.0} kV:\n  {s:>6} {s:>10} {s:>12} {s:>12}\n", .{ ra.kv, "ring", "ring kV", "gap kV", "gap kV/mm" });
    for (0..pp.rings) |k| {
        if (k == 0) {
            std.debug.print("  {d:>6} {d:>10.1} {s:>12} {s:>12}\n", .{ k + 1, ring_v[k] / 1e3, "-", "-" });
        } else {
            const gf = gap_v[k - 1] / gap_w / 1e6;
            std.debug.print("  {d:>6} {d:>10.1} {d:>12.1} {d:>12.2}{s}\n", .{ k + 1, ring_v[k] / 1e3, gap_v[k - 1] / 1e3, gf, if (gf > pp.gap_field / 1e6) "  ARCS" else "" });
        }
    }
    std.debug.print("\n  arc limit           {d:>7.1} kV   (outer gap reaches {d:.1} kV/mm)\n", .{ pr.v_arc / 1e3, pp.gap_field / 1e6 });
    std.debug.print("  gas speed limit     {d:>7.1} kV   (plasma at the plate edge hits {d:.0} km/s)\n", .{ pr.v_gas / 1e3, pr.gas_speed_limit / 1e3 });
    std.debug.print("  at {d:.0} kV the plate edge moves {d:.0} km/s, {d:.1}x the gas limit\n\n", .{ ra.kv, pr.edge_speed_plate / 1e3, pr.edge_speed_plate / pr.gas_speed_limit });
    std.debug.print("  The gas limit is soft: past it, spin energy goes into ionizing gas near the\n  plates, so it costs power rather than stopping you outright. Keeping that gas\n  thin is the way through. The arc limit is hard: past it the plate shorts.\n\n", .{});

    // ---- squeeze tradeoff
    std.debug.print("  SQUEEZE vs. PLATE  (each row run at its own arc limit)\n", .{});
    std.debug.print("  {s:>8} {s:>12} {s:>10} {s:>14} {s:>13}\n", .{ "squeeze", "plate cm", "arc kV", "hill keV", "gas-limit kV" });
    const n_sq: usize = 60;
    const sq_x = try gpa.alloc(f64, n_sq);
    defer gpa.free(sq_x);
    const sq_h = try gpa.alloc(f64, n_sq);
    defer gpa.free(sq_h);
    const sq_g = try gpa.alloc(f64, n_sq);
    defer gpa.free(sq_g);
    for (0..n_sq) |k| {
        var q = base;
        q.mirror = 1.25 + 0.15 * @as(f64, @floatFromInt(k));
        const r = spin.plate(q, pp);
        sq_x[k] = q.mirror;
        sq_h[k] = r.hill_at_arc_kev;
        var qg = q;
        qg.volts = r.v_gas;
        sq_g[k] = spin.spinBarrierKev(qg, 0.5 * q.radius);
    }
    const show = [_]f64{ 1.5, 2, 3, 5, 8, 10 };
    for (show) |m| {
        var q = base;
        q.mirror = m;
        const r = spin.plate(q, pp);
        std.debug.print("  {d:>8.1} {d:>12.1} {d:>10.1} {d:>14.2} {d:>13.1}\n", .{ m, r.r_end * 100, r.v_arc / 1e3, r.hill_at_arc_kev, r.v_gas / 1e3 });
    }
    std.debug.print("\n  Squeezing harder shrinks the plate, so it holds less voltage. With the plate\n  as the limit, the spin hill peaks at a squeeze of 2 and falls off after.\n  Fixes: a bigger tube, a stronger middle field (raises the gas limit, not the\n  arc limit), or better gap insulation.\n\n", .{});

    const svg2 = try reactor_svg.render(gpa, .{
        .title = "Spin hill the end plate allows, vs. how hard the ends are squeezed",
        .subtitle = "hill at half radius; arc limit from gap insulation, gas limit from neutral gas near the plate",
        .x_label = "end squeeze (end field / middle field)",
        .y_label = "hill (keV)",
        .x = sq_x,
        .series = &.{
            .{ .name = "at arc limit", .color = reactor_svg.blue, .y = sq_h },
            .{ .name = "at gas limit", .color = reactor_svg.orange, .y = sq_g },
        },
        .y_min = 0,
    });
    defer gpa.free(svg2);
    try writeAndOpen(io, gpa, "reactor-spin-plate.svg", svg2, ra.open_it);

    var series: [fracs.len]reactor_svg.Series = undefined;
    for (0..fracs.len) |k| series[k] = .{ .name = names[k], .color = colors[k], .y = kept_series[k] };
    const subtitle = try std.fmt.allocPrint(gpa, "deuterons {d:.1} keV, {d:.1} T middle, squeeze x{d:.1}, collisions {d:.0} kHz", .{ base.t_kev, base.b0, base.mirror, base.nu_hz / 1e3 });
    defer gpa.free(subtitle);
    const svg = try reactor_svg.render(gpa, .{
        .title = "Ions still held vs. spin voltage",
        .subtitle = subtitle,
        .x_label = "time (microseconds)",
        .y_label = "fraction kept",
        .x = t_axis,
        .series = &series,
        .y_min = 0,
    });
    defer gpa.free(svg);
    try writeAndOpen(io, gpa, "reactor-spin.svg", svg, ra.open_it);
}

fn reactorFan(io: std.Io, gpa: std.mem.Allocator, ra: ReactorArgs) !void {
    reactorBanner("FANNED-OUT END PLATES");
    // When the user leaves the spin defaults alone, use the power-plant-scale tube.
    const b0 = if (ra.b0 == 1) 3.0 else ra.b0;
    const tk = if (ra.tkev == 1) 10.0 else ra.tkev;
    const nu = if (ra.nu_khz == 50) 20.0 else ra.nu_khz;
    const base = spin.Params{
        .b0 = b0,
        .mirror = ra.mirror,
        .length = 10,
        .radius = 0.3,
        .t_kev = tk,
        .nu_hz = nu * 1e3,
        .t_end = ra.run_us * 1e-6,
        .ions = 400,
    };
    const pp = spin.PlateParams{ .gap_field = ra.gap_kvmm * 1e6 };
    std.debug.print("  tube        {d:.0} m long, {d:.2} m plasma radius\n", .{ base.length, base.radius });
    std.debug.print("  field       {d:.1} T middle, {d:.1} T at the squeeze, fan down to {d:.2} T over 2 m\n", .{ base.b0, base.b0 * base.mirror, ra.b_plate });
    std.debug.print("  ions        {d} deuterons at {d:.1} keV, collisions {d:.0} kHz, {d:.0} us run\n", .{ base.ions, base.t_kev, nu, ra.run_us });
    std.debug.print("  gaps        hold {d:.1} kV/mm before arcing (illustrative)\n\n", .{pp.gap_field / 1e6});

    var throat = base;
    const throat_rep = spin.plate(throat, pp);
    throat.volts = throat_rep.v_arc;
    var fan = base;
    fan.fan_len = 2;
    fan.b_plate = ra.b_plate;
    const fan_rep = spin.plate(fan, pp);
    fan.volts = fan_rep.v_arc;
    var still = fan;
    still.volts = 0;

    const cases = [_]spin.Params{ still, throat, fan };
    const reps = [_]spin.PlateReport{ fan_rep, throat_rep, fan_rep };
    const labels = [_][]const u8{ "no spin", "plate at squeeze", "plate in the fan" };
    const colors = [_][]const u8{ "#8a8983", reactor_svg.orange, reactor_svg.blue };
    var kept: [3][]f64 = undefined;
    var t_axis: []f64 = &.{};
    std.debug.print("  {s:<18} {s:>9} {s:>9} {s:>9} {s:>7} {s:>10} {s:>9}\n", .{ "", "plate cm", "kV", "hill keV", "kept", "got past", "edge/gas" });
    for (cases, 0..) |c, k| {
        const r = try spin.run(gpa, c);
        defer gpa.free(r.t);
        kept[k] = r.kept;
        if (k == 0) t_axis = try gpa.dupe(f64, r.t);
        const edge = r.omega * reps[k].r_end;
        std.debug.print("  {s:<18} {d:>9.0} {d:>9.0} {d:>9.1} {d:>6.0}% {d:>9.0}% {d:>8.0}x\n", .{
            labels[k],
            reps[k].r_end * 100,
            c.volts / 1e3,
            spin.spinBarrierKev(c, 0.5 * c.radius),
            100 * r.kept[r.kept.len - 1],
            100 * @as(f64, @floatFromInt(r.passed_squeeze)) / @as(f64, @floatFromInt(c.ions)),
            edge / reps[k].gas_speed_limit,
        });
    }
    defer gpa.free(t_axis);
    defer for (kept) |kk| gpa.free(kk);
    std.debug.print("\n  Each spinning case runs at the highest voltage its plate holds.\n  hill: energy the spin makes an ion climb to reach the squeeze (at half radius).\n  got past: share of ions that crossed the squeeze at least once.\n  edge/gas: plate-edge speed over the gas ionization limit (soft limit).\n  Not modelled: plasma instabilities, electrons, the ions' effect on the field.\n\n", .{});

    var series: [3]reactor_svg.Series = undefined;
    for (0..3) |k| series[k] = .{ .name = labels[k], .color = colors[k], .y = kept[k] };
    const subtitle = try std.fmt.allocPrint(gpa, "{d:.0} m tube, {d:.1} T middle, squeeze x{d:.0}, fan to {d:.2} T, {d:.0} keV deuterons", .{ base.length, base.b0, base.mirror, ra.b_plate, base.t_kev });
    defer gpa.free(subtitle);
    const svg = try reactor_svg.render(gpa, .{
        .title = "Ions still held: plate at the squeeze vs. plate out in the fan",
        .subtitle = subtitle,
        .x_label = "time (microseconds)",
        .y_label = "fraction kept",
        .x = t_axis,
        .series = &series,
        .y_min = 0,
    });
    defer gpa.free(svg);
    try writeAndOpen(io, gpa, "reactor-fan.svg", svg, ra.open_it);
}

fn reactorFieldline(gpa: std.mem.Allocator, ra: ReactorArgs) !void {
    reactorBanner("ELECTRONS ALONG A FIELD LINE");
    std.debug.print("  middle -> squeeze (4x) -> fan -> plate. Fresh plasma made in the middle at electron heat 1.\n", .{});
    std.debug.print("  compromises: ions {d:.0}x an electron (real: 3,670x), so the 'enough fan' line is ~{d:.0}x\n", .{ ra.civ_mi, @sqrt(ra.civ_mi) });
    std.debug.print("  middle electron heat: {s}\n", .{if (ra.fl_free) "free (electrons share energy among themselves; can drop)" else "held at the source heat by collisions"});
    std.debug.print("  (real: ~43-68x); collisions only in the middle; one field line.\n\n", .{});
    std.debug.print("  {s:>9} {s:>6} {s:>6} {s:>10} {s:>10} {s:>10} {s:>12} {s:>9} {s:>10} {s:>12}\n", .{ "expansion", "yield", "back", "drop total", "to squeeze", "in the fan", "energy/pair", "e share", "middle Te", "plate e in" });
    const Case = struct { k: f64, y: f64, b: f64 };
    const sweep = [_]Case{ .{ .k = 1.01, .y = 0, .b = 0 }, .{ .k = 3, .y = 0, .b = 0 }, .{ .k = 10, .y = 0, .b = 0 }, .{ .k = 30, .y = 0, .b = 0 } };
    const one = [_]Case{.{ .k = if (ra.fl_k > 0) ra.fl_k else 30, .y = ra.fl_yield, .b = ra.fl_back }};
    const cases: []const Case = if (ra.fl_k > 0 or ra.fl_yield > 0 or ra.fl_back > 0) &one else &sweep;
    for (cases) |c| {
        var fp = fieldline.Params{ .expansion = c.k, .yield = c.y, .backscatter = c.b, .steps = ra.fl_steps, .print_profile = cases.len == 1, .mass_i = ra.civ_mi, .free_te = ra.fl_free };
        if (ra.fl_dt > 0) fp.dt = ra.fl_dt;
        if (ra.fl_ppu > 0) fp.per_unit = ra.fl_ppu;
        const r = try fieldline.run(gpa, fp);
        std.debug.print("  {d:>8.1}x {d:>6.2} {d:>6.2} {d:>9.2}T {d:>9.2}T {d:>9.2}T {d:>11.2}T {d:>8.0}% {d:>9.2}x {d:>11.1}%\n", .{
            c.k, c.y, c.b, r.drop_total, r.drop_squeeze, r.drop_fan, r.energy_per_pair, 100 * r.electron_share, r.te_mid, 100 * r.secondaries_in,
        });
    }
    std.debug.print("\n  drops: voltage fall from the middle, in units of source electron heat (T)\n", .{});
    std.debug.print("  energy/pair: energy reaching the plate per ion that arrives (ion + its electrons)\n", .{});
    std.debug.print("  plate e in: share of knocked-out plate electrons that get back into the middle\n", .{});
    std.debug.print("  measured on the Russian machine (strong fan): 6.3 T per pair; 4.6 T total drop; 2.6-3.1 T in the fan\n\n", .{});
}

fn reactorCivFeedback(gpa: std.mem.Allocator, ra: ReactorArgs) !void {
    std.debug.print("  gas supply responds: {d:.0}% of it comes from electron heat hitting the plate,\n", .{ra.civ_desorb * 100});
    std.debug.print("  the rest is fixed recycling; cold walls pump gas out (pump time {d:.0}).\n", .{ra.civ_pump});
    std.debug.print("  compromises: ions {d:.0}x an electron (real: 3,670x), ionization sped up, 1-D patch\n\n", .{ra.civ_mi});
    const all = [_]f64{ 5, 10, 30 };
    const one = [_]f64{ra.civ_speed};
    const ratios: []const f64 = if (ra.civ_speed > 0) &one else &all;
    std.debug.print("  {s:>7} {s:>9} {s:>11} {s:>10} {s:>9} {s:>9} {s:>9}\n", .{ "speed", "ionized", "early rate", "late rate", "gas end", "gas max", "end heat" });
    for (ratios) |rt| {
        const r = try civ.run(gpa, .{ .ratio = rt, .mass_i = ra.civ_mi, .steps = ra.civ_steps, .k_ion = ra.civ_k, .feedback = true, .desorb = ra.civ_desorb, .pump_time = ra.civ_pump });
        defer r.deinit(gpa);
        std.debug.print("  {d:>6.1}x {d:>9} {d:>11.3} {d:>10.3} {d:>8.2}x {d:>8.2}x {d:>8.2}x{s}\n", .{
            rt, r.ionizations, r.early_rate, r.late_rate, r.gas_end, r.gas_max, r.samples[r.samples.len - 1].te, if (r.capped) "  (hit particle cap)" else "",
        });
    }
    std.debug.print("\n  gas end / max: gas density at the end / highest, vs. starting\n", .{});
    std.debug.print("  runaway = gas and heat climbing together; settled = gas back near or below 1\n\n", .{});
}

fn reactorCiv(gpa: std.mem.Allocator, ra: ReactorArgs) !void {
    reactorBanner("GAS-SPEED RUNAWAY (particle simulation)");
    std.debug.print("  A small edge patch: gas streams through magnetized plasma at a set speed.\n", .{});
    std.debug.print("  New ions are picked up by the plasma; does their energy heat electrons enough\n", .{});
    std.debug.print("  to keep ionizing more gas?\n\n", .{});
    std.debug.print("  compromises: ions {d:.0}x an electron (real: 3,670x), ionization sped up, 1-D patch\n\n", .{ra.civ_mi});
    if (ra.civ_desorb >= 0) return reactorCivFeedback(gpa, ra);
    const ratios = [_]f64{ 0.5, 1, 2, 5, 10, 30 };
    std.debug.print("  {s:>7} {s:>9} {s:>11} {s:>10} {s:>9} {s:>10} {s:>9}\n", .{ "speed", "ionized", "early rate", "late rate", "e share", "e per ion", "end heat" });
    for (ratios) |rt| {
        const r = try civ.run(gpa, .{ .ratio = rt, .mass_i = ra.civ_mi, .steps = ra.civ_steps, .k_ion = ra.civ_k });
        defer r.deinit(gpa);
        const share = if (r.injected > 0) r.electron_gain / r.injected else 0;
        // electron energy each new ion delivers, in ionization energies: above 1, each
        // new ion pays for more than one more ionization (runaway possible)
        const per_ion = share * rt * rt;
        std.debug.print("  {d:>6.1}x {d:>9} {d:>11.3} {d:>10.3} {d:>8.1}% {d:>10.2} {d:>8.2}x{s}\n", .{
            rt, r.ionizations, r.early_rate, r.late_rate, 100 * share, per_ion, r.samples[r.samples.len - 1].te, if (r.capped) "  (hit particle cap)" else "",
        });
    }
    std.debug.print("\n  speed: gas speed / threshold speed (where a new ion's energy equals the ionization energy)\n", .{});
    std.debug.print("  rates: ionizations per unit time in the first and last quarter of the run\n", .{});
    std.debug.print("  electron share: (electron heat gained + energy spent ionizing) / pickup energy delivered\n", .{});
    std.debug.print("  e per ion: electron energy each new ion delivers, in ionization energies (above 1 = can run away)\n", .{});
    std.debug.print("  end heat: final electron heat / starting (5 eV)\n\n", .{});
}

fn mw(w: f64) f64 {
    return w / 1e6;
}

fn reactorPlant(gpa: std.mem.Allocator, ra: ReactorArgs) !void {
    reactorBanner("HYBRID PLANT: POWER BOOKKEEPING");
    const b0 = if (ra.b0 == 1) 3.0 else ra.b0;
    const tk = if (ra.tkev == 1) 10.0 else ra.tkev;
    const pp = spin.PlateParams{ .gap_field = ra.gap_kvmm * 1e6 };

    // The plasma pushes the field out of the middle; the coils at the squeeze don't change.
    const b_in = b0 * @sqrt(1 - ra.beta);
    const nu_sim = ra.nu_sim_khz * 1e3;
    var sim = spin.Params{
        .b0 = b_in,
        .mirror = ra.mirror * b0 / b_in,
        .length = 10,
        .radius = 0.3,
        .t_kev = tk,
        .nu_hz = nu_sim,
        .t_end = ra.run_us * 1e-6,
        .ions = 400,
        .fan_len = 2,
        .b_plate = ra.b_plate,
        .plug_t = ra.plug_t,
        .ring_r = ra.ring_cm / 100,
        .gate_t = ra.gate_t,
        .shear_p = ra.shear_p,
        .rf_e = ra.rf_kvm * 1e3,
        .eplug_v = ra.eplug_kv * 1e3,
        .helix_amp = ra.helix_amp,
        .helix_m = ra.helix_m,
        .helix_lambda = ra.helix_lambda,
        .helix_sign = ra.helix_sign,
        .rf_res = ra.rf_res,
        .cells = ra.cells,
        .cell_len = ra.cell_len,
        .cell_dip = ra.cell_dip,
    };
    var plate_rep = spin.plate(sim, pp);
    sim.volts = plate_rep.v_arc;
    // Spin speed cap: experiments found rotation never exceeds the speed at which
    // ripples run along the field (the plasma's own field can't hold it faster).
    // spincap = largest allowed edge speed as a fraction of that ripple speed.
    var spin_capped = false;
    if (ra.spincap > 0) {
        const tj0 = tk * 1e3 * plant.e_charge;
        const n0 = ra.beta * b0 * b0 / (2 * plant.mu0) / (2 * tj0);
        const v_ripple = b_in / @sqrt(plant.mu0 * n0 * 2.5 * plant.amu);
        // fastest speed = 2 V p / (B a) * xs^(p - 1/2)
        const xs = 1 - ra.still_frac;
        const v_cap = ra.spincap * v_ripple * b_in * sim.radius / (2 * ra.shear_p * std.math.pow(f64, xs, ra.shear_p - 0.5));
        if (v_cap < sim.volts) {
            sim.volts = v_cap;
            spin_capped = true;
        }
    }
    // Plate placement: the wider the plate, the faster its edge sweeps through gas.
    // With the voltage known, put the plate at the strongest field (smallest plate)
    // that can still hold that voltage without arcing.
    if (ra.plate_auto and spin_capped) {
        const r_need = 2 * sim.volts / (pp.gap_field * pp.gap_frac);
        var bp = b_in * (sim.radius / r_need) * (sim.radius / r_need);
        bp = std.math.clamp(bp, 0.2, 0.9 * b0 * ra.mirror);
        sim.b_plate = bp;
        plate_rep = spin.plate(sim, pp);
        std.debug.print("  plate placed where the field is {d:.1} T: {d:.0} cm across, holds {d:.0} kV\n", .{ bp, 200 * plate_rep.r_end, plate_rep.v_arc / 1e3 });
    }

    if (spin_capped) {
        std.debug.print("  step 1: particle run (spin voltage capped by the spin speed limit: {d:.0} kV; plate could hold {d:.0} kV)\n", .{ sim.volts / 1e3, plate_rep.v_arc / 1e3 });
    } else {
        std.debug.print("  step 1: particle run (plate in the fan, at its arc limit: {d:.0} kV)\n", .{sim.volts / 1e3});
    }
    std.debug.print("          spin hill at half radius: {d:.1} keV vs ion heat {d:.0} keV\n", .{ spin.spinBarrierKev(sim, 0.5 * sim.radius), tk });
    std.debug.print("          middle field {d:.2} T after the plasma pushes it out (was {d:.1} T)\n", .{ b_in, b0 });
    const r = try spin.run(gpa, sim);
    defer r.deinit(gpa);
    const tau_sim = spin.tailLossTime(r, sim.t_end);
    const held = tau_sim * nu_sim;
    if (ra.plug_t > 0) {
        std.debug.print("          ring blocker in each squeeze: {d:.0} cm loop adding {d:.0} T at its centre\n", .{ ra.ring_cm, ra.plug_t });
        std.debug.print("          ions that hit a ring housing: {d} of {d}\n", .{ r.lost_ring, sim.ions });
    }
    if (ra.helix_amp > 0) {
        const omega_spin = 2 * sim.volts / (sim.b0 * sim.radius * sim.radius);
        const pattern = omega_spin * @as(f64, @floatFromInt(ra.helix_m)) * ra.helix_lambda / (2 * std.math.pi);
        std.debug.print("          helical squeeze: {d}-lobe corkscrew, {d:.2} m twist, ripple {d:.0}% of the pocket field, hand {d:.0}\n", .{ ra.helix_m, ra.helix_lambda, ra.helix_amp * 100, ra.helix_sign });
        std.debug.print("          corkscrew seen by the spinning plasma moves at {d:.0} km/s (ions ~{d:.0} km/s)\n", .{ pattern / 1e3, @sqrt(tk * 1e3 * plant.e_charge / (2 * plant.amu)) / 1e3 });
    }
    var plug_pfrac: f64 = 0;
    var plug_power: f64 = 0;
    if (ra.eplug_kv > 0) {
        const tj = tk * 1e3 * plant.e_charge;
        const n_real = ra.beta * b0 * b0 / (2 * plant.mu0) / (2 * tj);
        const bp = spin.plugField(sim);
        const rp = sim.radius * @sqrt(sim.b0 / bp);
        const pc = plant.plugCost(n_real, tk, ra.eplug_kv * 1e3, bp, rp, 2 * sim.eplug_w, ra.barrier);
        plug_power = pc.power;
        plug_pfrac = pc.pressure_frac;
        std.debug.print("          electric plug {d:.0} kV ({d:.1}x the ion heat), {d:.1} m past each squeeze, field there {d:.1} T\n", .{ ra.eplug_kv, ra.eplug_kv / tk, sim.eplug_z, bp });
        std.debug.print("          to hold it: plug plasma {d:.1}x denser than the main plasma, pressure {d:.0}% of its magnet's\n", .{ pc.ratio, 100 * pc.pressure_frac });
        if (ra.barrier > 0) {
            std.debug.print("          power to hold both plugs: {d:.1} MW (thermal barrier; hot-electron heating not counted, so this is a floor)\n", .{pc.power / 1e6});
        } else {
            std.debug.print("          power to hold both plugs: {d:.1} MW (simple plug, no thermal barrier)\n", .{pc.power / 1e6});
        }
    }
    var rf_power: f64 = 0;
    if (ra.rf_kvm > 0) {
        // energy per simulated ion per second, times all the real ions
        const per_ion = r.rf_work / (@as(f64, @floatFromInt(sim.ions)) * sim.t_end);
        const tj = tk * 1e3 * plant.e_charge;
        const n_real = ra.beta * b0 * b0 / (2 * plant.mu0) / (2 * tj);
        rf_power = per_ion * n_real * std.math.pi * 0.09 * 10;
        std.debug.print("          radio wave {d:.0} kV/m at {d:.1} MHz, tuned to {d:.1} T just inside each squeeze\n", .{ ra.rf_kvm, r.rf_omega / (2 * std.math.pi) / 1e6, ra.rf_res * b0 * ra.mirror });
        std.debug.print("          power it puts into the plasma: {d:.1} MW (tuned to deuterium only)\n", .{rf_power / 1e6});
    }
    if (ra.gate_t > 0) {
        std.debug.print("          field gate {d:.1} m behind each squeeze: {d:.0} T sideways across the centre line\n", .{ sim.gate_z, ra.gate_t });
        std.debug.print("          ions that hit a gate loop: {d} of {d}\n", .{ r.lost_ring, sim.ions });
    }
    if (ra.cells > 0) {
        const vth = @sqrt(tk * 1e3 * plant.e_charge / (2 * plant.amu));
        std.debug.print("          row of bumps: {d} pockets, {d:.1} m each, field dips to {d:.0}% of the squeeze\n", .{ ra.cells, ra.cell_len, 100 * ra.cell_dip });
        std.debug.print("          distance an ion flies between collisions: {d:.1} m here (sim)\n", .{vth / nu_sim});
    }
    std.debug.print("          ions last {d:.1} collision times once the first rush is over\n\n", .{held});

    std.debug.print("  where the losses come from (starting distance from the centre line):\n", .{});
    for (0..5) |b| {
        const lo = 0.6 * 0.3 * @as(f64, @floatFromInt(b)) / 5 * 100;
        const hi = 0.6 * 0.3 * @as(f64, @floatFromInt(b + 1)) / 5 * 100;
        const frac = if (r.started_in_band[b] == 0) 0 else @as(f64, @floatFromInt(r.lost_in_band[b])) / @as(f64, @floatFromInt(r.started_in_band[b]));
        var bar: [40]u8 = undefined;
        const nbar: usize = @intFromFloat(@round(frac * 40));
        @memset(bar[0..nbar], '#');
        std.debug.print("    {d:>4.1}-{d:>4.1} cm  lost {d:>3.0}%  {s}\n", .{ lo, hi, 100 * frac, bar[0..nbar] });
    }
    std.debug.print("\n", .{});

    const pl = plant.Plant{
        .b0 = b0,
        .t_kev = tk,
        .beta = ra.beta,
        .volts = sim.volts,
        .loss_in_collision_times = held,
        .gas_density = ra.gas,
        .rf_power = rf_power,
        .plug_power = plug_power,
        .shear_p = ra.shear_p,
        .still_frac = ra.still_frac,
        .mirror = ra.mirror,
        .plate_ratio = b_in / sim.b_plate,
        .recycle = ra.recycle,
        .blanket_k = ra.blanket_k,
    };
    const rep = plant.evaluate(pl);

    std.debug.print("  step 2: the plasma\n", .{});
    std.debug.print("    density            {e:.2} ions/m^3  (pressure {d:.0}% of the magnet's)\n", .{ rep.density, ra.beta * 100 });
    std.debug.print("    volume             {d:.2} m^3\n", .{rep.volume});
    std.debug.print("    collision time     {d:.2} ms\n", .{rep.collision_time * 1e3});
    std.debug.print("    ions held for      {d:.1} ms\n", .{rep.confinement * 1e3});
    const vth_real = @sqrt(tk * 1e3 * plant.e_charge / (2.5 * plant.amu));
    std.debug.print("    distance an ion flies between collisions (real): {d:.0} m\n\n", .{vth_real * rep.collision_time});

    std.debug.print("  step 3: power (MW)\n", .{});
    std.debug.print("    fusion out                 {d:>10.1}\n", .{mw(rep.fusion)});
    std.debug.print("      stays in as helium heat  {d:>10.1}\n", .{mw(rep.helium_heat)});
    std.debug.print("    lost to leaks              {d:>10.1}\n", .{mw(rep.leak_heat)});
    std.debug.print("    lost to radiation          {d:>10.1}\n", .{mw(rep.radiation)});
    std.debug.print("    outside heating needed     {d:>10.1}\n", .{mw(rep.heating_needed)});
    std.debug.print("    spin drive (leaks)         {d:>10.1}\n", .{mw(rep.spin_drive)});
    if (plug_power > 0) std.debug.print("    holding the plugs          {d:>10.1}\n", .{mw(plug_power)});
    std.debug.print("    spin-up of recycled gas    {d:>10.1}   {d:.0}% of escaping ions come back as gas at the plate\n", .{ mw(rep.recycle_drive), ra.recycle * 100 });
    std.debug.print("    spin drive (gas drag)      {d:>10.1}   gas {e:.0} atoms/m^3, gets {d:.2} mm in\n", .{ mw(rep.gas_drag), ra.gas, rep.gas_depth * 1e3 });
    std.debug.print("    Q (fusion / power put in)  {d:>10.3}\n", .{rep.q_plasma});
    std.debug.print("    gas: only gas at the main plasma's edge counts; end-box gas (cold walls) does not.\n", .{});
    std.debug.print("    main-edge gas allowed for drag under 10% of fusion: {e:.1} atoms/m^3\n\n", .{plant.gasAllowed(pl, 0.1)});

    std.debug.print("  step 4: spin speed checks\n", .{});
    std.debug.print("    edge speed         {d:.0} km/s\n", .{rep.edge_speed / 1e3});
    std.debug.print("    vs. ripple speed   {d:.2}x  (above ~1, the spin outruns the field's ability to hold it)\n", .{rep.edge_speed / rep.alfven_speed});
    std.debug.print("    vs. sound speed    {d:.1}x  (several x is the target for a tall hill)\n\n", .{rep.edge_speed / rep.sound_speed});

    std.debug.print("  step 5: the whole plant (MW)\n", .{});
    std.debug.print("    blanket (k = {d:.2}) multiplies neutron energy {d:.1}x\n", .{ ra.blanket_k, rep.blanket_mult });
    std.debug.print("    total heat                 {d:>10.1}\n", .{mw(rep.heat_total)});
    std.debug.print("    electricity made           {d:>10.1}\n", .{mw(rep.electric_gross)});
    std.debug.print("    electricity fed back in    {d:>10.1}\n", .{mw(rep.electric_recirc)});
    std.debug.print("    net to the grid            {d:>10.1}\n\n", .{mw(rep.electric_net)});

    const need = plant.breakEvenConfinement(pl);
    if (std.math.isInf(need)) {
        std.debug.print("  Even perfect confinement doesn't break even with these settings (gas drag or radiation too high).\n\n", .{});
    } else {
        std.debug.print("  Break even needs ions held ~{d:.0} collision times; this design gets {d:.1} ({d:.0}x short).\n\n", .{ need, held, need / held });
    }
    {
        var checks: [6]plant.Check = undefined;
        // fastest plasma meets the plate at the spinning core's edge, spread out by the fan
        const plate_edge = spin.peakSpeed(sim) * @sqrt(sim.b0 / sim.b_plate);
        plant.stability(.{ .plant = pl, .plate_edge_speed = plate_edge, .plug_pressure_frac = plug_pfrac }, &checks);
        std.debug.print("  step 6: stability checklist (rules of thumb; margin above 1 = safe side)\n", .{});
        std.debug.print("    {s:<20} {s:>8}  {s}\n", .{ "check", "margin", "what it compares" });
        for (checks) |c| {
            const tag: []const u8 = if (c.soft) "cost" else if (c.margin >= 1.4) "ok" else if (c.margin >= 1) "close" else "FAILS";
            if (std.math.isInf(c.margin)) {
                std.debug.print("    {s:<20} {s:>8}  {s}\n", .{ c.name, "-", c.note });
            } else {
                std.debug.print("    {s:<20} {d:>8.2}  {s:<6} {s}\n", .{ c.name, c.margin, tag, c.note });
            }
        }
        std.debug.print("\n", .{});
    }
    // ---- electron heat sweep (ion confinement from the run above stays the same)
    if (ra.eplug_kv > 0) {
        std.debug.print("  step 7: electrons colder than ions (real straight machines: ~1 keV so far)\n", .{});
        std.debug.print("    {s:>6} {s:>9} {s:>8} {s:>8} {s:>9} {s:>18} {s:>7} {s:>8}\n", .{ "e heat", "density", "fusion", "ion->e", "heating", "plug", "Q", "net" });
        const te_self = plant.selfElectronHeat(pl);
        const tes = [_]f64{ 1, 2, 5, 10, te_self, tk };
        const bp = spin.plugField(sim);
        const rp = sim.radius * @sqrt(sim.b0 / bp);
        for (tes) |te| {
            var q = pl;
            q.te_kev = te;
            q.plug_power = 0;
            const r0 = plant.evaluate(q);
            const simple = plant.plugCostTe(r0.density, tk, te, ra.eplug_kv * 1e3, bp, rp, 2 * sim.eplug_w, 0);
            const barrier = plant.plugCostTe(r0.density, tk, te, ra.eplug_kv * 1e3, bp, rp, 2 * sim.eplug_w, 1);
            const use_simple = simple.pressure_frac < 0.5 and simple.power < barrier.power;
            const pc = if (use_simple) simple else barrier;
            q.plug_power = pc.power;
            const rr = plant.evaluate(q);
            var buf: [32]u8 = undefined;
            const plug_txt = std.fmt.bufPrint(&buf, "{s} {d:.1} MW", .{ if (use_simple) "simple" else "barrier", pc.power / 1e6 }) catch "?";
            std.debug.print("    {d:>4.0}keV {e:>9.2} {d:>7.1}M {d:>7.1}M {d:>8.1}M {s:>18} {d:>7.3} {d:>7.1}M{s}\n", .{
                te, rr.density, mw(rr.fusion), mw(rr.ion_to_electron), mw(rr.heating_needed), plug_txt, rr.q_plasma, mw(rr.electric_net),
                if (rr.electron_surplus > 0) "  (electrons self-heat past this)" else "",
            });
        }
        std.debug.print("    M = MW. Ion heat stays {d:.0} keV; colder electrons mean more density at the same pressure,\n    but they drain heat from the ions and can't hold a simple plug's voltage.\n", .{tk});
        std.debug.print("    Left alone, electrons settle at {d:.1} keV: what they get from ions and helium balances\n    what they lose leaking out with the ions.\n", .{te_self});
        // Cold electrons boiled off the plate stream back in along the field lines and
        // cool the plasma. Field lines spreading out a lot before the plate (end field /
        // plate field above ~ sqrt(ion mass / electron mass) ~ 68) shut that off.
        const expansion = b0 * ra.mirror / sim.b_plate;
        std.debug.print("    plate expansion (squeeze field / plate field): {d:.1}  vs ~68 needed to keep plate electrons out ({s})\n\n", .{ expansion, if (expansion >= 68) "ok" else "FAILS: plate electrons will cool the plasma" });
    }
    std.debug.print("  Still not modelled: instabilities (only the speed checks above), the plasma's\n  own field self-consistently, tritium supply, magnet and material damage.\n\n", .{});
}

fn reactorKinetics(io: std.Io, gpa: std.mem.Allocator, ra: ReactorArgs) !void {
    reactorBanner("POINT KINETICS");
    if (ra.rho >= 1.0) std.debug.print("  WARNING: rho >= 1$ is prompt supercritical; power rises on the prompt-neutron time scale.\n\n", .{});
    const p = kinetics.Params{ .rho_dollars = ra.rho, .t_end = ra.t_end, .feedback = ra.feedback };
    const s = try kinetics.run(gpa, p);
    defer gpa.free(s);
    std.debug.print("  step reactivity {d:.3} $  (beta = {d:.5}, Lambda = {e} s)\n", .{ ra.rho, kinetics.betaTotal(), p.gen_time });
    std.debug.print("  feedback        {s}  (alpha {d:.1} pcm/K, tau {d:.1} s)\n\n", .{ if (ra.feedback) "on" else "off", p.alpha * 1e5, p.tau });
    if (ra.rho > 0 and ra.rho < 1) std.debug.print("  inhour stable period (no feedback): {d:.2} s\n", .{kinetics.inhourPeriod(ra.rho, p.gen_time)});
    if (ra.feedback) std.debug.print("  feedback equilibrium power:         {d:.4}\n", .{kinetics.feedbackEquilibrium(p)});
    std.debug.print("\n  {s:>8} {s:>12} {s:>10} {s:>10}\n", .{ "t (s)", "P / P0", "rho ($)", "dT (K)" });
    const marks = [_]f64{ 0, 0.1, 0.5, 1, 2, 5, 10, 20, 30, 60, 120 };
    for (marks) |tm| {
        if (tm > ra.t_end + 1e-9) break;
        const idx: usize = @intFromFloat(@round(tm / ra.t_end * @as(f64, @floatFromInt(p.samples))));
        const e = s[idx];
        std.debug.print("  {d:>8.2} {d:>12.4} {d:>10.4} {d:>10.2}\n", .{ e.t, e.p, e.rho_dollars, e.dtemp });
    }
    std.debug.print("\n  Prompt jump, then delayed neutrons set the pace; negative temperature\n  feedback pulls reactivity back toward zero and power levels off.\n\n", .{});

    const t = try gpa.alloc(f64, s.len);
    defer gpa.free(t);
    const pw = try gpa.alloc(f64, s.len);
    defer gpa.free(pw);
    const rh = try gpa.alloc(f64, s.len);
    defer gpa.free(rh);
    for (s, 0..) |e, i| {
        t[i] = e.t;
        pw[i] = e.p;
        rh[i] = e.rho_dollars;
    }
    const subtitle = try std.fmt.allocPrint(gpa, "step {d:.2} $, feedback {s}", .{ ra.rho, if (ra.feedback) "on" else "off" });
    defer gpa.free(subtitle);
    const svg = try reactor_svg.render(gpa, .{
        .title = "Power transient after a reactivity step",
        .subtitle = subtitle,
        .x_label = "time (s)",
        .y_label = "relative",
        .x = t,
        .series = &.{
            .{ .name = "power P / P0", .color = reactor_svg.blue, .y = pw },
            .{ .name = "net reactivity ($)", .color = reactor_svg.orange, .y = rh },
        },
        .y_min = 0,
    });
    defer gpa.free(svg);
    try writeAndOpen(io, gpa, "reactor-kinetics.svg", svg, ra.open_it);
}

pub fn main(init: std.process.Init) void {
    var args = init.minimal.args.iterate();
    _ = args.skip();

    header();

    const command = args.next() orelse {
        help();
        return;
    };

    if (std.mem.eql(u8, command, "help")) {
        help();
    } else if (std.mem.eql(u8, command, "info")) {
        info();
    } else if (std.mem.eql(u8, command, "science")) {
        science();
    } else if (std.mem.eql(u8, command, "catalogue")) {
        catalogue();
    } else if (std.mem.eql(u8, command, "constants")) {
        printConstants();
    } else if (std.mem.eql(u8, command, "dataset")) {
        dataset(init.io, init.gpa) catch |err| fail(err);
    } else if (std.mem.eql(u8, command, "analyze")) {
        analyze(init.io, init.gpa, args.next() orelse default_dataset) catch |err| fail(err);
    } else if (std.mem.eql(u8, command, "observe")) {
        const name = args.next() orelse {
            std.debug.print("Usage: origin observe <particle>\n", .{});
            return;
        };

        if (particles.find(name)) |p| {
            observe(p);
        } else {
            std.debug.print("Unknown particle: {s}\n", .{name});
        }
    } else if (std.mem.eql(u8, command, "display")) {
        display(init.io, init.gpa, args.next() orelse "Zmumu", args.next()) catch |err| fail(err);
    } else if (std.mem.eql(u8, command, "generations")) {
        generationsReport();
    } else if (std.mem.eql(u8, command, "universality")) {
        universalityReport();
    } else if (std.mem.eql(u8, command, "export")) {
        std.debug.print("\n========================================\n          DATASET EXPORT\n========================================\n\n", .{});
        export_.run(init.io, init.gpa) catch |err| fail(err);
    } else if (std.mem.eql(u8, command, "majorana")) {
        majoranaReport();
    } else if (std.mem.eql(u8, command, "charge")) {
        chargeReport();
    } else if (std.mem.eql(u8, command, "weak")) {
        weakReport(init.io, init.gpa, &args) catch |err| fail(err);
    } else if (std.mem.eql(u8, command, "pixel")) {
        pixelPage(init.io, init.gpa, &args) catch |err| fail(err);
    } else if (std.mem.eql(u8, command, "photo")) {
        photoReport(&args);
    } else if (std.mem.eql(u8, command, "possibility")) {
        possibilityPage(init.io, init.gpa, &args) catch |err| fail(err);
    } else if (std.mem.eql(u8, command, "structure")) {
        structurePage(init.io, init.gpa, &args) catch |err| fail(err);
    } else if (std.mem.eql(u8, command, "app")) {
        app(init.io, init.gpa, &args) catch |err| fail(err);
    } else if (std.mem.eql(u8, command, "chart")) {
        chart(init.io, init.gpa, &args) catch |err| fail(err);
    } else if (std.mem.eql(u8, command, "project")) {
        projectReport(&args);
    } else if (std.mem.eql(u8, command, "record")) {
        recordRun(init.io, init.gpa, &args) catch |err| fail(err);
    } else if (std.mem.eql(u8, command, "lepton")) {
        leptonReport(&args);
    } else if (std.mem.eql(u8, command, "lattice3")) {
        lattice3Report(&args);
    } else if (std.mem.eql(u8, command, "clocks")) {
        clocksReport(&args);
    } else if (std.mem.eql(u8, command, "engine")) {
        engineReport(&args);
    } else if (std.mem.eql(u8, command, "reactor")) {
        reactorReport(init.io, init.gpa, &args) catch |err| fail(err);
    } else if (std.mem.eql(u8, command, "koide")) {
        koideReport();
    } else {
        std.debug.print("Unknown command: {s}\n", .{command});
        help();
    }
}
