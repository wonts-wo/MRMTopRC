function run_validation_mesh_filter()
% RUN_VALIDATION_MESH_FILTER
%   Validation reproduction (paper Section 3.2). Simple-beam mesh / filter-radius
%   study; compliance c and density discreteness MOD_x compared with
%   Gaganelis (2020), Fig. 4.12.
%   This is a parameter study of Ex2 (MBB simple beam), not a
%   new example. Layout shown as full beams (half-symmetry model mirrored).
%   Phase relaxation on (default).
%   Output: validation/Gaganelis2020/montage_Fig4.12_final.png
%
% Run from anywhere (path resolved relative to this file).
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

% tag nelx nely r  book_c book_MODx
C = {
 'f412_m60_r1p5',  60,20,1.5, 168.1,19.3
 'f412_m120_r1p5',120,40,1.5, 155.7,10.8
 'f412_m240_r1p5',240,80,1.5, 153.7, 8.8
 'f412_m120_r3p0',120,40,3.0, 171.7,19.2
 'f412_m240_r6p0',240,80,6.0, 174.7,19.7
};
M = containers.Map('KeyType','char','ValueType','any');
for i = 1:size(C,1)
    tag=C{i,1}; nelx=C{i,2}; nely=C{i,3}; r=C{i,4};
    fprintf('\n##### %s (%dx%d r=%.1f) #####\n', tag, nelx, nely, r);
    opts = struct('E_c',1,'E_s',4,'no_damp',false,'rmin_phi',r,'tag',tag);
    [~,~,c] = MRMTopRC(nelx,nely,0.35,3,r,2,opts);
    fn = sprintf('MRMTopRC_ex2_n%dx%d_v0.35_p3_r%.1f_%s',nelx,nely,r,tag);
    S = load(fullfile(fn,'results.mat'));
    s.folder=fn; s.c=c; s.MODx=S.MODx_hist(end); s.bc=C{i,5}; s.bMODx=C{i,6}; s.r=r;
    M(tag)=s;
    close all;
end

FONT = 'Times New Roman';
fig=figure('Color','w','Position',[40 40 1780 1160],'Visible','off');
set(fig,'DefaultTextFontName',FONT,'DefaultAxesFontName',FONT);

% overlay axes (normalized 0..1) for grid lines + all text
ax0=axes('Position',[0 0 1 1]); axis(ax0,[0 1 0 1]); axis(ax0,'off'); hold(ax0,'on');

% ---- table geometry ----
x0=0.030; xH=0.150; xR=0.985; xM=(xH+xR)/2;   % left edge / mesh-header right / right / column divider
yTop=0.875; yFR=0.825; ySub=0.770; yBot=0.030;
colW=(xR-xH)/2; rowH=(ySub-yBot)/3;

tags ={ 'f412_m60_r1p5','f412_m60_r1p5';
        'f412_m120_r1p5','f412_m120_r3p0';
        'f412_m240_r1p5','f412_m240_r6p0'};
meshlab={'60\times20','120\times40','240\times80'};

% ---- grid lines ----
LW=1.3; gc=[0 0 0];
for xx=[x0 xH xR]; plot(ax0,[xx xx],[yBot yTop],'Color',gc,'LineWidth',LW); end
plot(ax0,[xM xM],[yBot yFR],'Color',gc,'LineWidth',LW);      % column divider (not through 'Filter radius' band)
plot(ax0,[x0 xR],[yTop yTop],'Color',gc,'LineWidth',LW);
plot(ax0,[xH xR],[yFR yFR],'Color',gc,'LineWidth',LW);
plot(ax0,[x0 xR],[ySub ySub],'Color',gc,'LineWidth',LW);
for i=1:3; yy=ySub-i*rowH; plot(ax0,[x0 xR],[yy yy],'Color',gc,'LineWidth',LW); end

% ---- header labels ----
text(ax0,(xH+xR)/2,(yTop+yFR)/2,'Filter radius','HorizontalAlignment','center','VerticalAlignment','middle','FontName',FONT,'FontSize',25,'FontWeight','bold');
text(ax0,(x0+xH)/2,(yTop+ySub)/2,{'Mesh size','(nelx \times nely)'},'Interpreter','tex','HorizontalAlignment','center','VerticalAlignment','middle','FontName',FONT,'FontSize',25,'FontWeight','bold');
text(ax0,(xH+xM)/2,(yFR+ySub)/2,'{\itr} = 1.5 (fixed)','Interpreter','tex','HorizontalAlignment','center','VerticalAlignment','middle','FontName',FONT,'FontSize',25,'FontWeight','bold');
text(ax0,(xM+xR)/2,(yFR+ySub)/2,'{\itr} increased (mesh-proportional)','Interpreter','tex','HorizontalAlignment','center','VerticalAlignment','middle','FontName',FONT,'FontSize',25,'FontWeight','bold');

