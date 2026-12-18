# MRM-Based Topology Optimization for RC Structures

[![License: GPLv3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE.txt)
[![MATLAB](https://img.shields.io/badge/MATLAB-R2023a%2B-orange.svg)]()
[![DOI](https://zenodo.org/badge/1330848510.svg)](https://doi.org/10.5281/zenodo.21888741)

A MATLAB implementation of the **material-replacement method (MRM)** for multi-material topology optimization of reinforced concrete (RC) structures. The algorithm jointly optimizes the distribution of concrete (compression) and steel reinforcement (tension) using principal stress decomposition.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Repository Structure](#repository-structure)
- [Installation](#installation)
- [Usage](#usage)
- [Examples](#examples)
- [Citing](#citing)
- [Adapted Educational Code](#adapted-educational-code)
- [License](#license)
- [Contact](#contact)

## Overview

This software implements the material-replacement method (MRM) for topology optimization of reinforced concrete structures. The method distinguishes the roles of concrete and steel reinforcement through principal stress decomposition and modification factors (R_e^c, R_e^s), enabling simultaneous layout and material-replacement optimization.

Two design fields are optimized jointly:

| Variable | Meaning | Range |
|----------|---------|-------|
| **x** | Element relative density (SIMP penalization) | [0.001, 1] |
| **phi** | Phase variable — phi=1 (concrete), phi=0 (steel) | [0.001, 1] |

## Features

- multi-material topology optimization (concrete + steel reinforcement)
- Principal stress-based tension–compression decomposition
- Six predefined structural examples (simply-supported beam, MBB, L-shaped cantilever, cantilever, arch bridge, bi-material multi-span girder)
- Optimality Criteria (OC) update for both density and phase variables
- Convergence metrics: MOD_x, MOD_ϕ, TCE (Tension–Compression Error)
- Vectorized sparse finite element assembly (88-line style, Andreassen et al. 2011), `conv2` sensitivity filter, analytical principal stress

## Repository Structure

```
MRMTopRC/
├── src/                              Main source code
│   ├── MRMTopRC.m                    Main solver (Ex1–Ex6), vectorized 88-line style
│   ├── plot_MRM.m                    Result figures (final layout + convergence, BC/load overlay)
│   ├── lk.m                          Element stiffness matrices (KEc, KEs)
│   └── B0.m                          Strain-displacement matrix (Q4 element)
│
├── examples/                         Run scripts of Ex1–Ex6
│   ├── run_Ex1_simple_beam.m         Ex1 simply-supported beam, center load
│   ├── run_Ex2_mbb.m                 Ex2 MBB beam
│   ├── run_Ex3_Lshape.m              Ex3 L-shaped cantilever
│   ├── run_Ex4_cantilever.m          Ex4 cantilever, single tip load
│   ├── run_Ex5_arch_bridge.m         Ex5 RC arch bridge
│   └── run_Ex6_multispan_girder.m    Ex6 bi-material multi-span girder
│
├── validation/                       Reproduction scripts of the checks in the paper, one folder per check
│   ├── README.md                     Index: paper section, script, values in the paper
│   ├── Gaganelis2020/                Sec. 3.2: parameter studies against Gaganelis (2020)
│   ├── top88/                        Sec. 3.3: single-material limit against the 88-line code
│   ├── FDM/                          Sec. 3.3: sensitivities against central finite differences
│   ├── Cai2011/                      Sec. 3.3: benchmarks of Cai (2011), panels of Fig. 7
│   ├── convergence/                  Secs. 2.1 and 3.2: stopping status and continued runs (Tables 4 and 5)
│   └── timing/                       Sec. 2.3: runtimes and time shares (Table 4)
│
├── results/                          Output figure per example (Ex6 = paper Fig. 2)
│   ├── Ex1_final.png                 Ex1 output
│   ├── Ex2_final.png                 Ex2 output
│   ├── Ex3_final.png                 Ex3 output
│   ├── Ex4_final.png                 Ex4 output
│   ├── Ex5_final.png                 Ex5 output
│   ├── Ex6_final.png                 Ex6 output (paper Fig. 2)
│   └── README.md                     File map
│
├── docs/                             Supplementary documentation
│   ├── algorithm_overview.md
│   ├── examples.md
│   └── parameter_guide.md
│
├── README.md
├── LICENSE.txt
├── THIRD_PARTY_NOTICE.md
├── CITATION.cff
├── CHANGELOG.md
├── .zenodo.json
└── .gitignore
```

## Installation

### Requirements

- MATLAB R2023a or later
- No additional toolboxes required
- Recommended: 8 GB+ RAM for meshes larger than 200×100

### Setup

```bash
git clone https://github.com/wonts-wo/MRMTopRC.git
```

In MATLAB:

```matlab
addpath('src');
```

## Usage

### Quick Start

```matlab
addpath('src');

% Simply-supported beam — center top load (240×40 mesh, 30% volume)
MRMTopRC(240, 40, 0.30, 3, 1.5, 1);

% Cantilever with tip load (200×100 mesh, 30% volume)
MRMTopRC(200, 100, 0.30, 3, 1.5, 4);
```

### Function Signature

```matlab
MRMTopRC(nelx, nely, volfrac, penal, rmin, example)
```

### Parameter Reference

| Parameter | Description | Typical Range |
|-----------|-------------|---------------|
| `nelx` | Number of elements in x-direction | 60–320 |
| `nely` | Number of elements in y-direction | 30–100 |
| `volfrac` | Target volume fraction | 0.2–0.5 |
| `penal` | SIMP penalization exponent | 3 (default) |
| `rmin` | Sensitivity filter radius | 1.5 (default) |
| `example` | Structural scenario (see table below) | 1–6 |

### Available Examples

| Case | Structure | Loading | Notes |
|------|-----------|---------|-------|
| 1 | Simply-supported beam | Center top point load | — |
| 2 | MBB beam | Symmetric boundary | — |
| 3 | L-shaped cantilever | Fixed top-left, tip load | Void region enforced |
| 4 | Cantilever (single load) | Fixed left edge, right-bottom tip load | 2:1 aspect recommended |
| 5 | RC arch bridge | Uniform distributed load | Example 4.16, physical E |
| 6 | Bi-material multi-span girder | Uniform distributed load on roadway slab | Example 4.14, physical E |

**Material properties**:
- Examples 1–4: `E_c = 1`, `E_s = 4`, `ν_c = 0.20`, `ν_s = 0.30` (normalized bi-material ratio).
- Example 5: `E_c = 42 000 MPa`, `E_s = 200 000 MPa`, `ν_c = 0.20`, `ν_s = 0.30` (Example 4.16, auto-normalized internally).
- Example 6: `E_c = 40 000 MPa`, `E_s = 200 000 MPa`, `ν_c = 0.20`, `ν_s = 0.30` (Example 4.14, auto-normalized internally).

The subscripts c and s denote the compression-preferring (concrete) and
tension-preferring (steel) material, following the paper. In the code the
Poisson ratios ν_c and ν_s use the ASCII `opts` field names `nu_c` and
`nu_s` (the moduli `E_c` and `E_s` are already ASCII).

### Output

Results are saved to a folder named from the inputs (a run with the same inputs and `tag` overwrites it):

```
MRMTopRC_ex{N}_n{nelx}x{nely}_v{volfrac}_p{penal}_r{rmin}/
```

Saved files include:
- `final_result.png` / `.fig` — optimized material layout with boundary-condition and load overlay
- `convergence_graphs.png` / `.fig` — compliance, MOD_x, MOD_ϕ, and TCE histories
- `results.mat` — design fields (x, phi), convergence histories, timing, and material ratios

## Examples

The `examples/` folder contains the six run scripts of Ex1–Ex6, one per
predefined example. The validation scripts are in `validation/`.

**Load-case demos.**

| Script | Structure | Origin |
|--------|-----------|--------|
| `run_Ex1_simple_beam.m` | Simply-supported beam, center load | Standard TO benchmark (Sigmund 99-line / Andreassen 88-line lineage) |
| `run_Ex2_mbb.m` | MBB beam | Standard TO benchmark |
| `run_Ex3_Lshape.m` | L-shaped cantilever (passive void) | Standard TO benchmark |
| `run_Ex4_cantilever.m` | Cantilever, single tip load | Standard TO benchmark |
| `run_Ex5_arch_bridge.m` | RC arch bridge | Gaganelis, Mark & Forman (2022), Example 4.16 |
| `run_Ex6_multispan_girder.m` | Bi-material multi-span girder | Gaganelis, Mark & Forman (2022), Example 4.14 |

**Validation.** The checks reported in the paper are reproduced by the scripts in `validation/`, one folder per check (index: `validation/README.md`):

| Folder | Paper | Check |
|--------|-------|-------|
| `validation/Gaganelis2020/` | Section 3.2 | Parameter studies of Ex2 against Gaganelis (2020), Figs. 4.10–4.12 |
| `validation/top88/` | Section 3.3 | Single-material limit against the 88-line code |
| `validation/FDM/` | Section 3.3 | Sensitivities against central finite differences |
| `validation/Cai2011/` | Section 3.3 | Benchmarks of Cai (2011), panels of Fig. 7 |
| `validation/convergence/` | Sections 2.1 and 3.2 | Stopping status, continued runs and compliance histories (Tables 4 and 5) |
| `validation/timing/` | Section 2.3 | Runtimes and time shares of the solver steps (Table 4) |

```matlab
% --- Load-case demos ---
% Ex1 simply-supported beam (baseline benchmark)
run('examples/run_Ex1_simple_beam.m');
% Ex5 RC arch bridge (physical E, stiffness-ratio normalization)
run('examples/run_Ex5_arch_bridge.m');
% Ex6 bi-material multi-span girder (physical E, free-phase roadway slab)
run('examples/run_Ex6_multispan_girder.m');

% --- Validation (see validation/README.md) ---
run('validation/Gaganelis2020/run_validation_mesh_filter.m');  % Gaganelis (2020), Fig. 4.12
run('validation/top88/run_top88_snapshots.m');                 % 88-line code, single-material limit
run('validation/FDM/run_validation_FDM.m');                    % central finite differences
run('validation/Cai2011/run_validation_Cai.m');                % Cai (2011), panels of Fig. 7
```

## Sample Outputs

Representative final material distributions from the software's benchmark
examples (red = concrete, blue = steel).

| Ex1 simple beam | Ex3 L-shape | Ex5 arch bridge | Ex6 multi-span girder |
|:------------:|:------------:|:------------:|:------------:|
| ![Ex1](results/Ex1_final.png) | ![Ex3](results/Ex3_final.png) | ![Ex5](results/Ex5_final.png) | ![Ex6](results/Ex6_final.png) |

See [`results/README.md`](results/README.md) for the file map and paper-figure
correspondence.

## Citing

If you use this software in your research, please cite:

```bibtex
@misc{Choi2026MRMTopRC,
  author       = {Choi, Jaehee and Jung, Donghyuk},
  title        = {{MRMTopRC: MATLAB code for multi-material topology optimization of reinforced concrete structures}},
  version      = {1.2.0},
  year         = {2026},
  url          = {https://github.com/wonts-wo/MRMTopRC},
  doi          = {10.5281/zenodo.21888741}
}
```

The software itself is developed by Jaehee Choi and Donghyuk Jung.

See [CITATION.cff](CITATION.cff) for full citation metadata.

## Acknowledgments

The MRM (material-replacement method) algorithm implemented in this software is based on the formulation presented in:

> Gaganelis, G., Mark, P., & Forman, P. (2022).
> *Optimization Aided Design: Reinforced Concrete*.
> John Wiley & Sons.
> ISBN: 978-3-433-03345-1

The underlying SIMP topology optimization framework follows:

> Sigmund, O. (2001).
> "A 99 line topology optimization code written in MATLAB."
> *Structural and Multidisciplinary Optimization*, 21(2), 120–127.
> DOI: [10.1007/s001580050176](https://doi.org/10.1007/s001580050176)

This work was conducted at the Smart Structure Research Laboratory,
Korea University, under the supervision of Prof. Donghyuk Jung.

## Adapted Educational Code

The vectorized finite-element kernel of `src/MRMTopRC.m` (the sparse
`sparse(iK,jK,sK)` assembly and the DOF-index arrays) and the unit-element
stiffness coefficients in `src/lk.m` are **adapted** from the 88-line
topology optimization code:

> **top88.m** — Andreassen, E., Clausen, A., Schevenels, M., Lazarov, B. S., & Sigmund, O. (2011).
> "Efficient topology optimization in MATLAB using 88 lines of code."
> *Structural and Multidisciplinary Optimization*, 43(1), 1–16.
> Original code: <https://www.topopt.mek.dtu.dk/apps-and-software/efficient-topology-optimization-in-matlab>

The original code is used for academic purposes with credit to the DTU
TopOpt group; the corresponding source files carry an in-file attribution
note at the adapted locations.

## License

MRMTopRC is free software, licensed under the **GNU General Public License
v3.0 or later (GPL-3.0-or-later)**. See [LICENSE.txt](LICENSE.txt).

The vectorized 88-line finite element kernel adapted from `top88.m` (Andreassen et al.,
2011) originates from the DTU TopOpt educational codes and is retained with
attribution, as described in
[Adapted Educational Code](#adapted-educational-code) above and in
[THIRD_PARTY_NOTICE.md](THIRD_PARTY_NOTICE.md).

## Contact

**Jaehee Choi**
Department of Civil, Environmental and Architectural Engineering, Korea University
Advisor: Prof. Donghyuk Jung (jungd@korea.ac.kr)
Email: wogmlmm@korea.ac.kr
