# ORIGIN

A terminal particle observation engine written in Zig (0.17). It is the
computational side of The Coherence Project: it tests the Koide relation
behind `../Lepton coherence` and analyses real collider data from CERN.

![Dimuon mass spectrum](results/Dimuon_DoubleMu-mass.svg)

## Quick start

Run everything from this `origin/` folder.

```sh
zig build                 # binary at zig-out/bin/origin
zig build test            # unit tests
scripts/fetch.sh          # download CMS open data (~20 MB) into data/raw/
zig-out/bin/origin dataset
zig-out/bin/origin analyze
```

## Commands

| Command | What it does |
|---|---|
| `info` | System and module status |
| `catalogue` | The 12 registered particles: leptons, quarks, hadrons, photon |
| `constants` | CODATA physical constants |
| `observe <particle>` | Mass, charge, class (name or symbol, any case) |
| `koide` | Koide Q, organizational coordinate D and equilibrium Omega per family; normal and inverted neutrino scans; all 336 signed-root fermion triplets ranked by closeness to 2/3 |
| `dataset` | Verifies each downloaded dataset against its published size and adler32 checksum, and counts events |
| `analyze [dataset]` | Dimuon invariant-mass spectrum; finds phi, J/psi, psi(2S), Upsilon, Z and compares with PDG masses. Writes CSV and SVG to `results/` |
| `display [dataset] [event]` | Transverse event display with muon tracks bent by the CMS magnetic field. Writes SVG to `results/` |
| `project [a b c]` | Splits a 3-vector between the identity projector J/3 and the differentiation projector I - J/3. With no arguments: masses, plus PMNS and CKM mixing (no mass) |
| `chart [a b c]` | Draws the triangle and D-axis charts (mass-free) to `results/` and opens them; optional vector is highlighted. `--no-open` to skip opening |
| `weak` | Tests the weak mixing angle: solves for the angle where charged leptons carry exactly 1/3 projection, compares with measured definitions, draws and opens the chart |
| `charge` | Neutrino charge test: derives the B - L charge shift eps allowed with right-handed neutrinos, checks neutrality relations, and converts published limits to bounds on eps |
| `majorana` | Majorana test: effective Majorana mass band for both orderings over all phases, compared with KamLAND-Zen, LEGEND-1000 and nEXO |
| `export` | Writes derived datasets to `datasets/` with a checksummed manifest: per-event dilepton table (160,000 rows, regenerated, not committed), Z -> ee vs Z -> mumu spectra and summary, selection table |
| `universality` | Lepton universality: ORIGIN's Z peak comparison, the CMS efficiency-corrected ee/mumu ratio, and LEP partial widths |
| `generations` | Mass within an entity: Brannen parameters (mu, A, delta) per entity, Koide tau prediction vs measurements, delta vs 2/9 |
| `app` | Opens ORIGIN Explorer in the browser: sliders and presets for your own vector, live triangle and D axis, hover details, data table |
| `science` | Unit system demo |

Datasets: `Zmumu`, `Jpsimumu`, `Ymumu`, `Dimuon_DoubleMu` (default for `analyze`), and `Zee` (Z -> ee).

## Reactor design module

A teaching-grade reactor physics workbench under `src/reactor/`.

| Command | What it does |
|---|---|
| `reactor materials` | Two-group cross-section sets (lwr fuel, water, graphite), with k_inf and migration area |
| `reactor core [geom=slab\|cyl\|sphere] [fuel=cm] [refl=water\|graphite\|none] [rt=cm]` | Two-group finite-volume diffusion, power iteration for k_eff; reactivity, leakage, power peaking. Writes `results/reactor-core.svg` (fast/thermal flux and power) |
| `reactor critical [geom=..] [refl=..] [rt=cm]` | Bisection for the critical fuel size, reflected and bare; reflector savings |
| `reactor lattice [rods=out\|all\|center\|ring\|checker] [fuel=cm] [refl=..] [rt=cm] [cell=cm]` | 2D quarter-core two-group diffusion (SOR inner solve) with 20 cm assemblies and control-rod channels. Reports k_eff with rods in and out, rod worth in pcm and dollars, power peaking. Writes `results/reactor-lattice-<rods>.svg` heat maps of thermal flux and power |
| `reactor lattice ... h=cm ins=0..1 boron=ppm` | `h` > 0 makes the core 3D with 20 cm axial reflectors; rods enter from the top to fraction `ins` of the height. Prints axial power and axial offset; SVG shows horizontal and vertical slices. `boron` adds soluble boron (about 7 pcm/ppm) |
| `reactor boron [rods=..] [h=cm] [ins=..]` | Bisection for the critical boron concentration, plus boron worth |
| `reactor kinetics [rho=$] [t=s] [feedback=on\|off]` | Point kinetics, six delayed groups (Keepin U-235), lumped fuel-temperature feedback. Inhour period and feedback equilibrium for comparison. Writes `results/reactor-kinetics.svg` |

