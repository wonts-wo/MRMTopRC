function run_table4_timing
% RUN_TABLE4_TIMING  Runtimes of Table 4 and the time shares of the solver
% steps stated in paper Section 2.3.
%   After one warm-up run (discarded), the six examples are run three times,
%   with a 5-s pause before every timed run so that the saving of the previous
%   run does not overlap the next measurement. The solver's own timers
%   (t_total, t_fe, t_sens, t_oc, see src/MRMTopRC.m) are read back from
%   results.mat and written to table4_timing.csv; Table 4 uses t_total of the
%   first pass. Runtimes depend on the machine (paper: Intel Core i7-14700K,
%   32 GB RAM, MATLAB R2025b, Windows 11).
%
% Run from any folder; the result folders are written next to this file.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University

here = fileparts(mfilename('fullpath'));
addpath(fullfile(fileparts(fileparts(here)), 'src'));
old = cd(here); cleanup = onCleanup(@() cd(old));
set(0, 'DefaultFigureVisible', 'off');
fprintf('MATLAB %s | %s\n', version, datestr(now));
cases = [240 40 0.30 1; 120 40 0.30 2; 100 100 0.40 3; 200 100 0.30 4; 320 100 0.25 5; 200 40 0.20 6];
MRMTopRC(60, 20, 0.30, 3, 1.5, 2, struct('tag', 'warmup')); close all;
fid = fopen(fullfile(here, 'table4_timing.csv'), 'w');
fprintf(fid, 'rep,example,nelx,nely,volfrac,elements,iterations,t_total,t_fe,t_sens,t_oc,t_call,conc_ratio\n');
for rep = 1:3
    for k = 1:size(cases, 1)
        nx = cases(k,1); ny = cases(k,2); vf = cases(k,3); ex = cases(k,4);
        tag = sprintf('q%d', rep); pause(5);
        tc = tic;
        MRMTopRC(nx, ny, vf, 3, 1.5, ex, struct('tag', tag));
        t_call = toc(tc);
        close all;
        folder = sprintf('MRMTopRC_ex%d_n%dx%d_v%.2f_p%.0f_r%.1f_%s', ex, nx, ny, vf, 3, 1.5, tag);
        r = load(fullfile(here, folder, 'results.mat'));
        fprintf(fid, '%d,%d,%d,%d,%.2f,%d,%d,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f\n', rep, ex, nx, ny, vf, nx*ny, r.loop, ...
                r.t_total, r.t_fe, r.t_sens, r.t_oc, t_call, r.conc_ratio);
        fprintf('== pass %d Ex%d: %d iterations, %.2f s (finite element analysis %.0f%%)\n', rep, ex, r.loop, ...
                r.t_total, 100*r.t_fe/r.t_total);
    end
end
fclose(fid);
fprintf('done %s\n', datestr(now));
end
