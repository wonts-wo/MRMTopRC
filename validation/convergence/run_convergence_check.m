function run_convergence_check
% RUN_CONVERGENCE_CHECK  Stopping status, design changes and compliance
% histories of the runs in Tables 4 and 5 (paper Sections 2.1 and 3.2).
%
%   Part A runs Ex1-Ex6 as in examples/ and reports for each run
%     - whether the stopping test of Eq. (8) (largest density change at most
%       0.01) was met or the run stopped at the limit of 500 iterations,
%     - the largest density change, the mean change of x and phi and the
%       largest change of x or phi in the last iteration, and the share of
%       elements whose x or phi changed by more than 0.01,
%     - the largest relative increase of the compliance from one iteration
%       to the next after the 20th iteration,
%     - the final compliance relative to the lowest compliance of the run.
%   Part B repeats the Table 5 runs for beta = 0.7 and 0.9 (Ex2, 120 x 40,
%   as in validation/Gaganelis2020/run_validation_volume.m), once with the
%   modification factors of MRM and once with both factors set to one, and
%   reports the status, the iteration of the lowest compliance, the final
%   compliance relative to it, the variation over the last 50 iterations,
%   and the concrete fraction sum(x.*phi)/sum(x).
%
%   Part C repeats Ex1-Ex6 with both modification factors set to one and
%   reports the compliance and the concrete fraction against Part A
%   (paper Section 3.2).
%
%   Part D repeats Ex1-Ex6 and the fifteen Table 5 runs with the default
%   limit of 500 iterations and with the limit raised to 5,000 iterations,
%   with relaxation (default) and without it (option no_damp). For each run
%   it reports whether Eq. (8) was met, the iteration where the run ended,
%   the compliance, the concrete fraction and MODphi, the change of the
%   compliance from the default run, and the difference between the runs
%   with and without relaxation (paper Sections 3.1 and 3.2).
%
%   Part E (run_beta010_continued.m) continues the Table 5 run for beta = 0.1
%   with the stopping test switched off (paper Section 3.2).
%
%   The modified quantities of MRM are not gradients of the compliance, so
%   the compliance is not expected to decrease in every iteration.
%   Output: printed tables, convergence_table4.csv, convergence_table5_beta.csv,
%   convergence_table4_factors_one.csv, convergence_5000.csv and
%   convergence_beta010.csv next to this
%   file (with the result folders of the runs). About 1 h, mostly Part D.
%
% Run from any folder.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University

here = fileparts(mfilename('fullpath'));
addpath(fullfile(fileparts(fileparts(here)), 'src'));
old = cd(here); cleanup = onCleanup(@() cd(old));

% ---------------- Part A: Ex1-Ex6 -------------------------------------------
ex = {1, 240, 40, 0.30; 2, 120, 40, 0.30; 3, 100, 100, 0.40
      4, 200, 100, 0.30; 5, 320, 100, 0.25; 6, 200, 40, 0.20};
A = zeros(size(ex,1), 10);
fprintf('\n PART A  Ex1-Ex6 (Table 4)\n');
fprintf(' %-4s %6s %6s %9s %10s %8s %9s %12s %12s\n', 'run', 'conv', 'iter', 'max dx', 'mean chg', 'max chg', '>0.01 (%)', 'max inc (%)', 'end/min (%)');
for k = 1:size(ex,1)
    [e, nx, ny, vf] = ex{k,:};
    [x, phi, info] = run(nx, ny, vf, e, struct());
    c = info.c_hist;  d = max(abs(x - info.x_eval), abs(phi - info.phi_eval));
    inc = max(0, max(diff(c(20:end)) ./ c(20:end-1)));
    A(k,:) = [e, info.converged, info.loop, info.chg_x_hist(end), info.chg_mean_hist(end), info.chg_max_hist(end), ...
              100*nnz(d > 0.01)/numel(d), 100*inc, 100*(c(end)/min(c) - 1), 100*sum(x(:).*phi(:))/sum(x(:))];
    fprintf(' Ex%-2d %6d %6d %9.4f %10.2e %8.3f %9.2f %12.3f %12.3f\n', A(k,1:9));
    cA(k) = c(end); %#ok<AGROW>
end

