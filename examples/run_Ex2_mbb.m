% RUN_EX2_MBB  Example 2 — MBB beam (left symmetry, right roller).
%
%   Origin: Classic MBB-beam benchmark (Sigmund 99-line / Andreassen 88-line
%           lineage); only the left half is modelled using a symmetry plane.
%   Paper : Section 3.2 of the SoftwareX paper — base case of the parameter
%           studies against Gaganelis (2020) (Figs. 3–5, Table 5; scripts in
%           validation/Gaganelis2020/).
%
%   Mesh 120 × 40, volume fraction 0.30, penal 3, filter radius 1.5.
%   Runtime: about 1.5 s for the optimization loop on the test machine of
%            the paper (Table 4); plotting and saving the results take a
%            few seconds more.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University
% Part of MRMTopRC — distributed under GNU GPL v3.0-or-later; see LICENSE.txt.

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));

% Show all result figures docked inside the MATLAB desktop
set(0, 'DefaultFigureWindowStyle', 'docked');

MRMTopRC(120, 40, 0.30, 3, 1.5, 2);
