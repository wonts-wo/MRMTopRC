# Changelog

All notable changes to this project will be documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [1.1.0] - 2026-11-04

### Added
- `validation/`: reproduction scripts of the checks reported in the paper, one folder per check — `Gaganelis2020/` (Section 3.2; moved from `validation_Gaganelis2020/` and `examples/run_validation_*.m`), `top88/`, `FDM/` and `Cai2011/` (Section 3.3), and `timing/` (Section 2.3) — with an index in `validation/README.md`
- Optional switches of `MRMTopRC` used only by these scripts (`nu_c`, `nu_s`, `mrm_off`, `phi_fix`, `problem`, `chg_tol`, `max_loop`, `no_plot`) and a fourth output `info_out`; Ex1–Ex6 give identical results

### Changed
- `examples/` holds only the run scripts of Ex1–Ex6
- Figure number of Ex6 in `README.md` and `results/README.md` (Fig. 2 of the revised paper)
- Timer label printed by `MRMTopRC` at the end of a run: `FE analysis` instead of `FE assembly` (the timer includes the solution of K U = F)
- Phase symbol written as ϕ, as in the paper
- Placeholder paper DOI removed from `CITATION.cff`

### Fixed
- Header comments of `examples/run_Ex*.m`: references to the revised paper and runtimes measured for its Table 4 (the old values were several times too long)
- Supports of Ex6 in `examples/run_Ex6_multispan_girder.m` and `docs/examples.md`: one pin at the left end and three rollers, as implemented (previously described as four fixed bearings)
- `docs/algorithm_overview.md` brought in line with the solver and the paper: lower phase bound 0.001, sensitivities and the modified quantities d_e and H_e, density-weighted filter, move limit and step parameter of the phase update, 20-iteration minimum of the stopping test, MOD_x and MOD_ϕ formulas, and equation numbers of Gaganelis (2020)
- `docs/parameter_guide.md`: lower phase bound and step parameter of the phase update listed

## [1.0.0] - 2026-07-03

First public release.

### Added
- SIMP-based multi-material topology optimization for RC structures via the material-replacement method (MRM), jointly updating element density (`x`) and phase (`phi`) with Optimality Criteria
- Vectorized sparse finite element assembly (88-line style, Andreassen et al. 2011) and `conv2`-based sensitivity filter
- Principal stress-based tension–compression decomposition with modification factors `R_e^c`, `R_e^s`
- Six predefined examples Ex1–Ex6 (simply-supported beam, MBB, L-shaped cantilever, cantilever, arch bridge, bi-material multi-span girder), selected with the `example` argument
- Bi-material multi-span girder (Gaganelis Example 4.14) with a fixed-solid but free-phase roadway slab
- Boundary-condition / load diagrams for every example (`docs/examples.md`)
- Result visualization (`plot_MRM.m`): final material layout with BC/load overlay and convergence history; representative figures in `results/`
- Convergence metrics: MOD_x, MOD_φ, TCE (Tension–Compression Error)
- GPL-3.0-or-later license, CITATION.cff, and structured repository layout
