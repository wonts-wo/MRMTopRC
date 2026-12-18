function run_validation_FDM
% RUN_VALIDATION_FDM  Unfiltered compliance sensitivities of MRMTopRC checked
% against central finite differences (paper Section 3.3, second paragraph).
%
%   exact derivatives (self-adjoint compliance)
%       dc/dx_e   = -p*x_e^(p-1)*(phi_e*ce_c + (1-phi_e)*ce_s)
%       dc/dphi_e = -x_e^p*(ce_c - ce_s)
%
%   MRM update quantities actually used by the solver weight these two
%   contributions by the modification factors R_e^c and R_e^s of Eq. (2).
%   They are deliberately different and are NOT expected to match FDM.
%   Setting R_e^c = R_e^s = 1 recovers the exact derivatives identically.
%
%   All derivatives are approximated by central differences,
%       (c(v_e + h) - c(v_e - h)) / (2h),  one element at a time.
%   A perturbation may cross a bound of the design variables; the FE model
%   is defined there, so the same formula is used for every element.
%
%   Part 1 checks ten elements of a random design for three step sizes.
%   Part 2 checks all elements with h = 1e-4, at the random design of Part 1
%   and at the converged design of the same 60 x 20 problem (computed by
%   MRMTopRC, volume fraction 0.3, filter radius 1.5). For every element
%   it reports the normalized error
%       |s_FD - s| / max|s|        (s: exact sensitivity of that variable)
%   and, for the elements with |s| >= 1e-3 max|s|, the relative error
%       |s_FD - s| / |s|.
%   The relative error is not used below this threshold, where |s| is close
%   to zero (mostly void elements of the converged design) and the ratio is
%   governed by the round-off of the finite difference itself.
%   Part 3 repeats Part 1 for step sizes h = 1e-1 ... 1e-10.
%   Output (next to this file): FDM_all_elements.png and .emf (normalized
%   errors of all elements), FDM_step_size.png and .emf (relative error
%   against h), and the result folder of the run for the converged design.

% Run from any folder; about 1 min.
% Paper: maximum relative errors 8.26e-7 (density) and 3.37e-6 (phase) for a
% perturbation of 1e-4 on a 60 x 20 mesh, ten elements, seed 0.
% Part 2 and Part 3: see the printed summary.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University

here = fileparts(mfilename('fullpath'));
addpath(fullfile(fileparts(fileparts(here)), 'src'));
old = cd(here); cleanup = onCleanup(@() cd(old));

nelx = 60; nely = 20; penal = 3;
E_c = 1; E_s = 4; nu_c = 0.20; nu_s = 0.30;
[KEc, KEs] = lk(E_c, E_s, nu_c, nu_s);

