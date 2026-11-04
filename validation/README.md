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
| `top88/` | Section 3.3 | `run_top88_snapshots.m` | Finite element solution against the 88-line code in the single-material limit, for the density fields after 1, 20 and 74 iterations | Relative differences at most 1.23e-11 (compliance) and 8.05e-12 (nodal displacements) |
| `top88/` | Section 3.3 | `run_tol_check.m` | Full optimization in the same limit, for decreasing tolerances of the stopping test | 37.73 against 37.57 (0.42%) with the default tolerance, 0.03% with 1e-4 |
| `FDM/` | Section 3.3 | `run_validation_FDM.m` | Unfiltered compliance sensitivities against central finite differences | Maximum relative errors 8.26e-7 (density) and 3.37e-6 (phase) |
| `Cai2011/` | Section 3.3, Fig. 6 | `run_validation_Cai.m` | Tension-only and compression-only layouts of the two benchmarks of Cai (2011) | Fig. 6; mean density difference of the benchmark-2 layouts after mirroring 2.3e-15 |
| `timing/` | Section 2.3, Table 4 | `run_table4_timing.m` | Runtimes of Ex1–Ex6 and the time shares of the solver steps | Table 4; finite element analysis 89–95% of the runtime |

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
run('validation/FDM/run_validation_FDM.m');
run('validation/Cai2011/run_validation_Cai.m');                % writes the four panels of Fig. 6
run('validation/timing/run_table4_timing.m');                  % about 5 min
```

The runtimes in `timing/` depend on the machine (paper: Intel Core i7-14700K,
32 GB RAM, MATLAB R2025b, Windows 11). All other results do not.

## References

- Andreassen, E., Clausen, A., Schevenels, M., Lazarov, B. S., & Sigmund, O. (2011). Efficient topology optimization in MATLAB using 88 lines of code. *Structural and Multidisciplinary Optimization*, 43(1), 1–16.
- Cai, K. (2011). A simple approach to find optimal topology of a continuum with tension-only or compression-only material. *Structural and Multidisciplinary Optimization*, 43(6), 827–835.
- Gaganelis, G. (2020). *Ultra-light Hybrid Concrete-Steel Beams*. Shaker Verlag.
