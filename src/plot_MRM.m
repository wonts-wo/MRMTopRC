function plot_MRM(res)
% PLOT_MRM  Render and save the MRM result figures (final layout + convergence).
%   Visualization is isolated from MRMTopRC so the solver file stays
%   algorithm-focused (88-line style). Produces, inside res.folder_name:
%     final_result.png / .fig       — final material distribution + BC/load overlay
%     convergence_graphs.png / .fig — compliance, MOD_x, MOD_ϕ, TCE histories
%
%   res is a struct with fields:
%     x, phi              final density / phase maps (nely x nelx)
%     nelx, nely, volfrac problem size and volume fraction
%     example, loop, c  example id, iteration count, final compliance
%     conc_ratio, steel_ratio                material split
%     c_hist, MODx_hist, MODphi_hist, TCE_hist   convergence histories
%     t_total             total runtime (s)
%     folder_name         output directory
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University
%
% This program is free software: you can redistribute it and/or modify
% it under the terms of the GNU General Public License as published by
% the Free Software Foundation, either version 3 of the License, or
% (at your option) any later version.
%
% This program is distributed in the hope that it will be useful,
% but WITHOUT ANY WARRANTY; without even the implied warranty of
% MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
% GNU General Public License for more details.
%
% You should have received a copy of the GNU General Public License
% along with this program.  If not, see <https://www.gnu.org/licenses/>.

x = res.x;  phi = res.phi;  nelx = res.nelx;  nely = res.nely;
example = res.example;  loop = res.loop;  folder_name = res.folder_name;

%% ── FINAL MATERIAL DISTRIBUTION FIGURE ─────────────────────────────────
rgb = zeros(nely, nelx, 3);
rgb(:,:,1) = 1 - x + x.*phi;
rgb(:,:,2) = 1 - x;
rgb(:,:,3) = 1 - x + x.*(1-phi);
rgb = min(max(rgb, 0), 1);

fig1 = figure('Color','w', 'WindowStyle','docked', ...
              'Name', sprintf('MRMTopRC Ex%d — final layout', example));
image(rgb); axis equal tight;
set(gca, 'XTick', 0.5:10:nelx+0.5, 'XTickLabel', 0:10:nelx, ...
         'YTick', 0.5:10:nely+0.5, 'YTickLabel', 0:10:nely);
xlabel('x (elements)'); ylabel('y (elements)');
title(sprintf(['Ex%d  %dx%d  Vf=%.2f  iter=%d  c=%.3f\n' ...
               '[ red = concrete   blue = steel   white = void ]  ' ...
               'concrete %.1f%%, steel %.1f%%'], ...
              example, nelx, nely, res.volfrac, loop, res.c, ...
              res.conc_ratio*100, res.steel_ratio*100), ...
      'FontWeight', 'bold', 'FontSize', 12);

% Overlay boundary conditions and loads
hold on;
draw_bc_load(example, nelx, nely);
hold off;

saveas(fig1, fullfile(folder_name, 'final_result.png'));
saveas(fig1, fullfile(folder_name, 'final_result.fig'));

%% ── CONVERGENCE GRAPHS (2 x 2) ─────────────────────────────────────────
fig2 = figure('Color','w', 'WindowStyle','docked', ...
              'Name', sprintf('MRMTopRC Ex%d — convergence', example));

subplot(2,2,1);
plot(1:loop, res.c_hist, 'k-', 'LineWidth', 2); grid on;
xlabel('Iteration'); ylabel('Compliance c');
title('Objective (compliance)', 'FontWeight', 'bold');

subplot(2,2,2);
plot(1:loop, res.MODx_hist, 'r-', 'LineWidth', 2); grid on;
xlabel('Iteration'); ylabel('MOD_x (%)');
title('Density discreteness', 'FontWeight', 'bold');

subplot(2,2,3);
plot(1:loop, res.MODphi_hist, 'b-', 'LineWidth', 2); grid on;
xlabel('Iteration'); ylabel('MOD_\phi (%)');
title('Phase discreteness', 'FontWeight', 'bold');