nodenrs = reshape(1:(1+nelx)*(1+nely), 1+nely, 1+nelx);
edofVec = reshape(2*nodenrs(1:end-1,1:end-1)+1, nelx*nely, 1);
edofMat = repmat(edofVec,1,8) + repmat([0 1 2*nely+[2 3 0 1] -2 -1], nelx*nely, 1);
iK = reshape(kron(edofMat,ones(8,1))', 64*nelx*nely, 1);
jK = reshape(kron(edofMat,ones(1,8))', 64*nelx*nely, 1);
ndof = 2*(nelx+1)*(nely+1);

node_lb = nely+1;  node_rb = (nely+1)*(nelx+1);
fixeddofs = [2*node_lb-1, 2*node_lb, 2*node_rb];
F = sparse(ndof,1);  F(2*((nely+1)*(nelx/2)+1)) = -1;
freedofs = setdiff(1:ndof, fixeddofs);

rng(0);
x   = 0.30 + 0.60*rand(nely,nelx);
phi = 0.20 + 0.60*rand(nely,nelx);

[c0, dcdx, dcdphi, Rc, Rs, ce_c, ce_s] = analyse(x, phi);
mx = max(abs(dcdx(:)));  mp = max(abs(dcdphi(:)));

fprintf('\n==================================================================\n');
fprintf(' FDM VERIFICATION OF THE COMPLIANCE SENSITIVITIES\n');
fprintf(' mesh %dx%d, p = %g, central differences\n', nelx, nely, penal);
fprintf(' compliance at the test point  c = %.10g\n', c0);
fprintf(' max|dc/dx| = %.4e   max|dc/dphi| = %.4e\n', mx, mp);
fprintf('==================================================================\n');

% ---- elements carrying a non-negligible sensitivity ---------------------
cand = find(abs(dcdx(:)) > 0.01*mx & abs(dcdphi(:)) > 0.01*mp);
idx  = cand(round(linspace(1, numel(cand), 10)));

for dlt = [1e-4 1e-5 1e-6]
    ex = zeros(numel(idx),1);  ep = ex;
    for k = 1:numel(idx)
        e = idx(k);
        xp = x; xp(e) = x(e)+dlt;  cp = analyse(xp, phi);
        xm = x; xm(e) = x(e)-dlt;  cm = analyse(xm, phi);
        ex(k) = abs((cp-cm)/(2*dlt) - dcdx(e))/abs(dcdx(e));
        pp = phi; pp(e) = phi(e)+dlt;  cp = analyse(x, pp);
        pm = phi; pm(e) = phi(e)-dlt;  cm = analyse(x, pm);
        ep(k) = abs((cp-cm)/(2*dlt) - dcdphi(e))/abs(dcdphi(e));
    end
    fprintf('\n delta = %8.1e :  max rel.err  density %9.3e   phase %9.3e\n', ...
            dlt, max(ex), max(ep));
    if dlt == 1e-5
        keep_ex = ex; keep_ep = ep; keep_d = dlt;
    end
end

fprintf('\n------------------------------------------------------------------\n');
fprintf(' element-by-element results at delta = %.0e\n', keep_d);
fprintf(' %6s %16s %16s %11s %11s\n','elem','dc/dx (exact)','dc/dphi (exact)','err(x)','err(phi)');
for k = 1:numel(idx)
    e = idx(k);
    fprintf(' %6d %16.8e %16.8e %11.3e %11.3e\n', ...
            e, dcdx(e), dcdphi(e), keep_ex(k), keep_ep(k));
end

% ---- near-zero elements: FDM itself becomes unreliable ------------------
[~, emin] = min(abs(dcdx(:)));
dlt = 1e-5;
xp = x; xp(emin) = x(emin)+dlt;  cp = analyse(xp, phi);
xm = x; xm(emin) = x(emin)-dlt;  cm = analyse(xm, phi);
fdz = (cp-cm)/(2*dlt);
fprintf('\n near-zero check, element %d :\n', emin);
fprintf('   exact  %.6e   FDM  %.6e   absolute diff %.3e\n', ...
        dcdx(emin), fdz, abs(fdz-dcdx(emin)));
fprintf('   the difference is %.1e of max|dc/dx|, i.e. at the round-off floor\n', ...
        abs(fdz-dcdx(emin))/mx);

% ---- MRM update quantity is a different quantity ------------------------
He_mrm = x.^penal .* (Rc.*ce_c - Rs.*ce_s);
He_ex  = x.^penal .* (ce_c - ce_s);
rel    = abs(He_mrm(idx)-He_ex(idx))./abs(He_ex(idx));
fprintf('\n------------------------------------------------------------------\n');
fprintf(' MRM phase indicator H_e versus the exact -dc/dphi_e\n');
fprintf('   mean R_e^c = %.4f , mean R_e^s = %.4f , R_e^c + R_e^s = %.4f\n', ...
        mean(Rc(:)), mean(Rs(:)), mean(Rc(:)+Rs(:)));
fprintf('   median relative difference %.3f  (intentional, Eq. (2))\n', median(rel));
fprintf('   with R_e^c = R_e^s = 1 the max difference is %.3e\n', ...
        max(abs(x.^penal.*(ce_c-ce_s) - He_ex), [], 'all'));
fprintf('==================================================================\n\n');

% ---- Part 2: all elements at the random and at the converged design ------
[xB, phiB, loopB] = converged_design(nelx, nely, penal);
X = {x, xB};  P = {phi, phiB};
rows = {'Random design', 'Converged design'};
ne = nelx*nely;  dlt = 1e-4;  thr = 1e-3;
Enrm = cell(2,2);
fprintf('==================================================================\n');
fprintf(' ALL %d ELEMENTS, central differences, h = %.0e\n', ne, dlt);
fprintf(' normalized error |s_FD - s| / max|s| of all elements\n');
fprintf(' relative error   |s_FD - s| / |s|  of the elements with |s| >= %.0e max|s|\n', thr);
fprintf('==================================================================\n');
for d = 1:2
    xd = X{d};  pd = P{d};
    [~, gx, gp] = analyse(xd, pd);
    fx = zeros(ne,1);  fp = zeros(ne,1);
    for e = 1:ne
        xp = xd; xp(e) = xd(e)+dlt;  xm = xd; xm(e) = xd(e)-dlt;
        fx(e) = (analyse(xp, pd) - analyse(xm, pd))/(2*dlt);
        pp = pd; pp(e) = pd(e)+dlt;  pm = pd; pm(e) = pd(e)-dlt;
        fp(e) = (analyse(xd, pp) - analyse(xd, pm))/(2*dlt);
    end
    if d == 1
        fprintf('\n %s of Part 1\n', rows{d});
    else
        fprintf('\n %s, %d iterations, c = %.10g\n', rows{d}, loopB, analyse(xd, pd));
    end
    G = {gx(:), fx; gp(:), fp};  lab = {'density', 'phase'};
    for v = 1:2
        g = G{v,1};  f = G{v,2};  gmax = max(abs(g));
        Enrm{d,v} = abs(f - g)/gmax;
        kk = find(abs(g) >= thr*gmax);
        [mr, j] = max(abs(f(kk) - g(kk))./abs(g(kk)));
        fprintf(['   %-7s  normalized, %d elements: max %9.3e   relative, %4d elements: ' ...
                 'max %9.3e (element %d, |s|/max|s| = %.1e)\n'], ...
                lab{v}, ne, max(Enrm{d,v}), numel(kk), mr, kk(j), abs(g(kk(j)))/gmax);
    end
end
plot_all_elements(Enrm, rows, 'FDM_all_elements');
fprintf('\n figure: FDM_all_elements.png, FDM_all_elements.emf\n');
fprintf('==================================================================\n\n');

% ---- Part 3: step size, ten elements of Part 1 ----------------------------
hs = 10.^(-1:-0.5:-10);
Hx = zeros(numel(idx), numel(hs));  Hp = Hx;
for j = 1:numel(hs)
    for k = 1:numel(idx)
        e = idx(k);  hj = hs(j);
        xp = x; xp(e) = x(e)+hj;  xm = x; xm(e) = x(e)-hj;
        Hx(k,j) = abs((analyse(xp, phi) - analyse(xm, phi))/(2*hj) - dcdx(e))/abs(dcdx(e));
        pp = phi; pp(e) = phi(e)+hj;  pm = phi; pm(e) = phi(e)-hj;
        Hp(k,j) = abs((analyse(x, pp) - analyse(x, pm))/(2*hj) - dcdphi(e))/abs(dcdphi(e));
    end
end
fprintf('==================================================================\n');
fprintf(' STEP SIZE, ten elements of Part 1, maximum relative error\n');
fprintf('==================================================================\n');
fprintf(' %9s %12s %12s\n', 'h', 'density', 'phase');
for j = 1:numel(hs)
    fprintf(' %9.1e %12.3e %12.3e\n', hs(j), max(Hx(:,j)), max(Hp(:,j)));
end
[~, jx] = min(max(Hx));  [~, jp] = min(max(Hp));
fprintf(' smallest maximum error at h = %.1e (density) and h = %.1e (phase)\n', hs(jx), hs(jp));
plot_step_size(hs, Hx, Hp, dlt, 'FDM_step_size');
fprintf(' figure: FDM_step_size.png, FDM_step_size.emf\n');
fprintf('==================================================================\n\n');

% =========================================================================
    function [c, dcdx, dcdphi, Rc, Rs, ce_c, ce_s] = analyse(xx, pp)
        xp_v  = xx(:).^penal;  phi_v = pp(:);
        sK = reshape(KEc(:)*(xp_v.*phi_v)' + KEs(:)*(xp_v.*(1-phi_v))', 64*nelx*nely, 1);
        K  = sparse(iK,jK,sK); K = (K+K')/2;
        U  = zeros(ndof,1);
        U(freedofs) = K(freedofs,freedofs)\F(freedofs);
        Ue = U(edofMat);
        ce_c = reshape(sum((Ue*KEc).*Ue,2), nely, nelx);
        ce_s = reshape(sum((Ue*KEs).*Ue,2), nely, nelx);
        c = sum(xp_v .* (phi_v.*ce_c(:) + (1-phi_v).*ce_s(:)));
        if nargout > 1
            dcdx   = -penal*xx.^(penal-1) .* (pp.*ce_c + (1-pp).*ce_s);
            dcdphi = -xx.^penal .* (ce_c - ce_s);
        end
        if nargout > 4
            B = B0();
            D_c = E_c/(1-nu_c^2)*[1 nu_c 0; nu_c 1 0; 0 0 (1-nu_c)/2];
            D_s = E_s/(1-nu_s^2)*[1 nu_s 0; nu_s 1 0; 0 0 (1-nu_s)/2];
            st  = B*Ue';
            sg  = phi_v'.*(D_c*st) + (1-phi_v)'.*(D_s*st);
            sa  = (sg(1,:)+sg(2,:))/2;  sr = sqrt(((sg(1,:)-sg(2,:))/2).^2 + sg(3,:).^2);
            s1  = sa+sr;  s2 = sa-sr;
            ea  = (st(1,:)+st(2,:))/2;  er = sqrt(((st(1,:)-st(2,:))/2).^2 + (st(3,:)/2).^2);
            e1  = ea+er;  e2 = ea-er;
            Ecc = (s1<0).*s1.*e1 + (s2<0).*s2.*e2;
            Ett = (s1>0).*s1.*e1 + (s2>0).*s2.*e2;
            den = Ecc+Ett;  den(abs(den)<1e-30) = 1e-30;
            Rc = max(1e-6, reshape(Ecc./den, nely, nelx));
            Rs = max(1e-6, reshape(Ett./den, nely, nelx));
        end
    end
end

% =========================================================================
function [x, phi, loop] = converged_design(nelx, nely, penal) %#ok<INUSD> used inside evalc
% converged design of the test problem (simple beam loaded at the top of mid-span, example = 1
% of MRMTopRC) on the 60 x 20 mesh, volume fraction 0.3, filter radius 1.5
[~, x, phi, ~, info] = evalc(['MRMTopRC(nelx, nely, 0.30, penal, 1.5, 1, ' ...
                              'struct(''no_plot'', true, ''tag'', ''fdm''))']);
loop = info.loop;
if ~info.converged
    warning('FDM:notConverged', 'The design of Ex1 did not meet Eq. (8) within %d iterations.', loop);
end
end

function plot_all_elements(Enrm, rows, fname)
% normalized errors of all elements: one row per design, density and phase in columns
FONT = 'Times New Roman';
fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 17 10.5], 'Visible', 'off');
set(fig, 'DefaultTextFontName', FONT, 'DefaultAxesFontName', FONT);
tl = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
cols = {[0 0.447 0.741], [0.850 0.325 0.098]};
vars = {'density', 'phase'};
lo = -12;  hi = -6;            % values below 10^lo are drawn as triangles on the lower edge
for d = 1:2
    for v = 1:2
        ax = nexttile(tl);  hold(ax, 'on');
        n = numel(Enrm{d,v});  low = Enrm{d,v} < 10^lo;
        plot(ax, find(~low), Enrm{d,v}(~low), '.', 'Color', cols{v}, 'MarkerSize', 4);
        plot(ax, find(low), 1.2*10^lo*ones(nnz(low),1), 'v', 'Color', cols{v}, 'MarkerSize', 3);
        m = max(Enrm{d,v});  ex = floor(log10(m));
        set(ax, 'YScale', 'log', 'FontSize', 9, 'XLim', [0 n], 'XTick', 0:300:n, 'YLim', 10.^[lo hi], ...
                'YTick', 10.^(lo:hi), 'YMinorTick', 'off', 'TickDir', 'in', 'Box', 'on');
        title(ax, sprintf('(%c) %s, %s', 'a' + 2*(d-1) + v - 1, rows{d}, vars{v}), ...
              'FontWeight', 'normal', 'FontSize', 9, 'Interpreter', 'none');
        note = sprintf('all %d elements, max %.1f %s 10%s', n, m/10^ex, char(215), superscript(ex));
        if any(low), note = sprintf('%s (%d below 10%s)', note, nnz(low), superscript(lo)); end
        text(ax, 0.02, 0.96, note, 'Units', 'normalized', ...
             'VerticalAlignment', 'top', 'FontSize', 8, 'Interpreter', 'none');
        if v == 1, ylabel(ax, 'Normalized error'); end
        if d == 2, xlabel(ax, 'Element number'); end
    end
end
exportgraphics(fig, [fname '.png'], 'Resolution', 300);
if ispc, exportgraphics(fig, [fname '.emf'], 'ContentType', 'vector'); end   % EMF is Windows only
close(fig);
end

function plot_step_size(hs, Hx, Hp, h0, fname)
% relative error against the step size: thin lines per element, thick line the maximum
FONT = 'Times New Roman';
fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 17 6.8], 'Visible', 'off');
set(fig, 'DefaultTextFontName', FONT, 'DefaultAxesFontName', FONT);
tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
H = {Hx, Hp};  cols = {[0 0.447 0.741], [0.850 0.325 0.098]};  vars = {'density', 'phase'};
for v = 1:2
    ax = nexttile(tl);  hold(ax, 'on');
    light = 1 - 0.35*(1 - cols{v});
    for k = 1:size(H{v}, 1)
        plot(ax, hs, H{v}(k,:), '-', 'Color', light, 'LineWidth', 0.6);
    end
    mx = max(H{v});
    plot(ax, hs, mx, '-', 'Color', cols{v}, 'LineWidth', 1.5);
    i2 = 1:5;  i1 = numel(hs)-4:numel(hs);                   % reference slopes
    plot(ax, hs(i2), 4*mx(1)*(hs(i2)/hs(1)).^2, 'k--', 'LineWidth', 0.7);
    plot(ax, hs(i1), 4*mx(end)*(hs(i1)/hs(end)).^-1, 'k--', 'LineWidth', 0.7);
    text(ax, hs(3), 4*mx(1)*(hs(3)/hs(1))^2, [char(8733) ' h' char(178) '  '], ...
         'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle', 'FontSize', 8, 'Interpreter', 'none');
    text(ax, hs(end-2), 4*mx(end)*(hs(end-2)/hs(end))^-1, ['  ' char(8733) ' h' char([8315 185])], ...
         'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle', 'FontSize', 8, 'Interpreter', 'none');
    xline(ax, h0, ':', 'Color', [0.25 0.25 0.25], 'LineWidth', 0.9);
    text(ax, h0, 10, ['  h = 10' superscript(round(log10(h0)))], 'Units', 'data', ...
         'VerticalAlignment', 'top', 'FontSize', 8, 'Interpreter', 'none');
    set(ax, 'XScale', 'log', 'YScale', 'log', 'FontSize', 9, 'XLim', [min(hs) max(hs)], ...
            'XTick', 10.^(-10:2:-2), 'YLim', [1e-9 1e1], 'YTick', 10.^(-8:2:0), ...
            'XMinorTick', 'off', 'YMinorTick', 'off', 'TickDir', 'in', 'Box', 'on');
    title(ax, sprintf('(%c) %s, ten test elements', 'a' + v - 1, ...
          [upper(vars{v}(1)) vars{v}(2:end)]), 'FontWeight', 'normal', 'FontSize', 9, 'Interpreter', 'none');
    xlabel(ax, 'Step size h');
    if v == 1, ylabel(ax, 'Relative error'); end
end
exportgraphics(fig, [fname '.png'], 'Resolution', 300);
if ispc, exportgraphics(fig, [fname '.emf'], 'ContentType', 'vector'); end   % EMF is Windows only
close(fig);
end

function s = superscript(n)
% integer written with Unicode superscript characters (avoids TeX spacing)
digit = [8304 185 178 179 8308:8313];
s = num2str(n);
for i = 1:numel(s)
    if s(i) == '-', s(i) = char(8315); else, s(i) = char(digit(s(i) - '0' + 1)); end
end
end
