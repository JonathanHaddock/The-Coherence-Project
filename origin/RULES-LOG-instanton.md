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
