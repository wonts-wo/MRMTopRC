# Third-Party Code Notice

MRMTopRC is licensed under the **GNU General Public License v3.0 or later
(GPL-3.0-or-later)**. Portions of the source are **adapted** from third-party
educational reference code, credited below and marked in-file at the adapted
locations.

## Adapted: the 88-line / 99-line topology optimization codes (DTU TopOpt)

- **top88.m** — Andreassen, E., Clausen, A., Schevenels, M., Lazarov, B. S., &
  Sigmund, O. (2011). "Efficient topology optimization in MATLAB using 88 lines
  of code." *Structural and Multidisciplinary Optimization*, 43(1), 1–16.
  <https://doi.org/10.1007/s00158-010-0594-7>
- **top99.m** — Sigmund, O. (2001). "A 99 line topology optimization code
  written in MATLAB." *Structural and Multidisciplinary Optimization*,
  21(2), 120–127. <https://doi.org/10.1007/s001580050176>
- Source: DTU TopOpt group — <https://www.topopt.mek.dtu.dk/apps-and-software>

### What is adapted, and where

| Adapted element | File | Nature |
|---|---|---|
| Vectorized DOF-index arrays (`nodenrs`, `edofVec`, `edofMat`, `iK`, `jK`) and the `sparse(iK,jK,sK)` assembly | `src/MRMTopRC.m` | Reused nearly verbatim from top88.m |
| Optimality-Criteria bisection update structure | `src/MRMTopRC.m` (`oc_x`) | Same algorithm skeleton, rewritten |
| Plane-stress Q4 element-stiffness coefficients + symmetric permutation assembly | `src/lk.m` | `lk` coefficient form of top99.m, generalized to two materials |
| Single-material reference of the 88-line code (element stiffness matrix, sensitivity filter, OC update), used only for the comparison in `validation/top88/` | `validation/top88/top88_ref.m` | Follows top88.m closely |

All other content — the material-replacement method (MRM) formulation, load
cases, two-material stiffness mixing, principal-stress modification factors,
phase update, convergence handling, and visualization — is original to this
work.

The DTU codes above are published by their authors "for educational purposes,"
with the in-file notice that "the authors reserve all rights." They are not
released under an OSI-approved open-source license. The adapted portions are
therefore used here under those educational-use terms, with attribution, and are
**not** relicensed: the GPL-3.0-or-later license of MRMTopRC applies to the
original contributions of this work, while the adapted snippets remain subject
to the original authors' terms. Reuse here does not imply endorsement by the
original authors.
