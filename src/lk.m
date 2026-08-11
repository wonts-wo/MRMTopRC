function [KEc, KEs] = lk(E_c, E_s, nu_c, nu_s)
% LK  Element stiffness matrices for concrete and steel (plane stress, Q4).
%
% Syntax:
%   [KEc, KEs] = lk(E_c, E_s, nu_c, nu_s)
%
% Inputs:
%   E_c  - Young's modulus of concrete  [MPa or normalized]
%   E_s  - Young's modulus of steel     [MPa or normalized]
%   nu_c - Poisson's ratio of concrete
%   nu_s - Poisson's ratio of steel
%
% Outputs:
%   KEc  - (8x8) element stiffness matrix for concrete
%   KEs  - (8x8) element stiffness matrix for steel
%
% Description:
%   Returns the analytical stiffness matrix for a unit-square bilinear
%   quadrilateral element under plane-stress assumptions.
%   The symmetric 8x8 matrix is assembled from 8 unique coefficients k(1..8)
%   via an index permutation table.
%
%   The unit-element coefficients k(1..8) and the symmetric index-permutation
%   assembly follow the classic plane-stress Q4 element of the DTU TopOpt
%   educational codes: specifically the `lk` coefficient form of the 99-line
%   code (Sigmund, 2001), which the 88-line code top88.m (Andreassen et al.,
%   2011) reproduces in an equivalent block form. Here they are generalized to
%   two materials (concrete E_c / steel E_s).
%   See https://www.topopt.mek.dtu.dk/apps-and-software — used for academic
%   purposes with credit to the DTU TopOpt group.
%
% =========================================================================
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University
% Laboratory : Smart Structure Research Laboratory
% Contact    : wogmlmm@korea.ac.kr
%
% This program is free software: you can redistribute it and/or modify
% it under the terms of the GNU General Public License as published by
% the Free Software Foundation, either version 3 of the License, or
% (at your option) any later version.
%
% This program is distributed in the hope that it will be useful,
% but WITHOUT ANY WARRANTY; without even the implied warranty of
% MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
% GNU General Public License for more details.
%
% You should have received a copy of the GNU General Public License
% along with this program.  If not, see <https://www.gnu.org/licenses/>.
% =========================================================================

% Index permutation table for symmetric assembly
idx = [1 2 3 4 5 6 7 8;
       2 1 8 7 6 5 4 3;
       3 8 1 6 7 4 5 2;
       4 7 6 1 8 3 2 5;
       5 6 7 8 1 2 3 4;
       6 5 4 3 2 1 8 7;
       7 4 5 2 3 8 1 6;
       8 3 2 5 4 7 6 1];

% Concrete stiffness matrix
k_c = [1/2-nu_c/6,   1/8+nu_c/8,  -1/4-nu_c/12, -1/8+3*nu_c/8, ...
       -1/4+nu_c/12, -1/8-nu_c/8,  nu_c/6,        1/8-3*nu_c/8];
KEc = E_c / (1-nu_c^2) * reshape(k_c(idx), 8, 8);

% Steel stiffness matrix
k_s = [1/2-nu_s/6,   1/8+nu_s/8,  -1/4-nu_s/12, -1/8+3*nu_s/8, ...
       -1/4+nu_s/12, -1/8-nu_s/8,  nu_s/6,        1/8-3*nu_s/8];
KEs = E_s / (1-nu_s^2) * reshape(k_s(idx), 8, 8);
end
