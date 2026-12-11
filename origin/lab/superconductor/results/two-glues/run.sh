#!/bin/sh
# lattice glue lambda 0 / 0.25 / 0.5 (g = sqrt(4 lambda) at w0 1), spin glue J 0 / 0.5 / 1, U 4, 4x4 square
cd "$(dirname "$0")/../.."
for J in 0 0.5 1; do
  for g in 0 1 1.414; do
    N=4; [ "$g" = "0" ] && N=0
    for sh in round lobed; do
      node layer2.js Lx=4 Ly=4 g=$g w0=1 U=4 J=$J Nmax=$N shape=$sh
    done
  done
done
