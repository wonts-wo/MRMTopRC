% RUN_EX5_ARCH_BRIDGE  Example 5 — RC arch bridge with physical properties.
%
%   Origin: Gaganelis, Mark & Forman (2022), Optimization Aided Design:
%           Reinforced Concrete (Wiley), Example 4.16.
%   Paper : Fig. 4 of the SoftwareX paper — RC-oriented material input
%           and automatic stiffness-ratio normalization.
%
%   Mesh 320 × 100, volume fraction 0.25, penal 3, filter radius 1.5.
%   Physical properties: E_c = 42 000 MPa, E_s = 200 000 MPa,
%                        nu_c = 0.20, nu_s = 0.30.
%   The solver automatically applies stiffness-ratio normalization
%   (E_c -> 1, E_s -> E_s / E_c) to keep OC bisection numerically stable.
%   Runtime: about 2–4 minutes with the vectorized solver.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University
% Part of MRMTopRC — distributed under GNU GPL v3.0-or-later; see LICENSE.txt.

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));

% Show all result figures docked inside the MATLAB desktop
set(0, 'DefaultFigureWindowStyle', 'docked');

MRMTopRC(320, 100, 0.25, 3, 1.5, 5);
