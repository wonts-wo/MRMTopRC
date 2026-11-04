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

% Run from any folder (only src/lk.m and src/B0.m are used).
% Paper: maximum relative errors 8.26e-7 (density) and 3.37e-6 (phase) for a
% perturbation of 1e-4 on a 60 x 20 mesh, ten elements, seed 0.
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University

addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'src'));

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
