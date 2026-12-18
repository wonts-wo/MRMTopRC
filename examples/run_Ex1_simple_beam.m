% RUN_EX1_SIMPLE_BEAM  Example 1 — simply-supported beam, center top load.
%
%   Origin: Standard topology-optimization benchmark (Sigmund 99-line /
%           Andreassen 88-line lineage).
%   Paper : Usage example of Section 2 and Table 4 of the SoftwareX paper;
%           final layout in results/.
%
%   Mesh 240 × 40, volume fraction 0.30, penal 3, filter radius 1.5.
%   Runtime: about 19 s for the optimization loop on the test machine of
%            the paper (Table 4); plotting and saving the results take a
%            few seconds more.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University
% Part of MRMTopRC — distributed under GNU GPL v3.0-or-later; see LICENSE.txt.

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));

% Show all result figures docked inside the MATLAB desktop
set(0, 'DefaultFigureWindowStyle', 'docked');

MRMTopRC(240, 40, 0.30, 3, 1.5, 1);
