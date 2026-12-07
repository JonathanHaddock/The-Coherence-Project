# Rule log: region flash (instanton), December 7, 2026

Logged before the first run. The main rules doc (`engine-rules.txt`) lives outside the repo; copy these entries into its change log.

- **Rule choice 5, colour wheel.** The colour cells r, g, b form a three-step wheel. One step turns r→g→b. A step keeps the filled count, so charge and matter count can't change. 000 and 111 have no wheel position.
- **Rule choice 6, region.** A connected set of 2 or more pixels showing the same pattern that has a wheel position.
- **Rule choice 7, trigger.** A region flashes as one when none of its pixels is ready alone, but its conserved share summed over the region reaches the existing threshold of 3.
- **Rule choice 8, direction.** Turn the way that leaves fewer mismatched cells across the border. On a tie, turn forward.
- **Rule choice 9, effect.** Every pixel in the region turns one step. The summed share is released as the neutrino flash, memory clears, and border pixels show the new pattern to outside neighbours. The twist ledger moves by +1 or −1.
- The default is off. `engine`, `clocks` and `lattice3` are unchanged. The new command is `origin instanton [ticks] [seed]`.

## First results (logged after the run)

These are 2D runs over 2000 ticks with seeds 20261110 and 7. Raw output is in `results/instanton_*.txt`.

- **Freeze is broken.** With `one_cell` and `flip_all`, the grid without region flashes sits at 2 to 7 flashes per tick at the end, which is near frozen. With region flashes it stays at about 95 to 275 per tick and never stops.
- **Agreement goes up, not down.** It rises from 0.84–0.87 to 0.91–0.93. Regions turn as units and stay coherent.
- **Charge drift is 0 in every run**, as required.
- **`hold` barely changes.** It still sits at 0.50 agreement and doesn't organize.
- **The twist ledger is an artifact.** The net twist is large and positive, but it closely matches the number of direction ties, which are all sent forward by rule 8. The direction of twist is set by the tie rule, not by the dynamics. A rule that doesn't favour one direction on ties is needed before the twist count means anything. That's an open decision for the user.
- **Not done yet:** the weak-layer version (u, d cells), which should change matter count; and 3D.

## Dec 7, second change: tie rule and weak layer

These rules were written into the code before the run. This log entry was written after it.

- **Rule 8b replaces "tie: forward".** If both turns leave the same border mismatch, there's no need to fill, so the region doesn't flash. It keeps its memory and waits.
- **Rules 10–13, weak layer.** Each pixel gets two weak cells, u and d, kept beside the grid. A weak region is 2 or more connected pixels in the same u or d position, using the same trigger as the colour layer.
  - A weak flash swaps u and d. It also changes every pixel's colour fill count by one in the same direction: either each fills one empty cell or each empties one filled cell. The cell chosen is the one with the most conserved share, as in beta decay.
  - Direction goes the way that leaves fewer mismatched colour cells across the border. On a tie, there's no flash.
  - The change in displayed charge goes into an emitted-lepton ledger, so total charge balances.

## Results (2000 ticks, seeds 20261110 and 7)

- **Twist is fixed.** Net twist is now small, and its sign changes with the seed: +195, −184, −263, +237. Before the fix it was +7,000 to +13,000. No direction is built in anymore.
- **The freeze fix is partial.** With flip_all, region flashes keep the grid active on both seeds, at about 210 flashes per tick. With one_cell they do on seed 7 (294 per tick) but not on seed 20261110 (4 per tick). The forward-on-tie rule had been carrying some of that activity.
- **The colour layer never changes matter count.** Charge drift is 0 in every run.
- **The weak layer does change matter count**, by +118, +348, +1196 and −996 filled cells. Charge still balances in every run, with total drift 0. This is the required split: colour vacuum flashes leave matter alone, and weak vacuum flashes move it.
- **No matter excess comes out of the rules.** The sign of the matter change follows the seed, not the rules. The engine gets a matter–antimatter imbalance only by chance from the starting state. These rules don't build in a preference. Real physics needs something that favours one direction, and nothing here does.

## Dec 7, handoff mode: information passes all at once (rules 14–16)

The rules are in `src/engine/handoff.zig`, and the command is `origin handoff [ticks] [seed] [kick|all]`.

The rules were set before the first run. The all-flash start option was added after the kick start died. It changes only the starting condition, not the rules.

**Result, seeds 20261110, 7 and 42:**
- **One kick at the centre:** the activity dies within 2 to 17 ticks every time.
- **Every pixel flashes at the start:** the grid runs indefinitely, with about 95% of pixels flashing every tick. Each pixel's d→u decays come on a fixed beat: the chance is about 0 at a gap of 1 or 3 ticks, and about 0.99 at a gap of 2 or 4. Charge drift is 0.

**Conclusion:** across every version tried today, deterministic local rules on this grid make one of three things. Activity dies, the grid freezes, or the grid runs like a clock. None gives a constant chance per tick. Decay-like timing needs an input that the pixel's neighbourhood can't see or predict. That matches the user's idea that what looks random is a choice made in another reality, but the engine has no such input yet.

## Dec 7, landing room and distant partner (rules 17–18)

These rules were set before the run. The command is `origin handoff [ticks] [seed] [kick|all] [none|land|partner|land+partner]`.