% ---------------- Part B: beta = 0.7 and 0.9 -----------------------------------
fprintf('\n PART B  Table 5 runs, beta = 0.7 and 0.9 (Ex2, 120 x 40)\n');
fprintf(' %-5s %-14s %6s %6s %9s %12s %12s %10s %10s\n', 'beta', 'factors', 'conv', 'iter', 'c', 'min at iter', 'end/min (%)', 'last 50 (%)', 'concrete (%)');
Bt = zeros(4, 9);  j = 0;
for vf = [0.70 0.90]
    for off = [false true]
        j = j + 1;
        if off, lab = 'set to one'; tag = 'one'; else, lab = 'MRM'; tag = 'mrm'; end
        o = struct('E_c', 1, 'E_s', 4, 'no_damp', false, 'rmin_phi', 1.5, 'mrm_off', off, ...
                   'tag', sprintf('conv_b%03d_%s', round(100*vf), tag));
        [x, phi, info] = run(120, 40, vf, 2, o);
        c = info.c_hist;  [cmin, imin] = min(c);  w = c(max(1, end-49):end);
        Bt(j,:) = [vf, off, info.converged, info.loop, c(end), imin, 100*(c(end)/cmin - 1), ...
                   100*(max(w) - min(w))/min(w), 100*sum(x(:).*phi(:))/sum(x(:))];
        fprintf(' %-5.2f %-14s %6d %6d %9.3f %12d %12.2f %10.2f %10.2f\n', vf, lab, Bt(j,3:9));
    end
end

% ---------------- Part C: Ex1-Ex6 with the modification factors set to one ------
fprintf('\n PART C  Ex1-Ex6 with both modification factors set to one\n');
fprintf(' %-4s %6s %6s %14s %14s %12s %12s %12s\n', 'run', 'conv', 'iter', 'c (MRM)', 'c (one)', 'change (%)', 'conc MRM (%)', 'conc one (%)');
Ct = zeros(size(ex,1), 8);
for k = 1:size(ex,1)
    [e, nx, ny, vf] = ex{k,:};
    [x, phi, info] = run(nx, ny, vf, e, struct('mrm_off', true, 'tag', 'conv_one'));
    c1 = info.c_hist(end);
    Ct(k,:) = [e, info.converged, info.loop, cA(k), c1, 100*(c1/cA(k) - 1), A(k,10), 100*sum(x(:).*phi(:))/sum(x(:))];
    fprintf(' Ex%-2d %6d %6d %14.6g %14.6g %12.1f %12.1f %12.1f\n', Ct(k,:));
end

% ---------------- Part D: continued runs with and without relaxation -----------
% Table 5 runs as in validation/Gaganelis2020 (Ex2 half model, phase filter
% radius equal to the density filter radius): nelx nely volfrac r E_c E_s
t5 = [ 60 20 0.35 1.5 1 4; 120 40 0.35 1.5 1 4; 240 80 0.35 1.5 1 4; 120 40 0.35 3.0 1 4; 240 80 0.35 6.0 1 4
      120 40 0.30 1.5 1 1; 120 40 0.30 1.5 1 4; 120 40 0.30 1.5 1 10; 120 40 0.30 1.5 4 1; 120 40 0.30 1.5 10 1
      120 40 0.10 1.5 1 4; 120 40 0.30 1.5 1 4; 120 40 0.50 1.5 1 4; 120 40 0.70 1.5 1 4; 120 40 0.90 1.5 1 4];
LIM = 5000;
fprintf('\n PART D  default runs (limit 500) and runs with the limit raised to %d, with and without relaxation\n', LIM);
fprintf(' %-26s | %5s %11s %6s | %5s %5s %11s %6s %8s | %5s %5s %11s %6s %8s\n', 'run', 'iter', 'c (500)', 'conc', ...
        'conv', 'iter', 'c', 'conc', 'dc (%)', 'conv', 'iter', 'c', 'MODphi', 'dc (%)');
nD = size(ex,1) + size(t5,1);  Dt = zeros(nD, 18);  lab = cell(nD, 1);
for k = 1:nD
    if k <= size(ex,1)
        [e, nx, ny, vf] = ex{k,:};  r = 1.5;  o = struct();
        lab{k} = sprintf('Ex%d', e);  grp = 4;
    else
        q = t5(k - size(ex,1), :);  e = 2;  nx = q(1);  ny = q(2);  vf = q(3);  r = q(4);
        o = struct('E_c', q(5), 'E_s', q(6), 'rmin_phi', r);
        lab{k} = sprintf('T5 %dx%d b%.2f r%.1f E%g/%g', nx, ny, vf, r, q(5), q(6));  grp = 5;
    end
    RN = 'RN';  dev = 0;
    v = zeros(3, 5);   % rows: default, relaxation, no relaxation; [converged iterations c concrete MODphi]
    for m = 1:3
        om = o;  om.no_damp = (m == 3);
        if m == 1
            om.tag = sprintf('conv500_%d', k);
        else
            om.max_loop = LIM;  om.tag = sprintf('conv%d_%s_%d', LIM, RN(m - 1), k);
        end
        [x, phi, info] = run_r(nx, ny, vf, r, e, om);
        if m == 2 && info.loop > 500   % largest deviation from the compliance at 500 iterations
            dev = 100*max(abs(info.c_hist(500:end)/info.c_hist(500) - 1));
        end
        v(m,:) = [info.converged, info.loop, info.c_hist(end), 100*sum(x(:).*phi(:))/sum(x(:)), 400*sum(x(:).*phi(:).*(1 - phi(:)))/sum(x(:))];
    end
    Dt(k,:) = [grp, v(1,1:4), v(2,:), 100*(v(2,3)/v(1,3) - 1), v(3,:), 100*(v(3,3)/v(2,3) - 1), dev];
    fprintf(' %-26s | %5d %11.6g %6.2f | %5d %5d %11.6g %6.2f %8.2f | %5d %5d %11.6g %6.2f %8.2f\n', lab{k}, v(1,2), v(1,3), v(1,4), ...
            v(2,1), v(2,2), v(2,3), v(2,4), Dt(k,11), v(3,1), v(3,2), v(3,3), v(3,5), Dt(k,17));
