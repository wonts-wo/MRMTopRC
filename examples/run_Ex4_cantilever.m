% RUN_EX4_CANTILEVER  Example 4 — cantilever with downward tip load.
%
%   Origin: Standard topology-optimization benchmark (canonical cantilever
%           test case in Sigmund / Andreassen 88-line tradition).
%   Note  : Additional benchmark (not among the paper's illustrative examples).
%
%   Mesh 200 × 100, volume fraction 0.30, penal 3, filter radius 1.5.
%   Boundary conditions: left edge fully clamped (all left-column DOFs fixed).
%   Load: downward point load at the right-bottom corner.
%   Material: E_c = 1, E_s = 4, nu_c = 0.20, nu_s = 0.30 (normalized bi-material).
%   Runtime: about 40–80 seconds with the vectorized solver.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University
% Part of MRMTopRC — distributed under GNU GPL v3.0-or-later; see LICENSE.txt.

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));

% Show all result figures docked inside the MATLAB desktop
set(0, 'DefaultFigureWindowStyle', 'docked');

MRMTopRC(200, 100, 0.30, 3, 1.5, 4);
