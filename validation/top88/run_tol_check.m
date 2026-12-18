function run_tol_check
% RUN_TOL_CHECK  Full optimization in the single-material limit against the
% 88-line code (paper Section 3.3, first paragraph).
%   The 120 x 40 simple beam (Ex1, volume fraction 0.3, p = 3, r = 1.5) is
%   optimized by MRMTopRC with E_c = E_s = 1, nu_c = nu_s = 0.3 and the
%   modification factors set to one, and by top88_ref with the same relative
%   move limit. Both codes stop when the largest density change is at most the
%   same tolerance (Eq. 8 of the paper; default 0.01, as in the 88-line code).
%   The iterations, whether the tolerance was met within 5,000 iterations,
%   the compliances of both codes and their relative difference are printed
%   for the default tolerance and a tolerance of 1e-3 (paper: 0.004% and 0.03%).
%
% Run from any folder; the result folders are written next to this file.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University

here = fileparts(mfilename('fullpath'));
addpath(fullfile(fileparts(fileparts(here)), 'src'));
old = cd(here); cleanup = onCleanup(@() cd(old));

nelx = 120; nely = 40; vf = 0.30; p = 3; r = 1.5; nu = 0.30;
base = struct('E_c', 1, 'E_s', 1, 'nu_c', nu, 'nu_s', nu, 'mrm_off', true, 'max_loop', 5000, 'no_plot', true);
fprintf('\n single-material limit, %d x %d\n', nelx, nely);
fprintf(' %10s %8s %5s %14s %8s %5s %14s %10s\n', 'tolerance', 'iter', 'met', 'c (MRMTopRC)', 'iter', 'met', 'c (top88)', 'rel. diff');
for t = [1e-2 1e-3]
    [~, c88, n88, ~, ~, met88] = top88_ref(nelx, nely, vf, p, r, nu, [], 'rel', t, 5000);
    o = base; o.chg_tol = t; o.tag = sprintf('tol_%.0e', t);
    evalc('[~, ~, cM, info] = MRMTopRC(nelx, nely, vf, p, r, 1, o);');
    fprintf(' %10.0e %8d %5d %14.6f %8d %5d %14.6f %9.3f%%\n', t, info.loop, info.converged, cM, n88, met88, c88, 100 * abs(cM - c88) / c88);
end
fprintf('\n');
end