end
for k = 1:size(ex,1)   % the default runs repeat Part A
    if abs(Dt(k,4)/cA(k) - 1) > 1e-9, warning('Part D: Ex%d differs from Part A', k); end
end
[~, iu] = unique(lab, 'stable');  one = false(nD, 1);  one(iu) = true;   % Ec/Es = 1/4 and beta = 0.3 are the same run
cont = one & Dt(:,3) == 500;        % runs that stopped at the limit of 500 iterations
both = one & Dt(:,6) == 1 & Dt(:,12) == 1 & ~contains(lab, 'b0.10');   % beta = 0.1 stops early in both cases
fprintf('\n continued runs: compliance within %.2f%% of that at 500 iterations when Eq. (8) was met; within %.2f%% over the run when it was not; concrete fraction changed by at most %.2f percentage points\n', ...
        max(abs(Dt(cont & Dt(:,6) == 1, 11))), max(Dt(cont & Dt(:,6) == 0, 18)), max(abs(Dt(cont, 9) - Dt(cont, 5))));
fprintf(' runs that met Eq. (8) with and without relaxation: compliance differs by %.2f%% to %.2f%% (except beta = 0.1)\n', ...
        min(Dt(both, 17)), max(Dt(both, 17)));
fprintf(' met Eq. (8) only with relaxation: %d runs, only without relaxation: %d runs\n', nnz(one & Dt(:,6) == 1 & Dt(:,12) == 0), nnz(one & Dt(:,6) == 0 & Dt(:,12) == 1));

writetable(array2table(A, 'VariableNames', {'example', 'converged', 'iterations', 'largest_density_change_last', ...
           'mean_change_last', 'largest_change_last', 'elements_changing_pct', 'max_increase_after20_pct', ...
           'final_over_min_pct', 'concrete_pct'}), 'convergence_table4.csv');
TD = array2table(Dt, 'VariableNames', {'table', 'default_converged', 'default_iterations', 'default_compliance', 'default_concrete_pct', ...
                 'relax_converged', 'relax_iterations', 'relax_compliance', 'relax_concrete_pct', 'relax_MODphi_pct', 'relax_vs_default_pct', ...
                 'norelax_converged', 'norelax_iterations', 'norelax_compliance', 'norelax_concrete_pct', 'norelax_MODphi_pct', 'norelax_vs_relax_pct', 'relax_max_deviation_from_500_pct'});
TD = [table(lab, 'VariableNames', {'run'}), TD];
writetable(TD, 'convergence_5000.csv');
writetable(array2table(Bt, 'VariableNames', {'beta', 'factors_one', 'converged', 'iterations', 'compliance', ...
           'min_iteration', 'final_over_min_pct', 'variation_last50_pct', 'concrete_pct'}), 'convergence_table5_beta.csv');
writetable(array2table(Ct, 'VariableNames', {'example', 'converged', 'iterations', 'compliance_mrm', 'compliance_one', ...
           'compliance_change_pct', 'concrete_mrm_pct', 'concrete_one_pct'}), 'convergence_table4_factors_one.csv');
fprintf('\n written: convergence_table4.csv, convergence_table5_beta.csv, convergence_table4_factors_one.csv, convergence_5000.csv\n\n');

% ---------------- Part E: beta = 0.1 continued -----------------------------------
run_beta010_continued;
end

function [x, phi, info] = run(nx, ny, vf, e, o) %#ok<INUSD> used inside evalc
o.no_plot = true;
[~, x, phi, ~, info] = evalc('MRMTopRC(nx, ny, vf, 3, 1.5, e, o)');
end

function [x, phi, info] = run_r(nx, ny, vf, r, e, o) %#ok<INUSD> used inside evalc
o.no_plot = true;
[~, x, phi, ~, info] = evalc('MRMTopRC(nx, ny, vf, 3, r, e, o)');
end
