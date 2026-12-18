% RUN_EX3_LSHAPE  Example 3 — L-shaped cantilever with enforced void region.
%
%   Origin: Standard topology-optimization benchmark (L-shape is a canonical
%           test case for non-rectangular domains and passive-region handling).
%   Paper : Table 4 of the SoftwareX paper; final layout in results/.
%           Shows a non-rectangular domain and non-design (passive void)
%           region handling.
%
%   Mesh 100 × 100, volume fraction 0.40, penal 3, filter radius 1.5.
%   Upper-right quadrant is enforced as passive void throughout the
%   optimization.
%   Material: E_c = 1, E_s = 4, nu_c = 0.20, nu_s = 0.30 (normalized bi-material).
%   Runtime: about 23 s for the optimization loop on the test machine of
%            the paper (Table 4); plotting and saving the results take a
%            few seconds more.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University
% Part of MRMTopRC — distributed under GNU GPL v3.0-or-later; see LICENSE.txt.

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));

% Show all result figures docked inside the MATLAB desktop
set(0, 'DefaultFigureWindowStyle', 'docked');

MRMTopRC(100, 100, 0.40, 3, 1.5, 3);
