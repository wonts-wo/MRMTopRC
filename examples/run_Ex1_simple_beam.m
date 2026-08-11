% RUN_EX1_SIMPLE_BEAM  Example 1 — simply-supported beam, center top load.
%
%   Origin: Standard topology-optimization benchmark (Sigmund 99-line /
%           Andreassen 88-line lineage).
%   Paper : Fig. 2 of the SoftwareX paper — baseline benchmark.
%
%   Mesh 240 × 40, volume fraction 0.30, penal 3, filter radius 1.5.
%   Runtime: about 20–40 seconds with the vectorized solver.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University
% Part of MRMTopRC — distributed under GNU GPL v3.0-or-later; see LICENSE.txt.

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));

% Show all result figures docked inside the MATLAB desktop
set(0, 'DefaultFigureWindowStyle', 'docked');

MRMTopRC(240, 40, 0.30, 3, 1.5, 1);
