#!/bin/sh
# bond glue a 0.18 / 0.27 (same one-electron energy shift as on-site lambda 0.25 / 0.5), spin glue J 0 / 1, U 4, 4x4
cd "$(dirname "$0")/../.."
for a in 0.18 0.27; do for J in 0 1; do for sh in round lobed; do
  echo "Lx=4 Ly=4 g=0 a=$a w0=1 U=4 J=$J Nmax=4 shape=$sh"
done; done; done | xargs -P 2 -I{} sh -c 'node layer2.js {}'
