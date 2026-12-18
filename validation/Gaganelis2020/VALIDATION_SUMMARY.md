# Quantitative validation: MRMTopRC vs Gaganelis (2020)

The simple-beam and fixed-end-beam studies of Gaganelis (2020), *Ultra-light
Hybrid Concrete-Steel Beams* (Figs. 4.10–4.13), were reproduced with the
parameters reported in the reference. Section 3.2 and Table 5 of the paper report
the studies of Figs. 4.10, 4.11a and 4.12. All values below are taken from
`comparison_final.csv`.

**Common settings:** simple beam (symmetric half-model, shown mirrored to the full
beam) or fixed-end square beam, unit point load, SIMP penalization p = 3,
concrete `E_c = 1, ν_c = 0.2`, steel `E_s = 4, ν_s = 0.3` (the modulus-ratio
studies vary `E_c` and `E_s`).

**Solver settings (Version 1.2.0):** stopping test of Eq. (8) (largest density
change at most 0.01) with a limit of 500 iterations, as in the reference; phase
indicator filtered as in Eq. (4.25) of the reference (distance weights
max(0, r − Δ), no density weighting), with the radius of the density filter; phase relaxation on (default).
The relaxation is not part of the reference. Its effect is examined in
`validation/convergence/` (`convergence_5000.csv`): for the runs that met Eq. (8)
with and without relaxation, the compliance differed by less than 3.0%, except
for β = 0.1.

In the tables, *Iter.* = 500 means that the run stopped at the iteration limit;
the values are those at the limit. Items not reported by the reference are
marked `–`.

---

## Table 1. Compliance c and MOD_x — mesh and filter radius (Fig. 4.12; Fig. 3 of the paper)

| Mesh | r | c (this work) | c (Gaganelis) | Difference | MOD_x % (this / Gag.) | Iter. |
|---|---|---|---|---|---|---|
| 60×20  | 1.5 | 173.39 | 168.10 | +3.15 % | 19.72 / 19.30 | 58 |
| 120×40 | 1.5 | 160.32 | 155.70 | +2.97 % | 10.26 / 10.80 | 500 |
| 240×80 | 1.5 | 154.27 | 153.70 | +0.37 % | 8.13 / 8.80 | 500 |
| 120×40 | 3.0 | 174.79 | 171.70 | +1.80 % | 19.22 / 19.20 | 68 |
| 240×80 | 6.0 | 177.88 | 174.70 | +1.82 % | 19.67 / 19.70 | 78 |

- Compliance differs from the reference by 0.4–3.2%. At a fixed filter radius,
  mesh refinement decreases c and MOD_x; with a mesh-proportional radius, c
  increases slightly and MOD_x stays at 19.2–19.7%, as in the reference.

## Table 2. Compliance c — density filter r_x and phase filter r_ϕ (Fig. 4.13)

c (this work / Gaganelis, difference):

| r_x ＼ r_ϕ | 1.5 | 3.0 | 4.5 |
|---|---|---|---|
| **1.5** | 160.32 / 155.7 (+3.0 %) | 160.24 / 154.9 (+3.4 %) | 160.58 / 155.5 (+3.3 %) |
| **3.0** | 174.30 / 171.0 (+1.9 %) | 174.79 / 171.7 (+1.8 %) | 175.11 / 172.2 (+1.7 %) |
| **4.5** | 203.98 / 195.8 (+4.2 %) | 204.78 / 195.8 (+4.6 %) | 206.00 / 196.1 (+5.0 %) |

- c changes with the density filter radius r_x (down each column) and changes
  by less than 1% with the phase filter radius r_ϕ (along each row), as in the
  reference. This study is not reported in the paper.

## Table 3. Concrete volume fraction V_c — modulus ratio, simple beam (Fig. 4.11a; Fig. 4 of the paper)

| E_c/E_s | V_c % (this work) | V_c % (Gaganelis) | Difference | TCE % (this / Gag.) | Iter. |
|---|---|---|---|---|---|
| 1/10 | 72.75 | 74.90 | −2.15 %p | 1.52 / 0.50 | 500 |
| 1/4  | 67.78 | 66.90 | +0.88 %p | 1.08 / 0.30 | 500 |
| 1/1  | 54.05 | 54.70 | −0.65 %p | 0.72 / 0.20 | 126 |
| 4/1  | 39.91 | 39.90 | +0.01 %p | 0.89 / 0.30 | 500 |
| 10/1 | 31.54 | 31.00 | +0.54 %p | 1.58 / 0.30 | 500 |

- V_c decreases from 72.8% to 31.5% as E_c/E_s increases from 1/10 to 10/1.
  The largest difference from the reference is 2.1 percentage points with the
  one-decimal values of Table 5 of the paper (72.8 against 74.9).
- The run for 1/4 is the same run as β = 0.3 in Table 4.

## Table 4. Discreteness and TCE — target volume fraction (Fig. 4.10; Fig. 5 of the paper)

| β | MOD_x % (this / Gag.) | MOD_ϕ % (this / Gag.) | TCE % (this / Gag.) | Iter. |
|---|---|---|---|---|
| 0.1 | 14.07 / 17.70 | 0.80 / 0.20 | 1.45 / 0.20 | 122 |
| 0.3 | 10.79 / 11.10 | 0.70 / 0.10 | 1.08 / 0.30 | 500 |
| 0.5 | 13.38 / 13.60 | 0.60 / 0.30 | 1.54 / 0.80 | 500 |
| 0.7 | 13.52 / 12.50 | 1.37 / 0.90 | 2.70 / 2.10 | 500 |
| 0.9 | 9.97 / 10.00  | 1.94 / 1.70 | 4.41 / 4.10 | 500 |

- MOD_x differs from the reference by at most 3.6 percentage points. MOD_ϕ and
  TCE are higher than the reference by 0.2–0.6 and 0.3–1.3 percentage points.
- The run for β = 0.1 met Eq. (8) after 122 iterations, before the members below
  the load had settled. When it was continued, its compliance decreased by 8.7%
  until the members settled after about 325 iterations (885.18 against
  969.66; `validation/convergence/run_beta010_continued.m`, stopping test
  switched off).

## Table 5. Concrete volume fraction V_c — fixed-end square beam (Fig. 4.11b)

| E_c/E_s | V_c % (this work) | V_c % (Gaganelis) | Iter. |
|---|---|---|---|
| 1/1.3 | 3.83  | 28.90 | 35 |
| 1/1.5 | 5.05  | 2.40  | 29 |
| 1/1   | 69.79 | 58.40 | 33 |
| 1.3/1 | 98.71 | 97.30 | 30 |
| 1.5/1 | 98.72 | 98.00 | 26 |

- For E_c/E_s ≥ 1.3/1 the values agree within 1.5 percentage points. For
  E_c/E_s = 1/1.3 and 1/1 they differ from the reference. In the reference, V_c
  drops from 28.9% to 2.4% between 1/1.3 and 1/1.5. This study is not reported
  in the paper.

---

*Files in this folder:* `comparison_final.csv` (all values),
`montage_Fig4.12_final.png/.emf` (mesh and filter radius),
`montage_Fig4.11a_final.png/.emf` (modulus ratio),
`montage_Fig4.10_final.png/.emf` (target volume fraction), and
`validation_combined_final.png` (all studies).
Reproduction scripts: `run_validation_mesh_filter.m`, `run_validation_Eratio.m`
and `run_validation_volume.m` (Figs. 4.12, 4.11a and 4.10), and `run_final_all.m`
(all studies, `comparison_final.csv` and the combined figure).
