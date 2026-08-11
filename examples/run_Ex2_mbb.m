% RUN_EX2_MBB  Example 2 — MBB beam (left symmetry, right roller).
%
%   Origin: Classic MBB-beam benchmark (Sigmund 99-line / Andreassen 88-line
%           lineage); only the left half is modelled using a symmetry plane.
%   Note  : Additional benchmark (not among the paper's illustrative examples).
%
%   Mesh 120 × 40, volume fraction 0.30, penal 3, filter radius 1.5.
%   Runtime: about 10–30 seconds with the vectorized solver.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University
% Part of MRMTopRC — distributed under GNU GPL v3.0-or-later; see LICENSE.txt.

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));

% Show all result figures docked inside the MATLAB desktop
set(0, 'DefaultFigureWindowStyle', 'docked');

MRMTopRC(120, 40, 0.30, 3, 1.5, 2);
