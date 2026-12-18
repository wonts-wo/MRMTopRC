function run_validation_volume()
% RUN_VALIDATION_VOLUME
%   Validation reproduction (paper Section 3.2). Simple-beam volume-ratio sweep;
%   discreteness metrics MOD_x / MOD_ϕ / TCE compared with
%   Gaganelis (2020), Fig. 4.10. Parameter study of Ex2 (MBB simple
%   beam). Layout shown as full beams (half-symmetry model mirrored).
%   Phase relaxation on (default).
%   Output: validation/Gaganelis2020/montage_Fig4.10_final.png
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

% tag  vf   beta-label    book_MODx book_MODphi book_TCE
C = {
 'f410_b010',0.10,'\beta = 0.10',17.7,0.2,0.2
 'f410_b030',0.30,'\beta = 0.30',11.1,0.1,0.3
 'f410_b050',0.50,'\beta = 0.50',13.6,0.3,0.8
 'f410_b070',0.70,'\beta = 0.70',12.5,0.9,2.1
 'f410_b090',0.90,'\beta = 0.90',10.0,1.7,4.1
};
n = size(C,1);
M = containers.Map('KeyType','char','ValueType','any');
for i = 1:n
    tag=C{i,1}; vf=C{i,2};
    fprintf('\n##### %s (beta=%.2f) #####\n', tag, vf);
    opts = struct('E_c',1,'E_s',4,'no_damp',false,'rmin_phi',1.5,'tag',tag);
    MRMTopRC(120,40,vf,3,1.5,2,opts);
    fn = sprintf('MRMTopRC_ex2_n120x40_v%.2f_p3_r1.5_%s',vf,tag);
    S = load(fullfile(fn,'results.mat'));
    s.folder=fn; s.label=C{i,3};
    s.MODx=S.MODx_hist(end); s.MODphi=S.MODphi_hist(end); s.TCE=S.TCE_hist(end);
    s.bMODx=C{i,4}; s.bMODphi=C{i,5}; s.bTCE=C{i,6};
    M(tag)=s;
    close all;
end

FONT='Times New Roman';
fig=figure('Color','w','Position',[40 40 1200 1700],'Visible','off');
set(fig,'DefaultTextFontName',FONT,'DefaultAxesFontName',FONT);
ax0=axes('Position',[0 0 1 1]); axis(ax0,[0 1 0 1]); axis(ax0,'off'); hold(ax0,'on');

% ---- table geometry (single data column, n rows) ----
x0=0.030; xH=0.130; xR=0.985;
yTop=0.885; ySub=0.800; yBot=0.030;
rowH=(ySub-yBot)/n; dw=xR-xH;

% ---- grid lines ----
LW=1.3; gc=[0 0 0];
for xx=[x0 xH xR]; plot(ax0,[xx xx],[yBot yTop],'Color',gc,'LineWidth',LW); end
plot(ax0,[x0 xR],[yTop yTop],'Color',gc,'LineWidth',LW);
plot(ax0,[x0 xR],[ySub ySub],'Color',gc,'LineWidth',LW);
for i=1:n; yy=ySub-i*rowH; plot(ax0,[x0 xR],[yy yy],'Color',gc,'LineWidth',LW); end

% ---- header row ----
text(ax0,(x0+xH)/2,(yTop+ySub)/2,{'\beta'},'Interpreter','tex','HorizontalAlignment','center','VerticalAlignment','middle','FontName',FONT,'FontSize',24,'FontWeight','bold');
text(ax0,(xH+xR)/2,(yTop+ySub)/2,'Optimized layout and discreteness metrics','HorizontalAlignment','center','VerticalAlignment','middle','FontName',FONT,'FontSize',24,'FontWeight','bold');

% ---- rows ----
for k=1:n
    s=M(C{k,1});
    S=load(fullfile(s.folder,'results.mat'));
    x=S.x; phi=S.phi;
    rgb=zeros(size(x,1),size(x,2),3);
    rgb(:,:,1)=1-x+x.*phi; rgb(:,:,2)=1-x; rgb(:,:,3)=1-x+x.*(1-phi);
    rgb=min(max(rgb,0),1); rgb=[fliplr(rgb),rgb];
    cy=ySub-k*rowH;
    text(ax0,(x0+xH)/2, cy+rowH/2, s.label,'Interpreter','tex','HorizontalAlignment','center','VerticalAlignment','middle','FontName',FONT,'FontSize',23,'FontWeight','bold');
    axi=axes('Position',[xH+dw*0.20, cy+rowH*0.52, dw*0.60, rowH*0.44]);
    image(axi,rgb); axis(axi,'image','off');
    FS=20;
    xlab=xH+dw*0.045; xa=xH+dw*0.27; xb=xH+dw*0.52; xt=xH+dw*0.77;
    yp=cy+rowH*0.30; yref=cy+rowH*0.13;
    text(ax0,xlab,yp,'Present:','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0,xa,yp,sprintf('MOD_{\\itx} = %.1f%%',s.MODx),'Interpreter','tex','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0,xb,yp,sprintf('MOD_{\\phi} = %.1f%%',s.MODphi),'Interpreter','tex','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0,xt,yp,sprintf('TCE = %.1f%%',s.TCE),'HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0,xlab,yref,'Reference:','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0,xa,yref,sprintf('MOD_{\\itx} = %.1f%%',s.bMODx),'Interpreter','tex','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0,xb,yref,sprintf('MOD_{\\phi} = %.1f%%',s.bMODphi),'Interpreter','tex','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0,xt,yref,sprintf('TCE = %.1f%%',s.bTCE),'HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
end

% ---- title + legend ----
% text() objects, not annotation textboxes: a textbox re-wraps its string to the
% box width using the active renderer's font metrics, so the EMF (vector) export
% breaks lines differently from the PNG and the extra lines spill out of the box.
text(ax0,0.5,0.972,'Simple-beam benchmark: discreteness versus target volume fraction', ...
    'Interpreter','tex','HorizontalAlignment','center','VerticalAlignment','middle', ...
    'FontName',FONT,'FontSize',26,'FontWeight','bold');
text(ax0,0.5,0.923,{'MOD_{\itx} = density discreteness;    MOD_{\phi} = phase discreteness;', ...
                    'TCE = tension-compression error (all in %);    Reference = Gaganelis (2020), Fig. 4.10.'}, ...
    'Interpreter','tex','HorizontalAlignment','center','VerticalAlignment','middle', ...
    'FontName',FONT,'FontSize',20,'FontWeight','normal');

save_montage(fig,'montage_Fig4.10_final');
disp('ALL_DONE_FIG410');
end

% =====================================================================
function save_montage(fig,base)
%SAVE_MONTAGE  Write the montage as raster PNG and as vector EMF.
%   The EMF goes through exportgraphics(...,'ContentType','vector'), not
%   print -dmeta: the print path re-lays the figure onto the paper size, which
%   rescales the fonts and displaces TeX super/subscript runs relative to their
%   base text, so the metafile no longer matches the PNG.
%   The '.emf' extension must be given explicitly - fileparts() reads the tail
%   of a name such as 'montage_Fig4.10_final' as an extension ('.10_final'),
%   so MATLAB would not append one and the file would be written without it.
set(fig,'Renderer','painters');
exportgraphics(fig,[base '.png'],'Resolution',220);
if ispc, exportgraphics(fig,[base '.emf'],'ContentType','vector'); end   % EMF is Windows only
end
