# Algorithm Overview

## Algorithmic Foundation

The material-replacement idea—modifying element stiffness according to the sign of the
principal stresses to separate tension- and compression-carrying material—was originally
introduced by:

> **Cai, K. (2011).**
> "A simple approach to find optimal topology of a continuum with tension-only or compression-only material."
> *Structural and Multidisciplinary Optimization*, 43(6), 827–835.
> DOI: 10.1007/s00158-010-0614-7

The material-replacement method (MRM) implemented in this software follows the reinforced-concrete
formulation (concrete/steel allocation) presented in:

> **Gaganelis, G., Mark, P., & Forman, P. (2022).**
> *Optimization Aided Design: Reinforced Concrete.*
> John Wiley & Sons. ISBN: 978-3-433-03345-1

> **Gaganelis, G. (2020).**
> *Ultra-light Hybrid Concrete-Steel Beams.*
> Shaker Verlag.

Equation numbers below (Eq. 4.xx) refer to Gaganelis (2020).

The reference textbook provides the full theoretical treatment of topology optimization
tailored for reinforced concrete, including:

- Linear-elastic two-material (concrete + steel) continuum model, discretized with bilinear Q4 elements
- Principal stress-based tension–compression decomposition
- Phase variable ϕ for material-replacement distinction
- Optimality Criteria update schemes for density x and phase ϕ

The underlying SIMP framework follows the classical formulation of:

> **Sigmund, O. (2001).**
> "A 99 line topology optimization code written in MATLAB."
> *Structural and Multidisciplinary Optimization*, 21(2), 120–127.
> DOI: 10.1007/s001580050176

The vectorized implementation (sparse finite element assembly and `conv2` sensitivity
filter) follows the 88-line style of:

> **Andreassen, E., Clausen, A., Schevenels, M., Lazarov, B. S., & Sigmund, O. (2011).**
> "Efficient topology optimization in MATLAB using 88 lines of code."
> *Structural and Multidisciplinary Optimization*, 43(1), 1–16.
> DOI: 10.1007/s00158-010-0594-7

## Our Contributions

This repository implements the original MRM formulation with the following additions:

- Six predefined examples covering common RC structural scenarios
- Result figures: final material layout (with BC/load overlay) and convergence history (compliance, MOD_x, MOD_ϕ, TCE)
- Vectorized sparse finite element assembly and `conv2`-based sensitivity filter (88-line style)
- Structured documentation and example scripts

---

## Problem Formulation

The MRM topology optimization minimizes structural compliance subject to a volume constraint:

```
minimize    c(x, phi) = U^T K(x, phi) U = F^T U
subject to  K(x, phi) U = F
            (1/N) * sum_e x_e <= beta              (beta = volfrac, N = nelx * nely)
            x_min   <= x_e   <= 1                  (x_min   = 0.001)
            phi_min <= phi_e <= 1                  (phi_min = 0.001)
```

Two design variables per element are updated simultaneously:

| Variable | Role |
|----------|------|
| x_e | Relative density — controls material presence (SIMP) |
| phi_e | Phase variable — controls concrete/steel allocation (1 = concrete, 0 = steel) |

## Element Stiffness

The element stiffness matrix combines concrete and steel contributions weighted by phi:

```
K_e = x_e^p * (phi_e * K_e^c + (1 - phi_e) * K_e^s)
```

where `p` is the SIMP penalization exponent (default: 3), and K_e^c and K_e^s are the
element stiffness matrices of concrete and steel (`KEc`, `KEs` returned by `lk.m`).

## Principal Stress Decomposition

For each element, the strain at the element centre is computed from the element displacement vector:

```
epsilon = B * u_e
```

Principal stresses (sigma_1, sigma_2) and strains (epsilon_1, epsilon_2) are obtained from the
stress and strain tensors. The compressive and tensile strain energies and the modification
factors are

```
psi^- = sum over sigma_j < 0 of sigma_j * epsilon_j
psi^+ = sum over sigma_j > 0 of sigma_j * epsilon_j

R_e^c = psi^- / (psi^- + psi^+)      (concrete, compression)
R_e^s = psi^+ / (psi^- + psi^+)      (steel, tension)
```

