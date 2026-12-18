function [x, c, loop, KE, Uout, met] = top88_ref(nelx, nely, volfrac, penal, rmin, nu, xfix, movemode, tol, maxit)
% TOP88_REF  Independent single-material reference implementation following
% Andreassen et al. (2011), with the simple-beam boundary conditions of Ex1.
% Pure SIMP (Emin = 0), sensitivity filter, optimality-criteria update.
%
% If xfix is supplied the routine performs a single analysis of that design
% and returns its compliance (no optimization). The optimization stops when the
% largest density change is at most tol (default 1e-3) or after maxit
% iterations (default 1000); met is true when the stopping test was met.
%
% Used only as the reference of validation/top88 (paper Section 3.3).
% Adapted from top88.m (Andreassen et al. 2011, DTU TopOpt group) and used under
% the original authors' educational-use terms; see THIRD_PARTY_NOTICE.md.

if nargin < 7, xfix = []; end
if nargin < 8, movemode = 'abs'; end
if nargin < 9 || isempty(tol), tol = 1e-3; end
if nargin < 10 || isempty(maxit), maxit = 1000; end
xmin = 0.001;

% ---- element stiffness matrix (top88, E = 1) ----------------------------
A11 = [12  3 -6 -3;  3 12  3  0; -6  3 12 -3; -3  0 -3 12];
A12 = [-6 -3  0  3; -3 -6 -3 -6;  0 -3 -6  3;  3 -6  3 -6];
B11 = [-4  3 -2  9;  3 -4 -9  4; -2 -9 -4 -3;  9  4 -3 -4];
B12 = [ 2 -3  4 -9; -3  2  9 -2;  4  9  2  3; -9 -2  3  2];
KE  = 1/(1-nu^2)/24*([A11 A12; A12' A11] + nu*[B11 B12; B12' B11]);

nodenrs = reshape(1:(1+nelx)*(1+nely), 1+nely, 1+nelx);
edofVec = reshape(2*nodenrs(1:end-1,1:end-1)+1, nelx*nely, 1);
edofMat = repmat(edofVec,1,8) + repmat([0 1 2*nely+[2 3 0 1] -2 -1], nelx*nely, 1);
iK = reshape(kron(edofMat,ones(8,1))', 64*nelx*nely, 1);
jK = reshape(kron(edofMat,ones(1,8))', 64*nelx*nely, 1);
ndof = 2*(nelx+1)*(nely+1);

% ---- simple beam: pin bottom-left, roller bottom-right, load top-centre --
node_lb = nely+1;  node_rb = (nely+1)*(nelx+1);
fixeddofs = [2*node_lb-1, 2*node_lb, 2*node_rb];
F = sparse(ndof,1);  F(2*((nely+1)*(nelx/2)+1)) = -1;
freedofs = setdiff(1:ndof, fixeddofs);
U = zeros(ndof,1);

% ---- filter (top88 H-matrix, sensitivity filtering) ---------------------
nf = nelx*nely*(2*(ceil(rmin)-1)+1)^2;
iH = ones(nf,1); jH = ones(nf,1); sH = zeros(nf,1); k = 0;
for i1 = 1:nelx
    for j1 = 1:nely
        e1 = (i1-1)*nely + j1;
        for i2 = max(i1-(ceil(rmin)-1),1):min(i1+(ceil(rmin)-1),nelx)
            for j2 = max(j1-(ceil(rmin)-1),1):min(j1+(ceil(rmin)-1),nely)
                k = k+1;
                iH(k) = e1;  jH(k) = (i2-1)*nely + j2;
                sH(k) = max(0, rmin - sqrt((i1-i2)^2+(j1-j2)^2));
            end
        end
    end
end
H  = sparse(iH,jH,sH);  Hs = sum(H,2);

% ---- single analysis mode ------------------------------------------------
if ~isempty(xfix)
    x  = xfix;
    sK = reshape(KE(:)*(x(:)'.^penal), 64*nelx*nely, 1);
    K  = sparse(iK,jK,sK); K = (K+K')/2;
    U(freedofs) = K(freedofs,freedofs)\F(freedofs);
    ce = reshape(sum((U(edofMat)*KE).*U(edofMat),2), nely, nelx);
    c  = sum(sum(x.^penal .* ce));
    loop = 0;  Uout = U;  met = true;
    return
end

% ---- optimization --------------------------------------------------------
x = repmat(volfrac, nely, nelx);
loop = 0; change = 1;
while change > tol && loop < maxit
    loop = loop + 1;
    sK = reshape(KE(:)*(x(:)'.^penal), 64*nelx*nely, 1);
    K  = sparse(iK,jK,sK); K = (K+K')/2;
    U(freedofs) = K(freedofs,freedofs)\F(freedofs);
    ce = reshape(sum((U(edofMat)*KE).*U(edofMat),2), nely, nelx);
    c  = sum(sum(x.^penal .* ce));
    dc = -penal * x.^(penal-1) .* ce;
    dc(:) = H*(x(:).*dc(:))./Hs./max(xmin, x(:));
    % OC
    l1 = 0; l2 = 1e9; move = 0.2;
    while (l2-l1)/(l1+l2) > 1e-4
        lmid = 0.5*(l2+l1);
        if strcmp(movemode,'rel')
            xL = max((1-move)*x, xmin);  xU = min(1, (1+move)*x);
            xnew = max(xL, min(xU, x.*sqrt(abs(dc)/lmid)));
        else
            xnew = max(xmin, max(x-move, min(1, min(x+move, x.*sqrt(abs(dc)/lmid)))));
        end
        if sum(xnew(:)) > volfrac*nelx*nely, l1 = lmid; else, l2 = lmid; end
    end
    change = max(abs(xnew(:)-x(:)));
    x = xnew;
end
Uout = U;
met = change <= tol;
end
