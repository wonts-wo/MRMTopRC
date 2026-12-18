function run_validation_Cai
% RUN_VALIDATION_CAI  Material assignment checked with the two benchmarks of
% Cai (2011), Struct Multidisc Optim 43:827-835 (paper Section 3.3, third
% paragraph, and Fig. 7).
%   The phase is fixed to steel (phi = 0) or to concrete (phi = 1), so that only
%   the tensile or the compressive part of the element energy drives the density
%   update, as in the tension-only and compression-only formulations of Cai.
%   All runs use p = 3, r = 1.5, E_c = E_s, nu_c = nu_s = 0.2 and the stopping
%   criterion of Cai, |cbar_k - cbar_(k-1)| / cbar_(k-1) <= 1e-4, where cbar is
%   the objective of Cai (element energy weighted by the modification factors).
%     Benchmark 1: 60 x 71 elements, volume fraction 0.12, four fixed corners,
%                  uniform load on a non-design solid row at mid-height.
%     Benchmark 2: 40 x 40 elements, volume fraction 0.20, clamped edges,
%                  couple around the centre.
%   Output (next to this file): Fig7a-d_*.png and .emf, the four panels of
%   Fig. 7 (red: compression-preferring material, blue: tension-preferring
%   material, white: void), and the mean density difference between the two
%   layouts of benchmark 2 after mirroring (paper: 2.3e-15).
%
% Run from any folder.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University

here = fileparts(mfilename('fullpath'));
addpath(fullfile(fileparts(fileparts(here)), 'src'));
old = cd(here); cleanup = onCleanup(@() cd(old));
tolC = 1e-4; r = 1.5; HMM = 47.0; BW = 3;          % stopping tolerance, filter radius, panel height (mm), frame (px)

% ---------------- Benchmark 1 -------------------------------------------------
nelx = 60; nely = 71; vf = 0.12;
nodenrs = reshape(1:(nelx+1)*(nely+1), nely+1, nelx+1);
corners = [nodenrs(1,1) nodenrs(end,1) nodenrs(1,end) nodenrs(end,end)];
strip = false(nely, nelx); strip(36, :) = true;                       % non-design solid row
ln = nodenrs(36, :)'; w = ones(nelx+1, 1); w([1 end]) = 0.5;
prob1 = struct('loaddofs', 2*ln, 'loadvals', -5*w/nelx, ...
               'fixeddofs', [2*corners-1, 2*corners], 'fixed_solid', strip);
% ---------------- Benchmark 2 -------------------------------------------------
n2 = 40;
nodenrs2 = reshape(1:(n2+1)^2, n2+1, n2+1);
edge = unique([nodenrs2(1,:) nodenrs2(end,:) nodenrs2(:,1)' nodenrs2(:,end)']);
ci = n2/2 + 1; cj = n2/2 + 1;
nR = nodenrs2(ci, cj+1); nL = nodenrs2(ci, cj-1); nT = nodenrs2(ci-1, cj); nB = nodenrs2(ci+1, cj);
prob2 = struct('loaddofs', [2*nR, 2*nL, 2*nT-1, 2*nB-1], 'loadvals', [1 -1 -1 1], ...
               'fixeddofs', [2*edge-1, 2*edge]);

cases = {'Fig7a_benchmark1_tension',     nelx, nely, vf,   prob1, 0, 16
         'Fig7b_benchmark1_compression', nelx, nely, vf,   prob1, 1, 16
         'Fig7c_benchmark2_tension',     n2,   n2,   0.20, prob2, 0, 28
         'Fig7d_benchmark2_compression', n2,   n2,   0.20, prob2, 1, 28};
fprintf('\n %-30s %10s\n', 'panel', 'iterations');
X = cell(1, 4);
for k = 1:4
    [name, nx, ny, v, prob, ph, pxel] = cases{k, :};
    base = struct('E_c', 1, 'E_s', 1, 'nu_c', 0.2, 'nu_s', 0.2, 'problem', prob, ...
                  'chg_tol', 0, 'no_plot', true, 'phi_fix', ph);
    [ks, info] = cai_stop(nx, ny, v, r, base, tolC, sprintf('cai_%d', k));
    X{k} = info.x_eval;
    img = layout_image(info.x_eval, info.phi_eval, pxel, BW);
    write_emf_image([name '.emf'], img, HMM);
    imwrite(img, [name '.png'], 'ResolutionUnit', 'meter', ...
            'XResolution', 1000*size(img,1)/HMM, 'YResolution', 1000*size(img,1)/HMM);
    fprintf(' %-30s %10d\n', name, ks);
end
mir = mean(abs(X{3}(:) - reshape(fliplr(X{4}), [], 1)));
fprintf('\n benchmark 2: mean |x_tension - mirror(x_compression)| = %.1e\n\n', mir);
end

function [ks, info] = cai_stop(nelx, nely, vf, r, base, tolC, tag)
% iteration at which the relative change of the objective of Cai first drops to
% tolC, and the solver state at that iteration
o = base; o.max_loop = 400; o.tag = [tag '_long'];
evalc('[~, ~, ~, info] = MRMTopRC(nelx, nely, vf, 3, r, 6, o);');
ch = info.cbar_hist; rel = abs(diff(ch)) ./ ch(1:end-1);
ks = find(rel <= tolC, 1) + 1;
o = base; o.max_loop = ks; o.tag = tag;
evalc('[~, ~, ~, info] = MRMTopRC(nelx, nely, vf, 3, r, 6, o);');
end

function img = layout_image(x, phi, pxel, bw)
% RGB picture with pxel x pxel pixels per element and a grey frame of bw pixels
% (concrete = red, steel = blue, void = white, as in plot_MRM)
R = 1 - x.*(1-phi);  G = 1 - x;  B = 1 - x.*phi;
C = uint8(round(255*min(max(cat(3, R, G, B), 0), 1)));
C = repelem(C, pxel, pxel, 1);
[h, w, ~] = size(C);
img = repmat(uint8(64), h+2*bw, w+2*bw, 3);
img(bw+1:bw+h, bw+1:bw+w, :) = C;
end
