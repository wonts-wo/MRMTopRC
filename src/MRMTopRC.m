function [x_out, phi_out, c_out, info_out] = MRMTopRC(nelx, nely, volfrac, penal, rmin, example, opts)
% MRMTOPRC  Vectorized 88-line-style multi-material (MRM) topology optimization for RC.
%
%   Main entry point (Ex1–Ex6). Combines the four vectorized operations of
%   Andreassen et al. (2011) with the two-variable MRM formulation of
%   Gaganelis et al. (2022):
%     - `sparse(iK, jK, sK)` triplet assembly of the global stiffness matrix
%     - `conv2`-based sensitivity filter (no nested loops)
%     - Analytical 2 x 2 principal stress / strain (no per-element `eig`)
%     - Vectorized OC updates for both x and ϕ
%
%   Examples 1-6:
%     1 = center point load  (simply supported beam)
%     2 = MBB (left symmetry, right roller)
%     3 = L-shaped cantilever (upper-right passive void, top-left fixed)
%     4 = cantilever, single load (left fixed, right-bottom tip load)
%     5 = Example 4.16 — arch bridge with distributed load
%     6 = Example 4.14 — bi-material multi-span girder (composite river bridge)
%
%   Material properties.  The subscripts c and s denote the
%   compression-preferring (concrete) and tension-preferring (steel) material,
%   as in the paper; the MATLAB variables below use the ASCII names E_c, E_s,
%   nu_c, nu_s.
%     Examples 1-4 (normalized): E_c = 1, E_s = 4, nu_c = 0.20, nu_s = 0.30.
%       The E_s / E_c = 4 ratio approximates the reinforced-concrete stiffness
%       ratio (~200 000 / 42 000).
%     Example 5  (physical): E_c = 42 000 MPa, E_s = 200 000 MPa,
%       nu_c = 0.20, nu_s = 0.30.
%     Example 6  (physical): E_c = 40 000 MPa, E_s = 200 000 MPa,
%       nu_c = 0.20, nu_s = 0.30  (per Example 4.14).
%       Internally the physical cases rescale to E_c = 1, E_s = E_s / E_c to
%       keep OC bisection numerically stable (topology optimization is
%       scale-invariant in E).
%
%   Outputs (all optional):
%     x_out   final density map (nely x nelx)
%     phi_out final phase map   (nely x nelx)
%     c_out   compliance of the last analysis (see Histories)
%     info_out  (validation/) design and load of the last analysis and histories:
%               x_eval, phi_eval, U, F, loop, c_hist, cbar_hist, converged,
%               chg_x_hist, chg_mean_hist, chg_max_hist
%
%   Stopping.  A run converges when the largest change of the densities in
%   one update is at most 0.01 (Eq. 8), the criterion of Gaganelis (2020,
%   Eq. 4.44) and of the 88-line code. A run that reaches the limit of 500
%   iterations is reported as stopped at the limit, not as converged. The
%   status (converged), the history of the largest density change and, for
%   information, the histories of the mean change of x and phi and of the
%   largest change of x or phi are written to results.mat. Eq. (8) is
%   checked in each iteration, and a run stops at the first iteration in
%   which it is met.
%
%   Histories.  In iteration k the FE analysis is made for the design before
%   the update of that iteration. c_hist(k), TCE_hist(k) and c_out belong to
%   this design, as the compliance printed by the 88-line code. MODx_hist(k),
%   MODphi_hist(k), vol_hist(k), the material ratios and the returned x_out
%   and phi_out belong to the design after the update. The returned design
%   therefore differs from the design of c_out by the last update, whose
%   largest density change is chg_x_hist(end).
%
%   Optional switches (struct opts, never supplied by the Ex1-6 run scripts;
%   used by the scripts in validation/): E_c, E_s, nu_c, nu_s (material
%   properties), mrm_off (modification factors set to one), phi_fix (phase
%   held at a value), problem (loaddofs, loadvals, fixeddofs, fixed_solid,
%   fixed_void), chg_tol and max_loop (stopping), phi_min (lower phase bound,
%   default 0.001), no_plot, no_damp, rmin_phi,
%   tag (suffix of the result folder).
%
%   Results are automatically archived to
%     MRMTopRC_ex{N}_n{nelx}x{nely}_v{volfrac}_p{penal}_r{rmin}/
%   containing final_result.png/.fig, convergence_graphs.png/.fig and
%   results.mat (history arrays, timing breakdown, material ratios).
%
% References:
%   [1] Andreassen et al. (2011). Efficient topology optimization in
%       MATLAB using 88 lines of code. Struct Multidisc Optim, 43:1-16.
%   [2] Gaganelis, G., Mark, P., & Forman, P. (2022).
%       Optimization Aided Design: Reinforced Concrete. John Wiley & Sons.
%
% ADAPTED CODE NOTICE:
%   The vectorized finite-element kernel of this file — the sparse
%   `sparse(iK,jK,sK)` assembly and the DOF-index arrays (nodenrs, edofVec,
%   edofMat, iK, jK) — is ADAPTED from the 88-line topology optimization code
%   top88.m by Andreassen et al. (2011) [1], available at
%   https://www.topopt.mek.dtu.dk/apps-and-software (used for academic
%   purposes; original authorship credited to the DTU TopOpt group).
%   The MRM formulation [2] and all RC-specific additions (examples,
%   two-material stiffness mixing, principal-stress modification factors,
%   phase update, convergence handling, visualization) are the contribution
%   of this work and are released under the GNU General Public License,
%   version 3 or later.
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

