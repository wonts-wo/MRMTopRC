% RUN_EX6_MULTISPAN_GIRDER  Example 6 — bi-material multi-span girder.
%   Paper : Section 3.1 and Fig. 2 of the SoftwareX paper.
%
%   Origin: Gaganelis, Mark & Forman (2022), Optimization Aided Design:
%           Reinforced Concrete (Wiley), Example 4.14.
%   A composite river bridge across three spans (20 | 60 | 20 m over a
%   100 m x 20 m domain) carrying a uniformly distributed load on the
%   roadway slab at the bottom edge, supported at four points (a pin at the
%   left end and rollers at the other three).
%
%   Mesh 200 x 40, volume fraction 0.20, penal 3, filter radius 1.5.
%   Physical properties: E_c = 40 000 MPa, E_s = 200 000 MPa,
%                        nu_c = 0.20, nu_s = 0.30.
%   The solver automatically applies stiffness-ratio normalization
%   (E_c -> 1, E_s -> E_s / E_c) to keep OC bisection numerically stable.
%
%   The roadway slab (bottom row) is kept fully solid but its phase is
%   free, so the slab develops as steel where tension dominates (midspan)
%   and concrete where compression dominates (outer fields). The expected
%   layout is a concrete compression arch over the midspan, a steel-
%   suspended roadway, and concrete pylon-like struts above the inner
%   bearings.
%   Runtime: about 15 s for the optimization loop on the test machine of
%            the paper (Table 4); plotting and saving the results take a
%            few seconds more.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University
% Part of MRMTopRC — distributed under GNU GPL v3.0-or-later; see LICENSE.txt.

addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'src'));

% Show all result figures docked inside the MATLAB desktop
set(0, 'DefaultFigureWindowStyle', 'docked');

MRMTopRC(200, 40, 0.20, 3, 1.5, 6);