- **Rule 17, landing room.** A flip can only fill a cell if some neighbour has that cell empty. This is modelled on bare rhenium-187, whose decay speeds up hugely when there's an open orbit for the electron to land in.
- **Rule 18, distant partner.** Each pixel is paired with the pixel at the opposite point of the grid. A flip only happens if that partner also differs on the same cell.

**Results, seeds 20261110 and 7:**
- **Landing room on its own:** the grid still runs like a clock, with d→u decays at gaps of 2 or 4 ticks. Odd gaps leak in a little (chance at a 3-tick gap rose from 0 to 0.03–0.11). Charge drift is 0.
- **Distant partner, with or without landing:** activity dies within 0 to 9 ticks from either start.

**Conclusion:** neither rule produces a constant chance per tick. The partner rule only blocks flips. It brings in nothing new over time, because the partner is part of the same frozen system, so it shuts the grid down. A hidden input that could give decay timing has to keep changing on its own, independently of what the neighbours do. A fixed partner inside the same grid can't do that.

## Dec 7, two grids: our space plus a black-hole surface (rules 19–24)

The rules are in `src/engine/twogrid.zig`, and the command is `origin twogrid [ticks] [seed]`.

- **Grid A** is our space, running the handoff rules. **Grid B** is the black-hole surface, running its own origin engine. B never reads A.
- **Pairing:** pixel i of A is entangled with pixel i of B from the start.
- **Fall:** when a partner in B falls, the singularity handles it on the next tick, together with everything else that fell. The A pixel then flashes. If that pixel is a down, the flash is a d→u beta decay.

**Revision, logged after the first run:** every partner fell within a few ticks, so nothing was left to measure. Two rules were added:
- **Rule 23:** a partner falls once and is gone. The test is the survival curve, meaning the chance per tick that a still-paired particle loses its partner.
- **Rule 24:** compare two versions, where any B flash counts as falling, or only a B region flash (vacuum flash) counts.

**Results, seeds 20261110 and 7, 4000 ticks:**
- **Any flash counts as falling:** nearly every partner falls within 10 ticks. That's far too fast, and it isn't decay.
- **Only vacuum flashes count:**
  - Decay spreads out over thousands of ticks.
  - Some matter persists: with the weak layer on, 144 to 232 of the 4096 particles were never triggered by the end. That's about 3 to 6%.
  - The chance per tick isn't constant. It drops from about 0.03–0.05 early to about 0.0001 late. Charge drift is 0.

**Conclusion:**
- Pairing with a black-hole surface does produce persistent matter alongside decaying matter. That fits the user's picture.
- The decay chance falls over time because grid B quiets down as it settles. Survivors are particles whose partners sit in calm patches.
- For a constant chance, the surface would have to keep falling at a steady rate forever. It needs a steady inflow, not a closed grid that settles.

## Dec 7, core share (rule 25)

The rule was set before the run. The command is `origin core [ticks] [seed]`. The share was swept over 1%, 5% and 20%, with the B surface running one_cell or flip_all plus colour and weak region flashes. Seeds were 20261110 and 7.

**Results:**
- **The decay chance still drops over time,** by 100 to 1000 times between the first ten ticks and the end of the run. The core's share is fixed, but the pool of available partners shrinks as the surface settles: by the end only about 5 to 90 of 4096 surface pixels hold any mismatch. A particle's chance per tick is the share times how often its partner is available, and availability collapses.
- **Particle types don't get distinct half-lives.** The chance per tick, grouped by a particle's starting pattern, is about the same across the eight patterns at 1% and 5%. At 20% the spread across patterns is large and changes with the seed, which points to noise rather than a real difference.
- **Some matter persists:** 12 to 831 particles, depending on the share.

**Conclusion for today:**
- Every route tried ends at the same wall: grid-only rules, handoff, landing room, the distant partner, the black-hole surface, and the core share.
- Any closed engine settles, and as it settles, whatever drives decay dies down with it.
- A constant chance per tick needs a surface that never settles: something that keeps it churning at a steady level. That's a steady inflow of new mismatch, such as new matter falling in.
- Nothing inside the current rules supplies that.

## Dec 7, steady inflow onto the surface (rule 26)

The rule was set before the run. The command is `origin core [ticks] [seed] [inflow]`. Inflow was swept over 16, 64 and 256 units per tick, with seeds 20261110 and 7.

**Results:**
- **flip_all surface, 1% core share, inflow 256:** the chance per tick across the windows was 0.0075 → 0.0056 → 0.0051 on seed 20261110 and 0.0076 → 0.0057 → 0.0052 on seed 7. That's a spread of about 1.5x on both. Every other version tried today had a spread of 100 to 1000x. It's the closest result to constant-chance decay so far, but not fully flat: the first ten ticks still run about 40% high. The same run with inflow 64 gave a spread of 1.7x on seed 20261110 and 5.2x on seed 7.
- **The one_cell surface** stays at 18 to 30x even with inflow. That display rule settles unevenly.
- **The available pool holds steady** at about 100 partners per tick with inflow, where without inflow it drained to 5–90.
- **Particle types still have the same half-life.** Rates grouped by starting pattern are about equal.

**Conclusion:**
- Steady inflow is what makes decay come close to steady. Rule-based dynamics alone, with no outside input, never got there.
- The steadiness comes from the outside source, which is a separate sequence that neither grid can read.
- Distinct half-lives for different particle types still don't appear. Something has to make some partner patterns more often available than others, and nothing in the current rules does.
