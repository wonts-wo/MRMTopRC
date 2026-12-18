function run_validation_Eratio()
% RUN_VALIDATION_ERATIO
%   Validation reproduction (paper Section 3.2). Simple-beam Young's-modulus-
%   ratio sweep; concrete volume fraction Vc compared with
%   Gaganelis (2020), Fig. 4.11a. Parameter study of Ex2 (MBB simple
%   beam). Layout shown as full beams (half-symmetry model mirrored).
%   Phase relaxation on (default).
%   Output: validation/Gaganelis2020/montage_Fig4.11a_final.png + .emf
%
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University

here = fileparts(mfilename('fullpath'));
proj = fileparts(fileparts(here));   % validation/Gaganelis2020 -> repository root
addpath(fullfile(proj,'src'));
outdir = here;
if ~exist(outdir,'dir'); mkdir(outdir); end
cd(outdir);
cleanup = onCleanup(@() cd(proj));

% tag  Ec Es  ratio-label   book_vminus   (rows listed in ascending Ec/Es)
C = {
 'f411a_E1_10',  1, 10, '1/10', 74.9
 'f411a_E1_4',   1,  4, '1/4',  66.9
 'f411a_E1_1',   1,  1, '1/1',  54.7
 'f411a_E4_1',   4,  1, '4/1',  39.9
 'f411a_E10_1', 10,  1, '10/1', 31.0
};
n = size(C,1);
M = containers.Map('KeyType','char','ValueType','any');
for i = 1:n
    tag=C{i,1}; Ec=C{i,2}; Es=C{i,3};
    fprintf('\n##### %s (E_c=%g E_s=%g) #####\n', tag, Ec, Es);
    opts = struct('E_c',Ec,'E_s',Es,'no_damp',false,'rmin_phi',1.5,'tag',tag);
    MRMTopRC(120,40,0.30,3,1.5,2,opts);
    fn = sprintf('MRMTopRC_ex2_n120x40_v0.30_p3_r1.5_%s',tag);
    S = load(fullfile(fn,'results.mat'));
    s.folder=fn; s.rlab=C{i,4}; s.bvm=C{i,5}; s.vm=S.conc_ratio*100;
    M(tag)=s;
    close all;
end

FONT='Times New Roman';
fig=figure('Color','w','Position',[40 40 1200 1500],'Visible','off');
set(fig,'DefaultTextFontName',FONT,'DefaultAxesFontName',FONT);
ax0=axes('Position',[0 0 1 1]); axis(ax0,[0 1 0 1]); axis(ax0,'off'); hold(ax0,'on');

% ---- table geometry (single data column, n rows) ----
x0=0.030; xH=0.190; xR=0.985;
yTop=0.885; ySub=0.800; yBot=0.030;
rowH=(ySub-yBot)/n; dw=xR-xH;

% ---- grid lines ----
LW=1.3; gc=[0 0 0];
for xx=[x0 xH xR]; plot(ax0,[xx xx],[yBot yTop],'Color',gc,'LineWidth',LW); end
plot(ax0,[x0 xR],[yTop yTop],'Color',gc,'LineWidth',LW);
plot(ax0,[x0 xR],[ySub ySub],'Color',gc,'LineWidth',LW);
for i=1:n; yy=ySub-i*rowH; plot(ax0,[x0 xR],[yy yy],'Color',gc,'LineWidth',LW); end

% ---- header row ----
text(ax0,(x0+xH)/2,(yTop+ySub)/2,{'{\itE}_{c}/{\itE}_{s}'},'Interpreter','tex','HorizontalAlignment','center','VerticalAlignment','middle','FontName',FONT,'FontSize',25,'FontWeight','bold');
text(ax0,(xH+xR)/2,(yTop+ySub)/2,'Optimized layout and concrete volume fraction {\itV}_{c}','Interpreter','tex','HorizontalAlignment','center','VerticalAlignment','middle','FontName',FONT,'FontSize',24,'FontWeight','bold');

% ---- rows ----
for k=1:n
    s=M(C{k,1});
    S=load(fullfile(s.folder,'results.mat'));
    x=S.x; phi=S.phi;
    rgb=zeros(size(x,1),size(x,2),3);
    rgb(:,:,1)=1-x+x.*phi; rgb(:,:,2)=1-x; rgb(:,:,3)=1-x+x.*(1-phi);
    rgb=min(max(rgb,0),1); rgb=[fliplr(rgb),rgb];
    cy=ySub-k*rowH;
    text(ax0,(x0+xH)/2, cy+rowH/2, s.rlab,'HorizontalAlignment','center','VerticalAlignment','middle','FontName',FONT,'FontSize',23,'FontWeight','bold');
    axi=axes('Position',[xH+dw*0.22, cy+rowH*0.50, dw*0.56, rowH*0.46]);
    image(axi,rgb); axis(axi,'image','off');
    FS=18;
    xlab=xH+dw*0.20; xv=xH+dw*0.46;
    yp=cy+rowH*0.28; yref=cy+rowH*0.12;
    text(ax0,xlab,yp,'Present:','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0,xv,yp,sprintf('{\\itV}_{c} = %.1f%%',s.vm),'Interpreter','tex','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0,xlab,yref,'Reference:','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0,xv,yref,sprintf('{\\itV}_{c} = %.1f%%',s.bvm),'Interpreter','tex','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
end

% ---- title + legend ----
% text() objects, not annotation textboxes: a textbox re-wraps its string to the
% box width using the active renderer's font metrics, so the EMF (vector) export
% breaks lines differently from the PNG and the extra lines spill out of the box.
text(ax0,0.5,0.972,'Simple-beam benchmark: concrete volume fraction versus modulus ratio', ...
    'Interpreter','tex','HorizontalAlignment','center','VerticalAlignment','middle', ...
    'FontName',FONT,'FontSize',26,'FontWeight','bold');
text(ax0,0.5,0.923,{'{\itV}_{c} = concrete volume fraction (%);    {\itE}_{c}, {\itE}_{s} = Young''s moduli of concrete and steel;', ...
                    'Reference = Gaganelis (2020), Fig. 4.11a.'}, ...
    'Interpreter','tex','HorizontalAlignment','center','VerticalAlignment','middle', ...
    'FontName',FONT,'FontSize',19,'FontWeight','normal');

save_montage(fig,'montage_Fig4.11a_final');

disp('ALL_DONE_FIG411A');
end

% =====================================================================
function save_montage(fig,base)
%SAVE_MONTAGE  Write the montage as raster PNG and as vector EMF.
%   The EMF goes through exportgraphics(...,'ContentType','vector'), not
%   print -dmeta: the print path re-lays the figure onto the paper size, which
%   rescales the fonts and displaces TeX super/subscript runs relative to their
%   base text, so the metafile no longer matches the PNG.
%   The '.emf' extension must be given explicitly - fileparts() reads the tail
%   of a name such as 'montage_Fig4.11a_final' as an extension ('.11a_final'),
%   so MATLAB would not append one and the file would be written without it.
set(fig,'Renderer','painters');
exportgraphics(fig,[base '.png'],'Resolution',220);
if ispc, exportgraphics(fig,[base '.emf'],'ContentType','vector'); end   % EMF is Windows only
end