with a lower bound of 1e-6 on R_e^c and R_e^s.

## Sensitivity Computation

The sensitivities of the compliance are

```
dc/dx_e   = -p * x_e^(p-1) * (phi_e * q_e^c + (1 - phi_e) * q_e^s)
dc/dphi_e = -x_e^p * (q_e^c - q_e^s)

q_e^c = u_e^T * K_e^c * u_e,   q_e^s = u_e^T * K_e^s * u_e
```

where q_e^c and q_e^s are the element compliances computed with the stiffness matrices of
solid concrete and solid steel. MRM multiplies the concrete and steel terms by the
modification factors, which gives the modified density quantity d_e (`dc` in the code) and
the phase indicator H_e (`He` in the code):

```
d_e = -p * x_e^(p-1) * (phi_e * R_e^c * q_e^c + (1 - phi_e) * R_e^s * q_e^s)
H_e =  x_e^p * (R_e^c * q_e^c - R_e^s * q_e^s)
```

Setting both modification factors to one recovers d_e = dc/dx_e and H_e = -dc/dphi_e.

## Sensitivity Filter

A linear hat filter is applied to the modified density quantity only (H_e is not filtered):

```
d~_e = sum_i(w_ei * x_i * d_i) / ( max(x_min, x_e) * sum_i(w_ei) )
w_ei = max(0, r - Delta(e,i))
```

where r = `rmin` is the filter radius and Delta(e,i) is the centre-to-centre distance between
elements e and i, in element units.

## Optimality Criteria Update

Density update (standard SIMP OC, Eq. 4.34):

```
x_e^(new) = max(x_L, min(x_U, x_e * sqrt(|d~_e| / lambda)))
x_L = max((1 - mu) * x_e, x_min),   x_U = min((1 + mu) * x_e, 1)
```

where lambda is found by bisection to satisfy the volume constraint and mu = 0.2 is the
move limit.

Phase update (Eqs. 4.41 and 4.43). Unlike the density, the phase carries no volume
constraint (no Lagrange multiplier); the candidate follows the sign of H_e:

```
phi_e^cand = (s*H_e + 1) * phi_e        if H_e > 0
phi_e^cand = phi_e / |s*H_e - 1|        if H_e < 0
phi_e^cand = phi_e                      if H_e = 0
```

with the step parameter s = 100. The candidate is clipped to the same relative move limit
mu = 0.2 and then relaxed:

```
phi_e^L   = max((1 - mu) * phi_e, phi_min),   phi_e^U = min((1 + mu) * phi_e, 1)
phi_e^new = ( phi_e + max(phi_e^L, min(phi_e^U, phi_e^cand)) ) / 2
```

The relaxation (`phi <- 0.5*(phi_new + phi)`) suppresses the oscillation of near-boundary
elements that flip between concrete and steel.

## Convergence

The iteration stops when the **largest density change** in one update is at most a
tolerance, as in Gaganelis (2020, Eq. 4.44) and the 88-line code, or at a cap of
500 iterations:

```
max_e |x_e^new - x_e| <= tol = 0.01
```

A run that reaches the cap is reported as stopped at the iteration limit, not as
converged. The phase is not part of the test. The histories of the largest density
change (`chg_x_hist`), of the mean change of x and phi (`chg_mean_hist`) and of the
largest change of x or phi (`chg_max_hist`) are written to `results.mat`.

Three additional quality metrics are tracked, logged, and plotted each iteration
(they are reported, not used as the stopping condition):

| Metric | Formula | Meaning |
|--------|---------|---------|
| MOD_x | (4/N) * sum_e (x_e - x_min)*(1 - x_e) / (1 - x_min) | density discreteness (0% = crisp solid/void, 100% = entirely intermediate); Eq. 4.45, normalized by (1 - x_min) |
| MOD_ϕ | 4 * sum_e x_e*phi_e*(1 - phi_e) / sum_e x_e | phase discreteness, weighted by the element density (Eq. 4.46) |
| TCE | Tension–Compression Error (Eqs. 4.47–4.48) | density-weighted fraction of material assigned against the element's stress sign, taken here as the sign of psi^+ - psi^- |
