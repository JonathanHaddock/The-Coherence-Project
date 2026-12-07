"""Blind test of the "need = balance" rule (December 7, 2026).

RULE, stated before scoring (from the user's pixel picture):
  The other side needs balance. A pattern decays faster the further its
  up/down quark count is from balanced.
  Nucleus with Z protons (uud) and N neutrons (udd):
    up = 2Z + N, down = Z + 2N, so imbalance = |down - up| = |N - Z|.
  Two readings, both fixed in advance and both reported:
    A: raw imbalance |N - Z|
    B: imbalance per particle |N - Z| / (Z + N)
  Prediction: higher score -> shorter half-life. Nothing is tuned.

Half-lives are standard textbook values (seconds). Stable nuclei are given
1e40 s so they rank as the longest. Checked with rank correlation between
score and log half-life: -1 = rule orders them perfectly, 0 = no relation,
+1 = exactly backwards.
"""
import math

Y = 3.156e7  # seconds per year
D = 86400.0
STABLE = 1e40

# name, Z, N, half-life (s), decay type
NUCLEI = [
    ("neutron", 0, 1, 879.4, "beta-"),
    ("proton (H-1)", 1, 0, STABLE, "stable"),
    ("H-3 tritium", 1, 2, 12.32 * Y, "beta-"),
    ("He-6", 2, 4, 0.807, "beta-"),
    ("Be-10", 4, 6, 1.39e6 * Y, "beta-"),
    ("C-11", 6, 5, 20.36 * 60, "beta+"),
    ("C-12", 6, 6, STABLE, "stable"),
    ("C-14", 6, 8, 5730 * Y, "beta-"),
    ("N-13", 7, 6, 9.97 * 60, "beta+"),
    ("O-15", 8, 7, 122.2, "beta+"),
    ("O-16", 8, 8, STABLE, "stable"),
    ("F-18", 9, 9, 109.8 * 60, "beta+"),
    ("Na-22", 11, 11, 2.60 * Y, "beta+"),
    ("Al-26", 13, 13, 7.17e5 * Y, "beta+"),
    ("K-40", 19, 21, 1.25e9 * Y, "beta-"),
    ("Fe-56", 26, 30, STABLE, "stable"),
    ("Co-60", 27, 33, 5.27 * Y, "beta-"),
    ("Sr-90", 38, 52, 28.8 * Y, "beta-"),
    ("I-131", 53, 78, 8.02 * D, "beta-"),
    ("Cs-137", 55, 82, 30.1 * Y, "beta-"),
    ("Pb-208", 82, 126, STABLE, "stable"),
    ("Rn-222", 86, 136, 3.82 * D, "alpha"),
    ("Ra-226", 88, 138, 1600 * Y, "alpha"),
    ("Th-232", 90, 142, 1.40e10 * Y, "alpha"),
    ("U-235", 92, 143, 7.04e8 * Y, "alpha"),
    ("U-238", 92, 146, 4.47e9 * Y, "alpha"),
    ("Pu-239", 94, 145, 2.411e4 * Y, "alpha"),
]


def ranks(xs):
    order = sorted(range(len(xs)), key=lambda i: xs[i])
    r = [0.0] * len(xs)
    i = 0
    while i < len(order):
        j = i
        while j + 1 < len(order) and xs[order[j + 1]] == xs[order[i]]:
            j += 1
        for k in range(i, j + 1):
            r[order[k]] = (i + j) / 2 + 1
        i = j + 1
    return r


def spearman(a, b):
    ra, rb = ranks(a), ranks(b)
    ma, mb = sum(ra) / len(ra), sum(rb) / len(rb)
    cov = sum((x - ma) * (y - mb) for x, y in zip(ra, rb))
    va = sum((x - ma) ** 2 for x in ra)
    vb = sum((y - mb) ** 2 for y in rb)
    return cov / math.sqrt(va * vb)


def run(label, rows):
    logt = [math.log10(r[3]) for r in rows]
    a = [abs(r[2] - r[1]) for r in rows]
    b = [abs(r[2] - r[1]) / (r[1] + r[2]) for r in rows]
    print(f"\n{label} ({len(rows)} nuclei)")
    print(f"  reading A |N-Z|        rank correlation with log half-life: {spearman(a, logt):+.2f}")
    print(f"  reading B |N-Z|/(Z+N)  rank correlation with log half-life: {spearman(b, logt):+.2f}")
    print("  (-1 = rule orders them perfectly, 0 = no relation, +1 = backwards)")


if __name__ == "__main__":
    print(f"{'nucleus':<14} {'Z':>3} {'N':>4} {'|N-Z|':>6} {'per part':>8}  {'log10 t1/2 (s)':>14}  type")
    for name, z, n, t, kind in NUCLEI:
        tl = "stable" if t == STABLE else f"{math.log10(t):.1f}"
        print(f"{name:<14} {z:>3} {n:>4} {abs(n - z):>6} {abs(n - z) / (z + n):>8.3f}  {tl:>14}  {kind}")
    run("All nuclei", NUCLEI)
    run("Beta decays and stable only (the flashes in the engine)", [r for r in NUCLEI if r[4] != "alpha"])
    run("Light nuclei only (A <= 26)", [r for r in NUCLEI if r[1] + r[2] <= 26])