subplot(2,2,4);
plot(1:loop, res.TCE_hist, 'Color', [0 0.6 0], 'LineWidth', 2); grid on;
xlabel('Iteration'); ylabel('TCE (%)');
title('Tension-Compression Error', 'FontWeight', 'bold');

stop_txt = 'converged';
if isfield(res, 'converged') && ~res.converged, stop_txt = 'stopped at the iteration limit'; end
sgtitle(sprintf('MRMTopRC Ex%d — convergence history (%d iter, %s, %.1f s)', ...
                example, loop, stop_txt, res.t_total), 'FontWeight','bold', 'FontSize', 13);
saveas(fig2, fullfile(folder_name, 'convergence_graphs.png'));
saveas(fig2, fullfile(folder_name, 'convergence_graphs.fig'));
end

%% ── LOCAL: draw boundary conditions and load arrows on Figure 1 ────────
function draw_bc_load(example, nelx, nely)
% Overlays support markers, load arrows, and passive-region borders on the
% currently active axes (image coordinates: x -> right, y -> down).
%   Pin       : black triangle
%   Roller    : black circle
%   Load      : red arrow with 'P' label
%   Passive   : yellow dashed rectangle (Ex3 void)
switch example
    case 1  % Center top load, simply supported
        plot(0.5,      nely+0.5, 'k^', 'MarkerSize', 12, ...
             'MarkerFaceColor', 'w', 'LineWidth', 2);
        plot(nelx+0.5, nely+0.5, 'ko', 'MarkerSize', 10, ...
             'MarkerFaceColor', 'w', 'LineWidth', 2);
        quiver(nelx/2, -1, 0, 1.5, 0, 'r', 'LineWidth', 2.5, 'MaxHeadSize', 1.5);
        text(nelx/2, -2, 'P', 'Color', 'r', 'FontSize', 12, ...
             'FontWeight', 'bold', 'HorizontalAlignment', 'center');

    case 2  % MBB: left symmetry, right bottom roller
        plot([0.5 0.5], [0.5 nely+0.5], 'c--', 'LineWidth', 2);
        text(1, nely/2, 'sym', 'Color', 'c', 'FontSize', 10, 'FontWeight', 'bold');
        plot(nelx+0.5, nely+0.5, 'ko', 'MarkerSize', 10, ...
             'MarkerFaceColor', 'w', 'LineWidth', 2);
        quiver(0.5, -1, 0, 1.5, 0, 'r', 'LineWidth', 2.5, 'MaxHeadSize', 1.5);
        text(0.5, -2, 'P', 'Color', 'r', 'FontSize', 12, ...
             'FontWeight', 'bold', 'HorizontalAlignment', 'center');

    case 3  % L-shaped cantilever: top-left fixed, tip load, upper-right void
        fix_cols = round(0.4*nelx);
        fill([0.5, fix_cols+0.5, fix_cols+0.5, 0.5], ...
             [-1.5, -1.5, 0, 0], [0.4 0.4 0.4], ...
             'FaceAlpha', 0.5, 'EdgeColor', 'k', 'LineWidth', 1.5);
        for fc = 1:fix_cols
            plot([fc-0.5 fc+0.5], [-0.3 -0.3], 'k-', 'LineWidth', 1);
        end
        text(fix_cols/2, -2.2, 'fixed', 'Color', 'k', 'FontSize', 10, ...
             'HorizontalAlignment', 'center', 'FontWeight', 'bold');
        step_row = round(0.6*nely);
        quiver(nelx, step_row-2, 0, 2, 0, 'r', 'LineWidth', 2.5, 'MaxHeadSize', 1.5);
        text(nelx+2, step_row, 'P', 'Color', 'r', 'FontSize', 12, 'FontWeight', 'bold');
        void_ex = round(0.4*nelx);  void_ey = round(0.6*nely);
        plot([void_ex+0.5, nelx+0.5, nelx+0.5, void_ex+0.5, void_ex+0.5], ...
             [0.5, 0.5, void_ey+0.5, void_ey+0.5, 0.5], ...
             'y--', 'LineWidth', 1.5);

    case 4  % Cantilever: left edge fixed, downward point load at right-bottom
        fill([-1.5, 0.5, 0.5, -1.5], [0.5, 0.5, nely+0.5, nely+0.5], ...
             [0.4 0.4 0.4], 'FaceAlpha', 0.5, ...
             'EdgeColor', 'k', 'LineWidth', 1.5);
        for k = 1:6
            yk = 0.5 + (k-1)*(nely/5);
            plot([-1.5 -0.5], [yk yk], 'k-', 'LineWidth', 1);
        end
        text(-2, nely/2, 'fixed', 'Color', 'k', 'FontSize', 10, ...
             'FontWeight', 'bold', 'HorizontalAlignment', 'center', ...
             'Rotation', 90);
        quiver(nelx, nely-2, 0, 2.5, 0, 'r', 'LineWidth', 2.5, 'MaxHeadSize', 1.5);
        text(nelx+2, nely+0.5, 'P', 'Color', 'r', 'FontSize', 12, ...
             'FontWeight', 'bold', 'HorizontalAlignment', 'center');

    case 5  % Arch bridge (Ex. 4.16): UDL on top row, pin/roller at bottom
        n_arr = min(20, nelx);
        arr_x = linspace(1, nelx, n_arr);
        for k = 1:n_arr
            quiver(arr_x(k), -2, 0, 1.5, 0, 'r', ...
                   'LineWidth', 1.2, 'MaxHeadSize', 0.6);
        end
        text(nelx/2, -3.5, 'q (UDL on deck)', 'Color', 'r', ...
             'FontSize', 11, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
        plot(0.5,      nely+0.5, 'k^', 'MarkerSize', 12, ...
             'MarkerFaceColor', 'w', 'LineWidth', 2);
        plot(nelx+0.5, nely+0.5, 'k^', 'MarkerSize', 12, ...
             'MarkerFaceColor', 'w', 'LineWidth', 2);
        void_ex = [round(40/160*nelx)+1, round(120/160*nelx)];
        void_ey = round(35/50*nely)+1;
        plot([void_ex(1)-0.5, void_ex(2)+0.5, void_ex(2)+0.5, void_ex(1)-0.5, void_ex(1)-0.5], ...
             [void_ey-0.5, void_ey-0.5, nely+0.5, nely+0.5, void_ey-0.5], ...
             'y--', 'LineWidth', 1.5);

    case 6  % Composite river bridge (Ex. 4.14 / Fig. 4.25): UDL on bottom deck, base bearings
        n_arr = min(20, nelx);
        arr_x = linspace(1, nelx, n_arr);
        for k = 1:n_arr
            quiver(arr_x(k), nely-2.5, 0, 2, 0, 'r', ...
                   'LineWidth', 1.2, 'MaxHeadSize', 0.6);
        end
        text(nelx/2, nely-4, 'q (UDL on deck)', 'Color', 'r', ...
             'FontSize', 11, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
        % roadway deck (fixed-solid bottom row) outline
        plot([0.5, nelx+0.5], [nely-0.5, nely-0.5], 'k-', 'LineWidth', 1.5);
        % bearings at the base: left = pin (triangle), other three = rollers (circles)
        sup_cols = [1, round(0.2*nelx)+1, round(0.8*nelx)+1, nelx+1];
        for ii = 1:numel(sup_cols)
            cx = sup_cols(ii) - 0.5;
            if ii == 1
                plot(cx, nely+0.5, 'k^', 'MarkerSize', 12, ...
                     'MarkerFaceColor', 'w', 'LineWidth', 2);   % pin (x & y)
            else
                plot(cx, nely+0.5, 'ko', 'MarkerSize', 10, ...
                     'MarkerFaceColor', 'w', 'LineWidth', 2);   % roller (y only)
            end
        end
end
end
