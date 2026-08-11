# Changelog

All notable changes to this project will be documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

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
