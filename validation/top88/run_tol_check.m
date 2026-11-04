function run_tol_check
% RUN_TOL_CHECK  Full optimization in the single-material limit against the
% 88-line code (paper Section 3.3, first paragraph).
%   The 120 x 40 simple beam (Ex1, volume fraction 0.3, p = 3, r = 1.5) is
%   optimized by MRMTopRC with E_c = E_s = 1, nu_c = nu_s = 0.3 and the
%   modification factors set to one, and by top88_ref with the same relative
%   move limit. The compliance of MRMTopRC is printed for decreasing tolerances
%   of the stopping test, together with its relative difference to top88_ref
%   (paper: 37.73 against 37.57 with the default tolerance 5e-4, and a
%   difference of 0.03% with a tolerance of 1e-4).
%
% Run from any folder; the result folders are written next to this file.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University

here = fileparts(mfilename('fullpath'));
addpath(fullfile(fileparts(fileparts(here)), 'src'));
old = cd(here); cleanup = onCleanup(@() cd(old));

nelx = 120; nely = 40; vf = 0.30; p = 3; r = 1.5; nu = 0.30;
base = struct('E_c', 1, 'E_s', 1, 'nu_c', nu, 'nu_s', nu, 'mrm_off', true, 'max_loop', 1500, 'no_plot', true);
[~, c88] = top88_ref(nelx, nely, vf, p, r, nu, [], 'rel');
fprintf('\n single-material limit, %d x %d: top88 compliance = %.6f\n', nelx, nely, c88);
fprintf(' %10s %16s %12s\n', 'tolerance', 'c (MRMTopRC)', 'rel. diff');
for t = [5e-4 1e-4 2e-5 5e-6]
    o = base; o.chg_tol = t; o.tag = sprintf('tol_%.0e', t);
    evalc('[~, ~, cM] = MRMTopRC(nelx, nely, vf, p, r, 1, o);');
    fprintf(' %10.1e %16.6f %11.2f%%\n', t, cM, 100 * abs(cM - c88) / c88);
end
fprintf('\n');
end
