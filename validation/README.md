# Validation

Scripts that reproduce the checks reported in the paper, one folder per check.
Each script can be run from any folder (paths are resolved relative to the
script) and writes its results next to itself. The scripts call the solver in
`src/` with optional switches that are documented in the header of
`src/MRMTopRC.m`; the run scripts of Ex1–Ex6 in `examples/` do not use them,
and the results of Ex1–Ex6 do not depend on them.

| Folder | Paper | Script | What is checked | Values in the paper |
|---|---|---|---|---|
| `Gaganelis2020/` | Section 3.2, Figs. 3–5, Table 5 | `run_validation_mesh_filter.m`, `run_validation_Eratio.m`, `run_validation_volume.m` (full set: `run_final_all.m`) | Parameter studies of Ex2 against the values reported by Gaganelis (2020) | Table 5 (`comparison_final.csv`, `VALIDATION_SUMMARY.md`) |
| `top88/` | Section 3.3 | `run_top88_snapshots.m` | Finite element solution against the 88-line code in the single-material limit, for the density fields analysed in iterations 1, 20 and 95 (the last) | Relative differences at most 1.23e-11 (compliance) and 8.05e-12 (nodal displacements) |
| `top88/` | Section 3.3 | `run_tol_check.m` | Full optimization in the same limit with the same stopping test, for tolerances of 1e-2 and 1e-3 | 37.672 against 37.671 (0.004%) with the default tolerance 0.01, 0.03% with 1e-3, both codes meeting the tolerance |
| `FDM/` | Section 3.3 | `run_validation_FDM.m` | Unfiltered compliance sensitivities against central finite differences (step h = 1e-4): ten elements of a random design, all elements at the random design and at the converged design of the same 60 × 20 problem (`FDM_all_elements.png`), and the ten elements for h = 1e-1 to 1e-10 (`FDM_step_size.png`) | Maximum relative errors 8.26e-7 (density) and 3.37e-6 (phase); all elements: differences at most 6.75e-8 of the largest sensitivity, relative errors at most 3.23e-5 where the sensitivity is at least 1e-3 of the largest one; smallest errors near h = 3e-4 |
| `convergence/` | Sections 2.1 and 3.2, Tables 4 and 5 | `run_convergence_check.m`, `run_beta010_continued.m` | Stopping status and last-iteration changes of Ex1–Ex6; compliance histories of the Table 5 runs for β = 0.7 and 0.9, also with both modification factors set to one; runs of Tables 4 and 5 continued up to 5,000 iterations with and without relaxation; the run for β = 0.1 continued with the stopping test switched off (`convergence_table4.csv`, `convergence_table5_beta.csv`, `convergence_table4_factors_one.csv`, `convergence_5000.csv`, `convergence_beta010.csv`) | See the notes below the table |
| `Cai2011/` | Section 3.3, Fig. 7 | `run_validation_Cai.m` | Tension-only and compression-only layouts of the two benchmarks of Cai (2011) | Fig. 7; mean density difference of the benchmark-2 layouts after mirroring 2.3e-15 |
| `timing/` | Section 2.3, Table 4 | `run_table4_timing.m` | Runtimes of Ex1–Ex6 and the time shares of the solver steps | Table 4; finite element analysis 90–95% of the runtime |

Notes on `convergence/`:

- Ex5 met Eq. (8) after 240 iterations; the other runs of Table 4 stopped at 500 iterations.
- Continued runs that met Eq. (8): final compliance within 1.3% (Table 4) and 0.6% (Table 5) of the value at 500 iterations. Continued runs that did not: largest deviation over the continued iterations 1.5% (Ex3) and 2.7% (Table 5).
- With and without relaxation: compliance within 3.0% for the runs that met Eq. (8) in both cases, except β = 0.1; two runs met Eq. (8) within 5,000 iterations only with relaxation.
- β = 0.7 and 0.9: final compliance 14.1% and 42.6% above the lowest value of the run.
- β = 0.1: Eq. (8) first met after 122 iterations; 8.7% lower compliance after 325 iterations.

`top88/top88_ref.m` is the single-material reference used by the two scripts in
`top88/`. It follows the 88-line code of Andreassen et al. (2011) and is used
under the terms stated in `THIRD_PARTY_NOTICE.md`.

## Running

```matlab
run('validation/Gaganelis2020/run_validation_mesh_filter.m');  % Fig. 4.12 of Gaganelis (2020)
run('validation/Gaganelis2020/run_validation_Eratio.m');       % Fig. 4.11a
run('validation/Gaganelis2020/run_validation_volume.m');       % Fig. 4.10
run('validation/top88/run_top88_snapshots.m');
run('validation/top88/run_tol_check.m');
run('validation/FDM/run_validation_FDM.m');                    % about 1 min, writes FDM_all_elements and FDM_step_size (.png, .emf)
run('validation/convergence/run_convergence_check.m');         % about 1 h
run('validation/convergence/run_beta010_continued.m');        % about 20 s (also called by run_convergence_check)
run('validation/Cai2011/run_validation_Cai.m');                % writes the four panels of Fig. 7
run('validation/timing/run_table4_timing.m');                  % about 12 min
```

The runtimes in `timing/` depend on the machine (paper: Intel Core i7-14700K,
32 GB RAM, MATLAB R2025b, Windows 11). All other results do not.

## References

- Andreassen, E., Clausen, A., Schevenels, M., Lazarov, B. S., & Sigmund, O. (2011). Efficient topology optimization in MATLAB using 88 lines of code. *Structural and Multidisciplinary Optimization*, 43(1), 1–16.
- Cai, K. (2011). A simple approach to find optimal topology of a continuum with tension-only or compression-only material. *Structural and Multidisciplinary Optimization*, 43(6), 827–835.
- Gaganelis, G. (2020). *Ultra-light Hybrid Concrete-Steel Beams*. Shaker Verlag.