Cross sections are illustrative textbook values, not from any real design. Tests check the 1D and 2D solvers
against the analytic bare-slab and bare-square buckling results, the kinetics against the inhour equation, and the
feedback run against its analytic equilibrium.

### Spinning straight tube (fusion)

`reactor spin` models a straight fusion tube with the field squeezed at both ends and the plasma spun around the
centre line by a voltage from axis to edge. The spin flings ions outward, and because field lines bulge in the
middle and pinch at the ends, outward also means toward the middle: the spin acts like gravity plugging the ends.
It follows 600 deuterons with a deterministic collision scrambler and compares four voltages (0, 1/4, 1/2 and the
full `kv=`), printing how many ions are still held and the height of the spin "hill" they must climb to escape.
Ions don't act on the field or on each other, and the instabilities that cap real spin speed are not modelled.

It then checks the end plate: concentric rings that carry the voltage to the plasma. It reports each gap's field
and the voltage where the outer gap arcs (`gap=` kV/mm, `rings=`), plus the soft limit where spinning plasma
sweeping through gas near the plate starts spending its energy ionizing that gas. A squeeze scan shows the
trade-off: harder squeezing shrinks the plate, so the arc-limited spin hill peaks at a squeeze of 2.

`reactor fan` tests the way out: past the squeeze, field lines fan out to a weak field (`fan=` tesla, default
0.2) so the plate can be wide and hold far more voltage. It runs a 10 m, 3 T tube with 10 keV deuterons three
ways: no spin, plate at the squeeze, and plate in the fan, each spinning case at its own arc limit.

`reactor plant` does the power bookkeeping for the whole hybrid. It runs the fan design, measures how many
collision times ions last, sorts losses by distance from the centre line, then turns that into watts: fusion
burn, helium heating, leak and electron losses, radiation, spin drive, drag from neutral gas at the edge
(`gas=` atoms/m^3), spin speed checks, and a thorium blanket (`k=`). It reports Q, net electricity, and how
much better confinement would need to be to break even. Many inputs are illustrative; the output says which.

`plug=` adds a ring blocker: a small superconducting loop (`ring=` cm radius) on the centre line in the mouth of
each squeeze, adding `plug=` tesla at its centre. It targets the centre-line leak without squeezing the whole
tube harder. The field is the exact field of a current loop; ions that hit the ring's housing are counted.

`cells=` puts a row of bumps after the main squeeze: short pockets (`cell=` m long) where the field dips to
`dip=` times the squeeze peak. `simnu=` (kHz) sets the sped-up collision rate used in the particle run; lower it
to check whether a result holds as collisions get closer to the real, much rarer rate.

