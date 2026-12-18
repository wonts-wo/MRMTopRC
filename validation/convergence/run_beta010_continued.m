function run_beta010_continued
% RUN_BETA010_CONTINUED  Continuation of the Table 5 run for beta = 0.1
% (paper Section 3.2).
%
%   The default run (Ex2, 120 x 40, volume fraction 0.1, r = 1.5, phase filter
%   radius 1.5, as in validation/Gaganelis2020/run_validation_volume.m) meets
%   Eq. (8) after 122 iterations. Here the same run is repeated with the
%   stopping test switched off (chg_tol = 0) up to 500 iterations. The script
%   reports the first iteration k at which Eq. (8) is met, the compliance there
%   and at iteration 325, the decrease between them, the largest change of the
%   compliance after iteration 325, and the largest density change after k.
%   Compliance values are those of the analyses in the iterations (c_hist).
%
%   Output: printed values and convergence_beta010.csv next to this file.
%   About 20 s. Called at the end of run_convergence_check.m.
%
% Run from any folder.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University

here = fileparts(mfilename('fullpath'));
addpath(fullfile(fileparts(fileparts(here)), 'src'));
old = cd(here); cleanup = onCleanup(@() cd(old));

o = struct('rmin_phi', 1.5, 'chg_tol', 0, 'max_loop', 500, 'no_plot', true, 'tag', 'beta010_continued');
[~, ~, ~, ~, info] = evalc('MRMTopRC(120, 40, 0.10, 3, 1.5, 2, o)');
c = info.c_hist(:);  d = info.chg_x_hist(:);
k = find(d <= 0.01, 1);  K = 325;
dec   = 100*(1 - c(K)/c(k));
after = 100*max(abs(c(K:end)/c(K) - 1));
dmax  = max(d(k+1:end));

fprintf('\n beta = 0.1, stopping test off, %d iterations\n', info.loop);
fprintf('   Eq. (8) first met at iteration %d, c = %.6f\n', k, c(k));
fprintf('   iteration %d: c = %.6f, %.2f%% lower\n', K, c(K), dec);
fprintf('   after iteration %d the compliance changes by at most %.2f%%\n', K, after);
fprintf('   largest density change after iteration %d: %.4f\n\n', k, dmax);

writetable(table(k, c(k), K, c(K), dec, after, dmax, info.loop, 'VariableNames', ...
           {'first_met_iteration', 'compliance_first_met', 'settled_iteration', 'compliance_settled', ...
            'decrease_pct', 'max_change_after_settled_pct', 'max_density_change_after_first_met', 'iterations'}), ...
           'convergence_beta010.csv');
end
