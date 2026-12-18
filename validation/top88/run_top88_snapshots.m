function run_top88_snapshots
% RUN_TOP88_SNAPSHOTS  Finite element solution of MRMTopRC against the 88-line
% code (paper Section 3.3, first paragraph).
%   In the single-material limit (E_c = E_s = 1, nu_c = nu_s = 0.3, modification
%   factors set to one) the formulation reduces to standard SIMP. The density
%   fields of a 120 x 40 simple beam (Ex1, volume fraction 0.3, p = 3, r = 1.5)
%   analysed in iterations 1, 20 and 95 (the last iteration of the run with the
%   default tolerance) are analysed again with top88_ref, a reference
%   implementation of the 88-line code with the same loads, supports and
%   stiffness interpolation. The relative differences in the compliance and in
%   the nodal displacements are printed (paper: at most 1.23e-11 and 8.05e-12).
%
% Run from any folder; the result folders are written next to this file.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University

here = fileparts(mfilename('fullpath'));
addpath(fullfile(fileparts(fileparts(here)), 'src'));
old = cd(here); cleanup = onCleanup(@() cd(old));

nelx = 120; nely = 40; p = 3; nu = 0.3;
[KE, ~] = lk(1, 1, nu, nu);
[~, ~, ~, KE88] = top88_ref(2, 2, 0.3, p, 1.5, nu, ones(2, 2));
fprintf('\n element stiffness matrix, max relative difference to top88: %.3e\n\n', ...
        max(abs(KE(:) - KE88(:))) / max(abs(KE88(:))));
fprintf(' %9s %18s %18s %12s %12s\n', 'iteration', 'c (MRMTopRC)', 'c (top88)', 'rel. diff c', 'rel. diff U');
for steps = [1 20 95]
    opts = struct('E_c', 1, 'E_s', 1, 'nu_c', nu, 'nu_s', nu, 'mrm_off', true, 'no_plot', true, ...
                  'chg_tol', 0, 'max_loop', steps, 'tag', sprintf('top88_%d', steps));
    evalc('[~, ~, ~, info] = MRMTopRC(nelx, nely, 0.3, p, 1.5, 1, opts);');
    [~, c88, ~, ~, U88] = top88_ref(nelx, nely, 0.3, p, 1.5, nu, info.x_eval);
    c = full(sum(info.U(:) .* info.F(:)));
    fprintf(' %9d %18.12f %18.12f %12.3e %12.3e\n', steps, c, c88, abs(c - c88) / abs(c88), ...
            max(abs(info.U(:) - U88(:))) / max(abs(U88(:))));
end
fprintf('\n');
end