`helix=` adds a helical squeeze inside the first pocket (`cells=1`): a corkscrew ripple in the field that the
spinning plasma sees as moving, like a screw pump. `hm=` lobes, `hl=` twist length (m), `hs=` handedness.
`gate=` (two upright loops behind each squeeze) and `rf=`/`res=` (a radio wave tuned to the ions' spiral rate)
are also available.

`eplug=` (kV) adds an electric plug: a voltage bump just past each squeeze that turns ions back along the field
whatever way they move. Its holding power is estimated for a simple plug (density piled up in the plug) or, with
`barrier=` (plug-to-main density ratio), a thermal-barrier plug whose hot-electron heating is not counted (a floor).
`spincap=` caps the spin so the edge never exceeds that fraction of the speed at which ripples run along the field;
experiments found rotation never beats that speed. Gas now counts only at the main plasma's edge (`gas=`), not in
the cold end boxes.

`reactor plant` now ends with a stability checklist: rules of thumb from experiments and theory, each reported as
a margin (above 1 = safe side), not a simulation. It covers sideways bulging vs. spin shear, spin speed, plasma
pressure, fast-ion ripples, plug pressure, and gas ionization at the plate edge. `shear=` sets the spin profile
(1 = every layer turns together; above 1 the outer layers spin faster, which is what suppresses bulging).

When the spin is capped, `plate=auto` (default) moves the end plate to the strongest field that can still hold
the spin voltage, keeping the plate as small as possible. Gas made at the plate (`recycle=` share of escaping ions
that come back as gas) is now a power cost: those atoms are re-ionized and must be spun up to the plate's speed.

### Gas-speed runaway (particle simulation)

`reactor civ` simulates a small patch at the plasma edge particle by particle: gas streams through magnetized
plasma, fast electrons ionize it, and the new ions are swept into the plasma. The electric field is solved from
the particles each step. It sweeps gas speed from 0.5x to 30x the threshold and reports whether ionization runs
away (rate rising over the run) and what share of the new ions' energy ends up in electrons. Compromises: light
ions (`mi=`, default 100 electron masses), sped-up ionization (`kion=`), one dimension. Results get stronger as
`mi=` rises toward real deuterium, so treat light-ion runs as a lower bound.

`desorb=` lets the gas supply respond: that share of the gas comes from electron heat hitting the plate (the rest
is fixed recycling, pumped by the cold walls). At 30x the threshold, any heat-driven share (even 5%) runs away; at
10x, 50% stays mild. `reactor plant` now checks the fastest plasma speed at the plate against 10x the threshold.
`still=` leaves the outermost share of the plasma unspun (outer rings at one voltage).

Electron heat is now its own number. `reactor plant` (with a plug) ends with an electron sweep: density at fixed
pressure, heat ions hand to electrons, plug cost at each electron heat (simple plug, or a thermal-barrier plug
whose microwave-heated electrons are now counted), the electron heat the plasma settles at on its own, and a
check that field lines spread out enough before the plate (~68x) to keep cold plate electrons from streaming in.

### Electrons along a field line

`reactor fieldline` follows ions and electrons along one field line, from the middle through the squeeze and the
fan to the plate, with the electric field solved from the particles. Collisions keep the middle at the source
electron heat. The plate can bounce electrons back (`backscatter=`) and knock out cold ones (`yield=`; at or above
1 the voltage layer at the plate could collapse). Benchmark with a 30x fan and no plate emission: total voltage drop
4.6 T and 2.85 T in the fan (measured on the Russian machine: 4.6 T and 2.6-3.1 T), 8.8 T per ion-electron pair
(measured 6.3, theory ~8). Ions are 100 electron masses, so the "enough fan" line is ~10x here instead of ~43-68x.

`mi=` sets the ion mass and `freete=on` lets middle electrons share energy among themselves instead of being held
at the source heat. The particle push conserves energy: particles move with the average of old and new speed, feel
the field averaged along their actual path, carry current along that same path, and the field and particles are
iterated each step until they agree. A test checks total energy over hundreds of steps (the earlier explicit push
heated electrons ~30% over a heavy-ion run; this one does not heat them).

### Design files

`reactor design <file.json>` evaluates a core described as data; `reactor optimize <file.json>` searches for a
better loading pattern and writes `results/<name>-optimized.json`. Examples are in `designs/`.

A design is a quarter-core map, one character per assembly. The last row is the centre row and the first column
the centre column, so the bottom-left symbol is the central assembly. Each symbol is defined in `legend`:

```json
"legend": {
  "H": { "mat": "lwr", "fission_scale": 1.08 },          // enrichment stand-in
  "B": { "mat": "lwr", "extra_sa2": 0.006 },             // burnable absorber stand-in
  "C": { "mat": "lwr", "rod": true },                    // control rod channel
  "W": { "mat": "water" }                                // reflector
}
```

`mat` is a built-in (`lwr`, `water`, `graphite`) or a name defined under `"materials"` with your own two-group
cross sections. Other keys: `assembly_cm`, `rod_width_cm`, `cell_cm`, `height_cm` (> 0 for 3D), `axial_reflector_cm`,
`rod_insertion` (the operating state), `boron_ppm`.

`constraints` (all optional): `k_min`, `k_max` (rods out), `peaking_max` (operating state), `shutdown_k_max`
(all rods in), `rod_worth_min_dollars`, `axial_offset_abs_max` (3D). Each is reported PASS or FAIL.

`optimize`: `objective` (`peaking`, `fuel` = least excess reactivity above `k_min`, or `neg_k`), `swappable`
symbols, `max_passes`. The search is deterministic steepest descent: each pass tries every swap of two different
swappable assemblies, applies the best improvement, and stops at a local optimum. Constraint violations are
penalised, so the search first drives a failing design toward feasibility.

## Data

CMS Run2011A dimuon events from [CERN Open Data record 545](https://opendata.cern.ch/record/545),
released under CC0. The list of files, sizes and checksums is in
`data/manifests/`. Downloaded files in `data/raw/` are not committed.

## Layout

```
src/science/        constants, units, particle catalogue
src/analysis/       koide, kinematics (four-vectors), spectrum (histograms, peak finding)
src/dataset/        manifest parsing, CSV event import, download verification
src/visualization/  SVG event display and mass spectrum
```
