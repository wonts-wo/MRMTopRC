# Parameter Guide

## Function Signature

```matlab
MRMTopRC(nelx, nely, volfrac, penal, rmin, example)
```

---

## Mesh Parameters

| Parameter | Type | Description | Recommended |
|-----------|------|-------------|-------------|
| `nelx` | integer | Number of finite elements in x-direction | 60–320 |
| `nely` | integer | Number of finite elements in y-direction | 30–100 |

**Guidelines:**
- Aspect ratio `nelx/nely` should match the physical domain aspect ratio.
- Finer meshes improve solution accuracy but increase computation time (scales as O(nelx*nely)).
- For a first test, use a coarse mesh (e.g., 60x20). Refine for publication-quality results.

---

## Optimization Parameters

| Parameter | Type | Description | Default | Range |
|-----------|------|-------------|---------|-------|
| `volfrac` | float | Target volume fraction V* = volfrac * nelx * nely | — | 0.2–0.5 |
| `penal` | float | SIMP penalization exponent | 3 | 2–4 |
| `rmin` | float | Sensitivity filter radius (in element units) | 1.5 | 1.0–3.0 |

**Guidelines:**
- `volfrac`: lower values produce sparser, more truss-like structures. Values below 0.2 may cause convergence issues.
- `penal`: higher values enforce sharper 0/1 density distributions but may cause local optima. `penal = 3` is the standard SIMP choice.
- `rmin`: controls the minimum feature size. Increase to suppress checkerboard patterns or to obtain smoother designs.

---

## Example

| Value | Description |
|-------|-------------|
| 1 | Simply-supported beam, center top point load |
| 2 | MBB beam |
| 3 | L-shaped cantilever (with enforced void region) |
| 4 | Cantilever, left edge fixed, right-bottom tip load |
| 5 | RC arch bridge (Example 4.16) — uses physical E_c, E_s |
| 6 | Bi-material multi-span girder (Example 4.14) — uses physical E_c, E_s |

See `docs/examples.md` for boundary condition details.

---

## Internal Constants (not exposed as arguments)

The constants marked *opts* can be changed through the optional struct `opts`
(seventh argument), which the run scripts of Ex1–Ex6 do not use.

| Constant | Value | Description |
|----------|-------|-------------|
| `x_min` | 0.001 | Minimum element density (void threshold) |
| `phi_min` | 0.001 | Lower bound of the phase variable (*opts*) |
| `mu` | 0.2 | OC move limit (density and phase updates) |
| `s` | 100 | Step parameter of the phase update |
| `Rmin_val` | 1e-6 | Minimum value for weighting factors R_e^c, R_e^s |
| phase relaxation | 0.5 | Relaxation of the phase update (`phi <- 0.5*(phi_new + phi)`), which halves the change of the phase in each update (switched off by *opts* `no_damp`) |
| `chg_tol` | 0.01 | Tolerance on the largest density change in one update, Eq. (8) (Gaganelis Eq. 4.44, as in the 88-line code) (*opts*) |
| `max_loop` | 500 | Iteration limit; a run that reaches it is reported as stopped at the limit (*opts*) |
| `E_c` (Ex1–Ex4) | 1 | Concrete elastic modulus (normalized) |
| `E_s` (Ex1–Ex4) | 4 | Steel elastic modulus (normalized, ratio ~ E_s / E_c physical) |
| `E_c` (Ex5) | 42,000 | Concrete elastic modulus (MPa, Example 4.16) |
| `E_s` (Ex5, Ex6) | 200,000 | Steel elastic modulus (MPa) |
| `E_c` (Ex6) | 40,000 | Concrete elastic modulus (MPa, Example 4.14) |
| `nu_c` (all) | 0.20 | Concrete Poisson ratio (ν_c) |
| `nu_s` (all) | 0.30 | Steel Poisson ratio (ν_s) |