if nargin < 6; example = 1; end
if nargin < 7 || isempty(opts); opts = struct(); end   % optional validation knobs (Ex1-6 unaffected)
t_start = tic;

%% ── MATERIAL PROPERTIES ─────────────────────────────────────────────────
use_physE = ismember(example, [5, 6]);
if use_physE
    if example == 6
        E_c_spec = 40000;  E_s_spec = 200000; % Example 4.14 (physical, MPa)
    else
        E_c_spec = 42000;  E_s_spec = 200000; % physical (MPa)
    end
    nu_c = 0.20;       nu_s = 0.30;
    E_c = 1;
    E_s = E_s_spec / E_c_spec;              % stiffness ratio only
    fprintf('  Physical props    : E_c = %g, E_s = %g MPa (ratio %.4f)\n', ...
            E_c_spec, E_s_spec, E_s_spec/E_c_spec);
    fprintf('  Internal normaliz.: E_c = 1, E_s = %.4f (layout invariant)\n', E_s);
else
    E_c  = 1;    E_s  = 4;     % normalized bi-material ratio (~ 200000 / 42000)
    nu_c = 0.20; nu_s = 0.30;
end
% Optional material override (validation only: Young's-modulus-ratio study,
% Gaganelis 2020 Fig. 4.11). Never supplied by the Ex1-6 example calls.
if isfield(opts, 'E_c') && ~isempty(opts.E_c); E_c = opts.E_c; end
if isfield(opts, 'E_s') && ~isempty(opts.E_s); E_s = opts.E_s; end
if isfield(opts, 'nu_c') && ~isempty(opts.nu_c); nu_c = opts.nu_c; end
if isfield(opts, 'nu_s') && ~isempty(opts.nu_s); nu_s = opts.nu_s; end
mrm_off = isfield(opts, 'mrm_off') && ~isempty(opts.mrm_off) && opts.mrm_off;
Rmin_val = 1e-6;
x_min    = 0.001;

%% ── ELEMENT MATRICES ────────────────────────────────────────────────────
[KEc, KEs] = lk(E_c, E_s, nu_c, nu_s);
B = B0();

