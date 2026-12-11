// Cage check: how fragile are published Tc predictions for normal-pressure cages?
// Uses the lab's Allen-Dynes (tc.js). Inputs are each paper's own numbers.
// Where omega_log isn't published, it is backed out so Allen-Dynes reproduces the paper's Tc at mu* 0.10.
// Then Tc is re-run at mu* 0.13 and 0.16 (the range papers themselves use).
const T = require("../../tc.js");
const rows = [
  // name, family, lambda, Tc_paper (mu* 0.10), omega_log if published (K), source
  ["SrPbB6C6", "boron-carbon", 1.40, 49, 417, "arXiv 2210.05042"],
  ["BaPbB6C6", "boron-carbon", 1.28, 54, 400, "arXiv 2210.05042"],
  ["Rb0.5Sr0.5B3C3", "boron-carbon", 2.06, 78, null, "arXiv 2108.11026"],
  ["KPbB6C6", "boron-carbon", 2.67, 88, null, "arXiv 2210.05042"],
  ["Mg2IrH6 (lambda 2.3)", "hydrogen", 2.3, 160, null, "arXiv 2310.07562"],
  ["Mg2IrH6 (lambda 2.5)", "hydrogen", 2.5, 175, null, "arXiv 2310.07562"],
];
function backOut(lam, tc, mu) { // omega_log so that Allen-Dynes gives tc
  let lo = 1, hi = 1e5;
  for (let i = 0; i < 200; i++) { const m = Math.sqrt(lo * hi); if (T.allenDynes(lam, m, mu) > tc) hi = m; else lo = m; }
  return Math.sqrt(lo * hi);
}
console.log("compound\tfamily\tlambda\tTc_paper\tomega_log_K\tomega_source\tAD_mu0.10\tAD_mu0.13\tAD_mu0.16\tsource");
for (const [n, f, lam, tc, w, src] of rows) {
  const wl = w ?? backOut(lam, tc, 0.10);
  const ad = [0.10, 0.13, 0.16].map(mu => T.allenDynes(lam, wl, mu).toFixed(1));
  console.log([n, f, lam, tc, wl.toFixed(0), w ? "published" : "backed out", ...ad, src].join("\t"));
}
