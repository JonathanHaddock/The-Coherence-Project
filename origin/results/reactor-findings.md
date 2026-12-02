# Spinning straight-tube hybrid: findings so far

Raw outputs for every table are in `reactor-runs/`. All runs are deterministic; rerun the command shown to reproduce.

## Current design

Straight tube 10 m long, 0.3 m plasma radius, 3 T middle, 15 T squeezes. Electric plug (~40 kV, 2x ion heat) just
past each squeeze. Gentle sheared spin (outer layers faster, 3% of the ripple-speed limit, ~5 kV). Field lines fan
out 75x into cold-walled end boxes with the plate in the weak field. Thorium salt blanket around the middle.
Ions and electrons at 20 keV.

    origin reactor plant simnu=5 us=400 gas=5e12 tk=20 eplug=40 shear=6 spincap=0.03 plate=fixed

| | |
|---|---|
| Ions held | 16.6 collision times |
| Plasma Q | 0.40 |
| Net electricity | +29 MW |
| Stability checklist | all pass; gas runaway 1.27 (close) |

Plasma Q < 1: the blanket (assumed 14.6x energy multiplication, k = 0.7) carries the plant. Not yet calculated.

## What each step showed

1. Spin alone cannot hold the plasma once capped at the speed experiments never exceed.
2. Every magnetic fix for straight-moving ions failed at realistic collision rates (ring, gate, squiggles, pockets,
   radio wave, helical squeeze); they only worked through collisions a hot plasma lacks.
3. An electric plug at 2x ion heat closes the centre-line leak (71% -> 6% lost from the centre band).
4. Uniform spin fails the bulging check; outer layers spinning faster passes it.
5. Gas runaway (`reactor civ`): starts ~5x the gas threshold speed, violent at 30x; with gas release that responds
   to electron heat, even a 5% share runs away at 30x. Fix: much slower spin, not a still outer layer.
6. Cold electrons would sink the plant (1 keV: -1,356 MW); left alone they settle at the ion heat because the plug
   holds ions ~100x longer than the Russian machine.
7. Field-line simulation (`reactor fieldline`), below.

## Field-line electron simulation

    origin reactor fieldline flsteps=150000 expansion=30

Benchmark (30x fan, no plate emission), T = source electron heat:

| | origin | Russian machine (measured) |
|---|---|---|
| Voltage drop middle -> plate | 4.6 T | 4.6 T |
| Drop across the fan | 2.85 T | 2.6-3.1 T |
| Energy per escaping pair | 8.8 T | 6.3 T (theory ~8) |

Fan size: energy per pair 12.3 T (none), 10.5 T (3x), 9.5 T (10x), 8.8 T (30x).

Plate emission (cold electrons knocked out per hit): 0 / 0.8 / 1.2 / 2.0 gives 8.8 / 9.0 / 9.0 / 8.9 T per pair
with a 30x fan; no collapse of the voltage layer at the plate.

Reading: the ends do not cap electron heat in this model at any heat; the ~1 keV record in real machines looks like
a heating-power limit.

Limits: ions 100 electron masses (fan threshold ~10x here vs ~43-68x real); middle electron heat held at the
source value by collisions; one field line, no 2-D/3-D effects; plate yields are a tested range, not a material.

## Open items

- Blanket multiplication: calculate with origin's fission solver instead of assuming 14.6x.
- Bulging: replace the rule of thumb with a growth-rate solver, benchmarked on the Maryland results.
- Plug cost: benchmark against published plug heating powers.
- Field-line runs at heavier ion mass; middle electron heat free to drop.

## Field-line simulation, energy-conserving version (Dec 2026)

The push was rewritten to conserve energy (see README). The earlier 4.6 T match was partly numerical heating.
Light ions (100x), held electron heat, 30x fan: total drop 3.1 T, 5.7 T per pair (measured 6.3 T); halving the
step size changes these by under 5%.

Heavier ions (400x), middle electron heat free, 30,000 steps of 0.8:

| Fan | Plate electrons per hit | Middle electron heat | Energy per pair (middle heat units) | Plate electrons back in |
|---|---|---|---|---|
| none | 0 | 0.55 | 8.5 | - |
| none | 1.2 | 0.52 | 9.1 | 13% |
| 60x | 0 | 0.48 | 9.3 | - |
| 60x | 1.2 | 0.46 | 10.1 | 44% |

Reading: plate emission at 1.2 per hit cools the middle ~4-5% and raises loss per pair ~7-8%, with or without a
fan; no collapse. The fan did not help in this model (more plate electrons got back in with it), which disagrees
with the expected threshold (~20x for 400-mass ions); unresolved.