D_c = E_c/(1-nu_c^2) * [1, nu_c, 0; nu_c, 1, 0; 0, 0, (1-nu_c)/2];
D_s = E_s/(1-nu_s^2) * [1, nu_s, 0; nu_s, 1, 0; 0, 0, (1-nu_s)/2];

%% ── DOF INDEX ARRAYS ─────────────────────────────────────────────────────
% Adapted from top88.m (Andreassen et al., 2011),
% https://www.topopt.mek.dtu.dk/apps-and-software — used for academic purposes.
nodenrs = reshape(1:(1+nelx)*(1+nely), 1+nely, 1+nelx);
edofVec = reshape(2*nodenrs(1:end-1, 1:end-1)+1, nelx*nely, 1);
edofMat = repmat(edofVec, 1, 8) + ...
          repmat([0 1 2*nely+[2 3 0 1] -2 -1], nelx*nely, 1);
iK = reshape(kron(edofMat, ones(8,1))', 64*nelx*nely, 1);
jK = reshape(kron(edofMat, ones(1,8))', 64*nelx*nely, 1);
ndof = 2*(nelx+1)*(nely+1);

%% ── FILTER KERNEL (conv2, no sparse H matrix) ──────────────────────────
[dy, dx] = meshgrid(-ceil(rmin)+1:ceil(rmin)-1, -ceil(rmin)+1:ceil(rmin)-1);
h  = max(0, rmin - sqrt(dx.^2 + dy.^2));
Hs = conv2(ones(nely, nelx), h, 'same');

% Optional phase-indicator filter (validation only, r_phi = r as in Gaganelis [18]).
% Average of He over the radius r_phi with the distance weights max(0, r_phi - d)
% and without density weighting (Gaganelis Eq. 4.25).
% Default OFF -> He stays unfiltered, exactly as in the Ex1-6 examples.
use_phi_filter = isfield(opts, 'rmin_phi') && ~isempty(opts.rmin_phi) && opts.rmin_phi > 0;
if use_phi_filter
    rphi = opts.rmin_phi;
    [dyp, dxp] = meshgrid(-ceil(rphi)+1:ceil(rphi)-1, -ceil(rphi)+1:ceil(rphi)-1);
    hphi  = max(0, rphi - sqrt(dxp.^2 + dyp.^2));
    Hsphi = conv2(ones(nely, nelx), hphi, 'same');
end

%% ── BC AND LOAD VECTOR ─────────────────────────────────────────────────
% Ex1 and Ex7 load the mid-span node, which exists only for an even nelx
% (and, for Ex7, an even nely).
if any(example == [1 7]) && mod(nelx, 2) ~= 0
    error('MRMTopRC:oddNelx', 'Example %d requires an even nelx (got %d).', example, nelx);
end
if example == 7 && mod(nely, 2) ~= 0
    error('MRMTopRC:oddNely', 'Example 7 requires an even nely (got %d).', nely);
end
node_lb   = nely + 1;
node_rb   = (nely+1)*(nelx+1);
fixeddofs = [2*node_lb-1, 2*node_lb, 2*node_rb];

% Load sign convention: KE (Sigmund 88-line) uses mathematical y-UP, so a
% NEGATIVE y-DOF force corresponds to a physically DOWNWARD gravity load.
F = sparse(ndof, 1);
switch example
    case 1
        F(2*((nely+1)*(nelx/2)+1)) = -1;
    case 2
        F(2*1) = -1;
        fixeddofs = [2*(1:nely+1)-1, 2*node_rb];
    case 3
        fix_cols  = round(0.4*nelx);
        top_nodes = 1:nely+1:(nely+1)*fix_cols+1;
        fixeddofs = reshape([2*top_nodes-1; 2*top_nodes], 1, []);
        F(2*((nely+1)*nelx + round(0.6*nely)+1)) = -1;
    case 4  % cantilever: left edge fixed, downward point load at right-bottom
        left_nodes = 1:(nely+1);
        fixeddofs  = reshape([2*left_nodes-1; 2*left_nodes], 1, []);
        F(2*((nely+1)*(nelx+1))) = -1;
    case 5
        top_nodes = 1:nely+1:(nely+1)*nelx+1;
        F(2*top_nodes) = -1000/(nelx+1);
        nd_lb = nely+1; nd_rb = (nely+1)*(nelx+1);
        fixeddofs = [2*nd_lb-1, 2*nd_lb, 2*nd_rb-1, 2*nd_rb];
    case 6  % Ex. 4.14 composite river bridge (Fig. 4.25): UDL on bottom deck, base bearings (1 pin + 3 rollers)
        % Roadway deck = bottom row (tie); the traffic UDL pushes down on the deck.
        bot_nodes = (nely+1)*(1:nelx+1);          % bottom-edge nodes
        F(2*bot_nodes) = -1000/(nelx+1);          % UDL on the deck (downward)
        % Bearings at x = 0, 20, 80, 100 m (spans 20|60|20 over 100 m) -> cols 1, 0.2L, 0.8L, L.
        sup_cols  = [1, round(0.2*nelx)+1, round(0.8*nelx)+1, nelx+1];
        sup_nodes = (nely+1)*sup_cols;            % bottom node of each column
        % One pinned bearing (x & y) at the left abutment; the other three are
        % rollers (vertical only), as in Fig. 4.25.
        fixeddofs = [2*sup_nodes(1)-1, 2*sup_nodes];
    case 7  % fixed-end square beam (Gaganelis 2020 Fig. 4.11b, validation only):
            % both vertical edges fully clamped, central downward point load.
            % Requires even nelx and nely.
        left_nodes  = 1:(nely+1);
        right_nodes = (nely+1)*nelx+1 : (nely+1)*(nelx+1);
        edge_nodes  = [left_nodes, right_nodes];
        fixeddofs   = reshape([2*edge_nodes-1; 2*edge_nodes], 1, []);
        cn = (nely+1)*(nelx/2) + (nely/2 + 1);    % central node
        F(2*cn) = -1;
end
% Optional user-defined loads and supports (validation/ only)
has_prob = isfield(opts, 'problem') && ~isempty(opts.problem);
if has_prob
    F = sparse(ndof, 1);
    F(opts.problem.loaddofs) = opts.problem.loadvals;
    fixeddofs = opts.problem.fixeddofs(:)';
end
nLC = size(F, 2);
U   = zeros(ndof, nLC);
freedofs = setdiff(1:ndof, fixeddofs);

%% ── PASSIVE REGIONS (fixed solid / fixed void masks) ───────────────────
fixed_solid = false(nely, nelx);
fixed_void  = false(nely, nelx);

if example == 3
    % Upper-right quadrant is passive void
    fixed_void(1:round(0.6*nely), round(0.4*nelx)+1:nelx) = true;

elseif example == 5
    % Arch bridge: row 1 is the road deck (solid),
    % rectangle under the deck is the free span (void)
    fixed_solid(1, :) = true;
    fixed_void(round(35/50*nely)+1:nely, round(40/160*nelx)+1:round(120/160*nelx)) = true;

elseif example == 6
    % Composite river bridge (Ex. 4.14 / Fig. 4.25): bottom row is the roadway
    % deck (density fixed solid, phase free so it splits by stress); the design
    % space lies above the deck and no void region is prescribed.
    fixed_solid(nely, :) = true;
end
if has_prob
    fixed_solid = false(nely, nelx); fixed_void = false(nely, nelx);
    if isfield(opts.problem, 'fixed_solid'), fixed_solid = opts.problem.fixed_solid; end
    if isfield(opts.problem, 'fixed_void'),  fixed_void  = opts.problem.fixed_void;  end
end
has_solid = any(fixed_solid(:));
has_void  = any(fixed_void(:));

%% ── INITIALIZE ──────────────────────────────────────────────────────────
phi_min = 0.001;                     % lower phase bound (Eq. 1)
if isfield(opts, 'phi_min') && ~isempty(opts.phi_min); phi_min = opts.phi_min; end
if ~(phi_min > 0 && phi_min < 1)
    error('MRMTopRC:phiMin', 'phi_min must lie between 0 and 1 (got %g).', phi_min);
end
x   = repmat(volfrac, nely, nelx);
phi = repmat(max(0.5, phi_min), nely, nelx);   % initial phase within [phi_min, 1]
if has_solid
    x(fixed_solid)   = 1.0;
    if example ~= 6
        phi(fixed_solid) = 1.0;   % Ex5 (arch): deck fixed as concrete
    end                           % Ex6 (girder): slab kept solid but phase free
end
if has_void
    x(fixed_void) = x_min;
    if example == 5
        phi(fixed_void) = max(0.5, phi_min);
    end
end

% Optional switches (validation/ only)
phi_fix = [];
if isfield(opts, 'phi_fix') && ~isempty(opts.phi_fix); phi_fix = opts.phi_fix; phi(:) = phi_fix; end
skip_plot = isfield(opts, 'no_plot') && ~isempty(opts.no_plot) && opts.no_plot;
want_info = nargout > 3;

%% ── RESULT FOLDER ──────────────────────────────────────────────────────
folder_name = sprintf('MRMTopRC_ex%d_n%dx%d_v%.2f_p%.0f_r%.1f', ...
                      example, nelx, nely, volfrac, penal, rmin);
if isfield(opts, 'tag') && ~isempty(opts.tag)   % validation: keep sweep runs in distinct folders
    folder_name = [folder_name '_' opts.tag];
end
if ~exist(folder_name, 'dir'); mkdir(folder_name); end

fprintf('\n=== MRMTopRC (vectorized 88-line MRM) ===\n');
fprintf('  Grid: %d x %d | volfrac=%.2f | penal=%.1f | rmin=%.2f | Ex%d\n\n', ...
        nelx, nely, volfrac, penal, rmin, example);

%% ── HISTORY ARRAYS ─────────────────────────────────────────────────────
c_hist      = [];
MODx_hist   = [];
MODphi_hist = [];
TCE_hist    = [];
vol_hist    = [];
cbar_hist   = [];   % objective of Cai (2011), filled only when info_out is requested
chg_x_hist    = []; % largest density change per iteration (stopping test, Eq. 8)
chg_mean_hist = []; % mean change of x and phi per iteration (information only)
chg_max_hist  = []; % largest change of x or phi per iteration (information only)
t_fe = 0; t_sens = 0; t_oc = 0;
loop = 0; change = 1;
converged = false; chg_tol = 0.01;   % largest density change (Eq. 8; Gaganelis Eq. 4.44, 88-line code)
if isfield(opts, 'chg_tol') && ~isempty(opts.chg_tol); chg_tol = opts.chg_tol; end
max_loop = 500;
if isfield(opts, 'max_loop') && ~isempty(opts.max_loop); max_loop = opts.max_loop; end
% With the relative move limit of 20%, the first update changes the densities
% by at most 0.2*volfrac, so a very low volfrac can meet Eq. (8) at once.
if 0.2*volfrac <= chg_tol
    warning('MRMTopRC:lowVolfrac', ['volfrac = %g: the first density update is at most %g, ' ...
            'so Eq. (8) with chg_tol = %g can be met in the first iteration. Use a smaller chg_tol.'], ...
            volfrac, 0.2*volfrac, chg_tol);
end

fprintf('  Iter    c         Vol    MODx    MODphi   TCE     chg_x\n');
fprintf('  %s\n', repmat('-', 1, 60));

%% ── MAIN OPTIMIZATION LOOP ─────────────────────────────────────────────
while ~converged && loop < max_loop
    loop = loop + 1;

    % 1. FE ANALYSIS (vectorized sparse assembly)
    t0    = tic;
    xp_v  = x(:).^penal;
    phi_v = phi(:);
    sK = reshape(KEc(:)*(xp_v.*phi_v)' + KEs(:)*(xp_v.*(1-phi_v))', ...
                 64*nelx*nely, 1);
    K = sparse(iK, jK, sK); K = (K+K')/2;
    U(freedofs, :) = K(freedofs, freedofs) \ F(freedofs, :);
    t_fe = t_fe + toc(t0);

    % 2. SENSITIVITY (vectorized, aggregated over load cases)
    t0     = tic;
    ce_c = zeros(nely, nelx);
    ce_s = zeros(nely, nelx);
    Ec_e = zeros(1, nelx*nely);
    Et_e = zeros(1, nelx*nely);
    c    = 0;
    phi_row = phi_v';
    for l = 1:nLC
        U_l    = U(:, l);
        Ue_all = U_l(edofMat);

        ce_c_l = reshape(sum((Ue_all*KEc).*Ue_all, 2), nely, nelx);
        ce_s_l = reshape(sum((Ue_all*KEs).*Ue_all, 2), nely, nelx);
        c      = c + sum(xp_v .* (phi_v.*ce_c_l(:) + (1-phi_v).*ce_s_l(:)));
        ce_c   = ce_c + ce_c_l;
        ce_s   = ce_s + ce_s_l;

        strains  = B * Ue_all';
        sigma_mx = phi_row .* (D_c*strains) + (1-phi_row) .* (D_s*strains);

        sxx = sigma_mx(1,:);  syy = sigma_mx(2,:);  sxy = sigma_mx(3,:);
        s_avg = (sxx+syy)/2;
        s_R   = sqrt(((sxx-syy)/2).^2 + sxy.^2);
        sp1 = s_avg + s_R;
        sp2 = s_avg - s_R;

        exx = strains(1,:);  eyy = strains(2,:);  exy_2 = strains(3,:)/2;
        e_avg = (exx+eyy)/2;
        e_R   = sqrt(((exx-eyy)/2).^2 + exy_2.^2);
        ep1 = e_avg + e_R;
        ep2 = e_avg - e_R;

        Ec_e = Ec_e + (sp1<0).*sp1.*ep1 + (sp2<0).*sp2.*ep2;
        Et_e = Et_e + (sp1>0).*sp1.*ep1 + (sp2>0).*sp2.*ep2;
    end

    den  = Ec_e + Et_e;
    den(abs(den) < 1e-30) = 1e-30;
    Rc = max(Rmin_val, reshape(Ec_e./den, nely, nelx));
    Rs = max(Rmin_val, reshape(Et_e./den, nely, nelx));
    if mrm_off, Rc(:) = 1; Rs(:) = 1; end   % single-material SIMP limit (validation/ only)

    dc = -penal * x.^(penal-1) .* (phi.*Rc.*ce_c + (1-phi).*Rs.*ce_s);
    He =  x.^penal             .* (Rc.*ce_c - Rs.*ce_s);
    x_eval = x; phi_eval = phi;   % design of this analysis (info_out)

    % Sensitivity filter via conv2
    dc = conv2(dc.*x, h, 'same') ./ Hs ./ max(x_min, x);
    if use_phi_filter
        He = conv2(He, hphi, 'same') ./ Hsphi;   % Gaganelis Eq. 4.25
    end

    % TCE (Gaganelis Eq. 4.47 / 4.48) — aggregated over load cases
    %   s_tce = +1 → element net-tensile (should be steel)
    %   s_tce = -1 → element net-compressive (should be concrete)
    s_tce = sign(Et_e - Ec_e);
    valid = (Ec_e + Et_e) > 1e-12;
    xv   = x(:)';
    phiv = phi(:)';
    TCE_e_vec = xv .* ((1-phiv).*(1-s_tce)/2 + phiv.*(1+s_tce)/2);
    TCE_e_vec(~valid) = 0;
    tw = sum(xv(valid));
    if tw > 0
        TCE = sum(TCE_e_vec) / tw;
    else
        TCE = 0;
    end

    % Force passive regions in dc so OC drives them to boundaries
    if has_solid, dc(fixed_solid) = -1e9; end
    if has_void,  dc(fixed_void)  = 0;    end

    t_sens = t_sens + toc(t0);

    % 3. OC UPDATES (vectorized)
    t0 = tic;
    x_new   = oc_x(nelx, nely, x, volfrac, dc, x_min);
    phi_new = oc_phi(phi, He, 0.2, 100, phi_min, 1.0);
    if ~(isfield(opts, 'no_damp') && opts.no_damp)
        phi_new = 0.5*(phi_new + phi);   % (A) relaxation damping — suppress phase oscillation (default ON)
    end

    if has_solid
        x_new(fixed_solid)   = 1.0;
        if example ~= 6
            phi_new(fixed_solid) = 1.0;   % Ex5 (arch): deck fixed as concrete
        end                               % Ex6 (girder): slab phase free
    end
    if has_void
        x_new(fixed_void) = x_min;
    end
    if ~isempty(phi_fix), phi_new(:) = phi_fix; end

    % Stopping test (Eq. 8): largest density change, as in Gaganelis (2020,
    % Eq. 4.44) and the 88-line code. The other two measures are recorded only.
    change_x    = max(abs(x_new(:) - x(:)));
    change      = max(change_x, max(abs(phi_new(:) - phi(:))));
    change_mean = (sum(abs(x_new(:) - x(:))) + sum(abs(phi_new(:) - phi(:)))) / (2*numel(x));
    converged   = (change_x <= chg_tol);

    x   = x_new;
    phi = phi_new;
    t_oc = t_oc + toc(t0);

    % Metrics (Gaganelis convention)
    Ne = nelx*nely;
    xL = 1e-3;
    MODx = (4/Ne) * sum((x(:) - xL) .* (1 - x(:))) / (1 - xL);
    tv = sum(x(:));
    if tv > 0
        MODphi = (4/tv) * sum(x(:) .* phi(:) .* (1 - phi(:)));
    else
        MODphi = 0;
    end

    c_hist(end+1)      = c;             %#ok<AGROW>
    chg_x_hist(end+1)    = change_x;    %#ok<AGROW>
    chg_mean_hist(end+1) = change_mean; %#ok<AGROW>
    chg_max_hist(end+1)  = change;      %#ok<AGROW>
    if want_info   % objective of Cai (2011): energy weighted by the modification factors
        cbar_hist(end+1) = sum(sum(x_eval.^penal .* (phi_eval.*Rc.*ce_c + (1-phi_eval).*Rs.*ce_s))); %#ok<AGROW>
    end
    MODx_hist(end+1)   = MODx*100;      %#ok<AGROW>
    MODphi_hist(end+1) = MODphi*100;    %#ok<AGROW>
    TCE_hist(end+1)    = TCE*100;       %#ok<AGROW>
    vol_hist(end+1)    = mean(x(:));    %#ok<AGROW>

    if loop == 1 || mod(loop, 10) == 0 || converged
        fprintf('  %4d  %8.4f  %5.3f  %5.2f%%  %5.2f%%  %5.2f%%  %6.4f\n', ...
                loop, c, mean(x(:)), MODx*100, MODphi*100, TCE*100, change_x);
    end
end

t_total = toc(t_start);
fprintf('  %s\n', repmat('-', 1, 60));
if converged
    fprintf('  Converged (Eq. 8) at iteration %d in %.2f s\n', loop, t_total);
else
    fprintf('  Stopped at the iteration limit (%d) without meeting Eq. (8), %.2f s\n', loop, t_total);
end
fprintf('    FE analysis : %5.2f s (%4.1f%%)\n', t_fe,   100*t_fe/t_total);
fprintf('    Sensitivity : %5.2f s (%4.1f%%)\n', t_sens, 100*t_sens/t_total);
fprintf('    OC update   : %5.2f s (%4.1f%%)\n', t_oc,   100*t_oc/t_total);

conc_ratio  = sum(x(:).*phi(:))     / max(sum(x(:)), eps);
steel_ratio = sum(x(:).*(1-phi(:))) / max(sum(x(:)), eps);
fprintf('    Concrete    : %.4f\n', conc_ratio);
fprintf('    Steel       : %.4f\n', steel_ratio);

%% ── FIGURES: final layout + convergence (delegated to plot_MRM.m) ──────
res = struct('x', x, 'phi', phi, 'nelx', nelx, 'nely', nely, ...
             'volfrac', volfrac, 'example', example, 'loop', loop, ...
             'c', c, 'conc_ratio', conc_ratio, 'steel_ratio', steel_ratio, ...
             'c_hist', c_hist, 'MODx_hist', MODx_hist, ...
             'MODphi_hist', MODphi_hist, 'TCE_hist', TCE_hist, ...
             't_total', t_total, 'folder_name', folder_name, 'converged', converged);
if ~skip_plot, plot_MRM(res); end
%% ── SAVE RESULTS.MAT ───────────────────────────────────────────────────
save(fullfile(folder_name, 'results.mat'), ...
     'x', 'phi', 'c_hist', 'MODx_hist', 'MODphi_hist', 'TCE_hist', ...
     'vol_hist', 'loop', 't_total', 't_fe', 't_sens', 't_oc', ...
     'conc_ratio', 'steel_ratio', 'nelx', 'nely', 'volfrac', 'penal', ...
     'rmin', 'example', 'converged', 'chg_x_hist', 'chg_mean_hist', 'chg_max_hist');

fprintf('  Saved: %s\n', folder_name);

if nargout > 0; x_out   = x;   end
if nargout > 1; phi_out = phi; end
if nargout > 2; c_out   = c;   end
if nargout > 3
    info_out = struct('x_eval', x_eval, 'phi_eval', phi_eval, 'U', U, 'F', F, 'loop', loop, ...
                      'c_hist', c_hist, 'cbar_hist', cbar_hist, 'converged', converged, ...
                      'chg_x_hist', chg_x_hist, 'chg_mean_hist', chg_mean_hist, 'chg_max_hist', chg_max_hist);
end
end

%% ── LOCAL: vectorized OC update for x ──────────────────────────────────
function xnew = oc_x(nelx, nely, x, volfrac, dc, x_min)
l1 = 0; l2 = 100000; mu = 0.2; iter = 0;
while (l2 - l1) > 1e-4 && iter < 50
    iter = iter + 1;
    lmid = 0.5*(l1 + l2);
    xL   = max((1 - mu)*x, x_min);
    xU   = min(1.0, (1 + mu)*x);
    xnew = max(xL, min(xU, x .* sqrt(abs(dc) / lmid)));
    if sum(xnew(:)) > volfrac*nelx*nely
        l1 = lmid;
    else
        l2 = lmid;
    end
end
end

%% ── LOCAL: vectorized OC update for phi ────────────────────────────────
function phi_new = oc_phi(phi, He, mu, s, phi_min, phi_max)
phi_v    = phi(:);
He_v     = He(:);
phiL     = max((1 - mu)*phi_v, phi_min);
phiU     = min((1 + mu)*phi_v, phi_max);
phi_cand = phi_v;
idx_pos  = He_v > 0;
idx_neg  = He_v < 0;
phi_cand(idx_pos) = (s*He_v(idx_pos) + 1) .* phi_v(idx_pos);
phi_cand(idx_neg) = phi_v(idx_neg) ./ abs(s*He_v(idx_neg) - 1);
phi_new  = reshape(max(phiL, min(phiU, phi_cand)), size(phi));
end