% ---- row headers (mesh sizes) ----
for i=1:3
  text(ax0,(x0+xH)/2, ySub-(i-0.5)*rowH, meshlab{i}, 'Interpreter','tex', ...
       'HorizontalAlignment','center','VerticalAlignment','middle','FontName',FONT,'FontSize',22,'FontWeight','bold');
end

% ---- data cells: truss image (top) + Present/Reference values (bottom) ----
for i=1:3
  for j=1:2
    s=M(tags{i,j});
    S=load(fullfile(s.folder,'results.mat'));
    x=S.x; phi=S.phi;
    rgb=zeros(size(x,1),size(x,2),3);
    rgb(:,:,1)=1-x+x.*phi; rgb(:,:,2)=1-x; rgb(:,:,3)=1-x+x.*(1-phi);
    rgb=min(max(rgb,0),1); rgb=[fliplr(rgb),rgb];
    cx=xH+(j-1)*colW; cy=ySub-i*rowH;
    axi=axes('Position',[cx+0.012, cy+rowH*0.54, colW-0.024, rowH*0.42]);
    image(axi,rgb); axis(axi,'image','off');
    FS=19;
    xlab=cx+colW*0.065; xc=cx+colW*0.37; xmod=cx+colW*0.63;   % aligned columns: label / c / MOD_x
    yr=cy+rowH*0.40; yp=cy+rowH*0.25; yref=cy+rowH*0.11;
    text(ax0, cx+colW/2, yr, sprintf('{\\itr} = %.1f', s.r),'Interpreter','tex','HorizontalAlignment','center','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0, xlab, yp,   'Present:','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0, xc,   yp,   sprintf('{\\itc} = %.1f', S.c_hist(end)),'Interpreter','tex','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0, xmod, yp,   sprintf('MOD_{\\itx} = %.1f%%', S.MODx_hist(end)),'Interpreter','tex','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0, xlab, yref, 'Reference:','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0, xc,   yref, sprintf('{\\itc} = %.1f', s.bc),'Interpreter','tex','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
    text(ax0, xmod, yref, sprintf('MOD_{\\itx} = %.1f%%', s.bMODx),'Interpreter','tex','HorizontalAlignment','left','VerticalAlignment','middle','FontName',FONT,'FontSize',FS);
  end
end

% ---- title + legend ----
% text() objects, not annotation textboxes: a textbox re-wraps its string to the
% box width using the active renderer's font metrics. The title did not fit the
% box, so 'radius' was pushed onto a second line that overprinted the legend -
% and the EMF (vector) export broke the lines at yet another place. A text object
% is never re-wrapped, so PNG and EMF stay identical.
text(ax0,0.5,0.962,'Simple-beam benchmark: compliance and discreteness versus mesh and filter radius', ...
    'Interpreter','tex','HorizontalAlignment','center','VerticalAlignment','middle', ...
    'FontName',FONT,'FontSize',26,'FontWeight','bold');
text(ax0,0.5,0.912,'{\itc} = compliance;      MOD_{\itx} = density discreteness (%);      Reference = Gaganelis (2020), Fig. 4.12.', ...
    'Interpreter','tex','HorizontalAlignment','center','VerticalAlignment','middle', ...
    'FontName',FONT,'FontSize',22,'FontWeight','normal');

save_montage(fig,'montage_Fig4.12_final');
close(fig);
disp('ALL_DONE_FIG412');
end

% =====================================================================
function save_montage(fig,base)
%SAVE_MONTAGE  Write the montage as raster PNG and as vector EMF.
%   The EMF goes through exportgraphics(...,'ContentType','vector'), not
%   print -dmeta: the print path re-lays the figure onto the paper size, which
%   rescales the fonts and displaces TeX super/subscript runs relative to their
%   base text, so the metafile no longer matches the PNG.
%   The '.emf' extension must be given explicitly - fileparts() reads the tail
%   of a name such as 'montage_Fig4.12_final' as an extension ('.12_final'),
%   so MATLAB would not append one and the file would be written without it.
set(fig,'Renderer','painters');
exportgraphics(fig,[base '.png'],'Resolution',220);
if ispc, exportgraphics(fig,[base '.emf'],'ContentType','vector'); end   % EMF is Windows only
end
