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

The reference textbook provides the full theoretical treatment of topology optimization
tailored for reinforced concrete, including:

- Linear-elastic two-material (concrete + steel) continuum model, discretized with bilinear Q4 elements
- Principal stress-based tension–compression decomposition
- Phase variable phi for material-replacement distinction
- Optimality Criteria update schemes for density x and phase phi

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
- Result figures: final material layout (with BC/load overlay) and convergence history (compliance, MOD_x, MOD_φ, TCE)
- Vectorized sparse finite element assembly and `conv2`-based sensitivity filter (88-line style)
- Structured documentation and example scripts

---

## Problem Formulation

The MRM topology optimization minimizes structural compliance subject to a volume constraint:

```
minimize  c = U^T K U
subject to  V(x) = volfrac * nelx * nely
            x_min <= x_e <= 1
            0 <= phi_e <= 1
```

Two design variables per element are updated simultaneously:

| Variable | Role |
|----------|------|
| x_e | Relative density — controls material presence (SIMP) |
| phi_e | Phase variable — controls concrete/steel allocation |

## Element Stiffness

The element stiffness matrix combines concrete and steel contributions weighted by phi:

```
K_e = x_e^p * (phi_e * KEc + (1 - phi_e) * KEs)
```

where `p` is the SIMP penalization exponent (default: 3).

## Principal Stress Decomposition

For each element, the strain field is computed from the displacement vector:

```
epsilon = B * U_e
```

Principal stresses (sigma_1, sigma_2) are obtained from the stress tensor via eigendecomposition. Each principal component is classified as compression (sigma < 0) or tension (sigma > 0), and material weighting factors are assigned:

- **R_e^c**: proportion of compression strain energy → concrete weight
- **R_e^s**: proportion of tension strain energy → steel weight

## Sensitivity Computation

The sensitivity of compliance with respect to density x_e:

```
dc/dx_e = -p * x_e^(p-1) * U_e^T * (phi_e*R_e^c*KEc + (1-phi_e)*R_e^s*KEs) * U_e
```

The sensitivity with respect to phase phi_e:

```
dc/dphi_e = -x_e^p * U_e^T * (R_e^c*KEc - R_e^s*KEs) * U_e
```

## Optimality Criteria Update

Density update (Eq. 4.34):

```
x_e^(new) = clip( x_e * sqrt(|dc/dx_e| / lambda), [xL, xU] )
```

where lambda is found by bisection to satisfy the volume constraint, and xL, xU are move limits.

Phase update (two-case form, Gaganelis Eq. 4.44). Unlike the density, the phase
carries no volume constraint (no Lagrange multiplier); it is driven by the sign
of the phase sensitivity `He = x_e^p * u_e' (R_e^c*KE_c - R_e^s*KE_s) u_e`:

```
phi_e^(new) = (s*He + 1) * phi_e        if He > 0
phi_e^(new) = phi_e / |s*He - 1|        if He < 0
```

then clipped to the move limits [(1-m)*phi_e, (1+m)*phi_e] intersected with
[phi_min, 1], where s is a step size. (No `mu` / Lagrange multiplier is used.)

## Sensitivity Filter

A linear hat filter suppresses checkerboard patterns:

```
dc_filtered_e = sum_j(w_j * dc_j) / sum_j(w_j)
```

where w_j = max(0, rmin - dist(e,j)) over elements within radius rmin.

## Convergence

Phase-variable updates use relaxation damping (`phi <- 0.5*(phi_new + phi)`) to
suppress the oscillation of near-boundary elements that flip between concrete and
steel. The iteration stops when the **mean absolute change** of the design
variables falls below a tolerance (or at a 500-iteration cap):

```
mean( |x_new - x| , |phi_new - phi| ) < 5e-4
```

The mean (rather than the max/L-infinity) change is used because a few
persistently oscillating elements would otherwise keep an L-infinity criterion
above tolerance indefinitely.

Three additional quality metrics are tracked, logged, and plotted each iteration
(they are reported, not used as the stopping condition):

| Metric | Formula | Meaning |
|--------|---------|---------|
| MOD_x | mean(2*x*(1-x)) | density discreteness (0 = crisp solid/void) |
| MOD_φ | mean(2*phi*(1-phi)) | phase discreteness |
| TCE | Tension–Compression Error (Eq. 4.47) | fraction of material with mismatched phase |
