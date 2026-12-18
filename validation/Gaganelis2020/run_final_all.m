function run_final_all()
% RUN_FINAL_ALL  Final validation set in the FIXED configuration
%   (phase relaxation damping ON = shipped default + phase filter), then render
%   the full-beam combined figure, a one-row strip of the Fig. 4.10 layouts (strip_Fig4.10_final.png), and the CSV.
%   Simple-beam (Ex2) layouts are mirrored across the symmetry edge to full beams.
%
% Copyright (c) 2026 Jaehee Choi, Korea University

% Run from any folder; the outputs are written next to this file.
here = fileparts(mfilename('fullpath'));
proj = fileparts(fileparts(here));   % validation/Gaganelis2020 -> repository root
addpath(fullfile(proj,'src'));
outdir = here;
if ~exist(outdir,'dir'); mkdir(outdir); end
cd(outdir);
cleanup = onCleanup(@() cd(proj));

% cols: label group ex nelx nely vf penal rchi rphi Ec Es tag lmode bc bMODx bMODphi bTCE bvm
C = {
% ---- 4.10 volume sweep (MODx/MODphi/TCE)
'b=0.10','4.10',2,120,40,0.10,3,1.5,1.5,1,4,'fin_b010','c',NaN,17.7,0.2,0.2,NaN
'b=0.30','4.10',2,120,40,0.30,3,1.5,1.5,1,4,'fin_b030','c',NaN,11.1,0.1,0.3,66.9
'b=0.50','4.10',2,120,40,0.50,3,1.5,1.5,1,4,'fin_b050','c',NaN,13.6,0.3,0.8,NaN
'b=0.70','4.10',2,120,40,0.70,3,1.5,1.5,1,4,'fin_b070','c',NaN,12.5,0.9,2.1,NaN
'b=0.90','4.10',2,120,40,0.90,3,1.5,1.5,1,4,'fin_b090','c',NaN,10.0,1.7,4.1,NaN
% ---- 4.11a simple-beam E-ratio
'E1/1', '4.11a',2,120,40,0.30,3,1.5,1.5, 1, 1,'fin_a_E1_1', 'v',NaN,NaN,NaN,0.2,54.7
'1/4',  '4.11a',2,120,40,0.30,3,1.5,1.5, 1, 4,'fin_a_E1_4', 'v',NaN,NaN,NaN,0.3,66.9
'1/10', '4.11a',2,120,40,0.30,3,1.5,1.5, 1,10,'fin_a_E1_10','v',NaN,NaN,NaN,0.5,74.9
'4/1',  '4.11a',2,120,40,0.30,3,1.5,1.5, 4, 1,'fin_a_E4_1', 'v',NaN,NaN,NaN,0.3,39.9
'10/1', '4.11a',2,120,40,0.30,3,1.5,1.5,10, 1,'fin_a_E10_1','v',NaN,NaN,NaN,0.3,31.0
% ---- 4.11b fixed-end E-ratio
'E1/1.3','4.11b',7,50,50,0.30,3,1.5,1.5, 1,1.3,'fin_b_E1_1p3','v',NaN,NaN,NaN,0.5,28.9
'1/1.5', '4.11b',7,50,50,0.30,3,1.5,1.5, 1,1.5,'fin_b_E1_1p5','v',NaN,NaN,NaN,0.6, 2.4
'1/1',   '4.11b',7,50,50,0.30,3,1.5,1.5, 1, 1,'fin_b_E1_1',  'v',NaN,NaN,NaN,0.3,58.4
'1.3/1', '4.11b',7,50,50,0.30,3,1.5,1.5,1.3,1,'fin_b_E1p3_1','v',NaN,NaN,NaN,0.5,97.3
'1.5/1', '4.11b',7,50,50,0.30,3,1.5,1.5,1.5,1,'fin_b_E1p5_1','v',NaN,NaN,NaN,0.5,98.0
% ---- 4.12 mesh/filter
'60x20 r1.5', '4.12',2, 60,20,0.35,3,1.5,1.5,1,4,'fin_m60_r1p5', 'c',168.1,19.3,NaN,NaN,NaN
'120x40 r1.5','4.12',2,120,40,0.35,3,1.5,1.5,1,4,'fin_m120_r1p5','c',155.7,10.8,NaN,NaN,NaN
'240x80 r1.5','4.12',2,240,80,0.35,3,1.5,1.5,1,4,'fin_m240_r1p5','c',153.7, 8.8,NaN,NaN,NaN
'120x40 r3.0','4.12',2,120,40,0.35,3,3.0,3.0,1,4,'fin_m120_r3p0','c',171.7,19.2,NaN,NaN,NaN
'240x80 r6.0','4.12',2,240,80,0.35,3,6.0,6.0,1,4,'fin_m240_r6p0','c',174.7,19.7,NaN,NaN,NaN
% ---- 4.13 filter grid
'rx1.5rp1.5','4.13',2,120,40,0.35,3,1.5,1.5,1,4,'fin_rx1p5_rp1p5','c',155.7,10.8,NaN,NaN,NaN
'rx1.5rp3.0','4.13',2,120,40,0.35,3,1.5,3.0,1,4,'fin_rx1p5_rp3p0','c',154.9, 9.8,NaN,NaN,NaN
'rx1.5rp4.5','4.13',2,120,40,0.35,3,1.5,4.5,1,4,'fin_rx1p5_rp4p5','c',155.5, 9.9,NaN,NaN,NaN
'rx3.0rp1.5','4.13',2,120,40,0.35,3,3.0,1.5,1,4,'fin_rx3p0_rp1p5','c',171.0,19.3,NaN,NaN,NaN
'rx3.0rp3.0','4.13',2,120,40,0.35,3,3.0,3.0,1,4,'fin_rx3p0_rp3p0','c',171.7,19.2,NaN,NaN,NaN
'rx3.0rp4.5','4.13',2,120,40,0.35,3,3.0,4.5,1,4,'fin_rx3p0_rp4p5','c',172.2,19.3,NaN,NaN,NaN
'rx4.5rp1.5','4.13',2,120,40,0.35,3,4.5,1.5,1,4,'fin_rx4p5_rp1p5','c',195.8,30.3,NaN,NaN,NaN
'rx4.5rp3.0','4.13',2,120,40,0.35,3,4.5,3.0,1,4,'fin_rx4p5_rp3p0','c',195.8,30.3,NaN,NaN,NaN
'rx4.5rp4.5','4.13',2,120,40,0.35,3,4.5,4.5,1,4,'fin_rx4p5_rp4p5','c',196.1,30.2,NaN,NaN,NaN
};

M = containers.Map('KeyType','char','ValueType','any');
n = size(C,1);
for i = 1:n
    lab=C{i,1}; grp=C{i,2}; ex=C{i,3}; nelx=C{i,4}; nely=C{i,5}; vf=C{i,6};
    penal=C{i,7}; rchi=C{i,8}; rphi=C{i,9}; Ec=C{i,10}; Es=C{i,11}; tag=C{i,12};
    fprintf('\n##### [%d/%d] %s %s (DAMP ON + rphi=%.1f) #####\n', i, n, grp, lab, rphi);
    opts = struct('E_c',Ec,'E_s',Es,'no_damp',false,'rmin_phi',rphi,'tag',tag);
    [~,~,c] = MRMTopRC(nelx,nely,vf,penal,rchi,ex,opts);
    fn = sprintf('MRMTopRC_ex%d_n%dx%d_v%.2f_p%.0f_r%.1f_%s',ex,nelx,nely,vf,penal,rchi,tag);
    S = load(fullfile(fn,'results.mat'));
    r.label=lab; r.group=grp; r.ex=ex; r.folder=fn; r.lmode=C{i,13};
    r.c=c; r.MODx=S.MODx_hist(end); r.MODphi=S.MODphi_hist(end); r.TCE=S.TCE_hist(end);
    r.vminus=S.conc_ratio*100; r.loop=S.loop;
    r.bc=C{i,14}; r.bMODx=C{i,15}; r.bMODphi=C{i,16}; r.bTCE=C{i,17}; r.bvm=C{i,18};
    M(tag) = r;
    close all;
end

% ---- comparison CSV ------------------------------------------------------
fid = fopen(fullfile(outdir,'comparison_final.csv'),'w');
fprintf(fid,'group,label,c_ours,c_book,cdiff%%,MODx_ours,MODx_book,MODphi_ours,MODphi_book,TCE_ours,TCE_book,vminus_ours,vminus_book,iters\n');
for i=1:n
    r=M(C{i,12});
    fprintf(fid,'%s,%s,%.3f,%s,%s,%.2f,%s,%.2f,%s,%.2f,%s,%.2f,%s,%d\n', ...
        r.group,r.label,r.c,num2(r.bc),num2(pd(r.c,r.bc)), ...
        r.MODx,num2(r.bMODx),r.MODphi,num2(r.bMODphi),r.TCE,num2(r.bTCE), ...
        r.vminus,num2(r.bvm),r.loop);
end
fclose(fid);

% ---- combined full-beam figure (a-d) ------------------------------------
fig = figure('Color','w','Position',[60 40 1500 1650],'Visible','off');
outer = tiledlayout(fig,8,1,'TileSpacing','compact','Padding','compact');
title(outer,'MRMTopRC quantitative validation (damping ON, shipped default) vs Gaganelis (2020)','FontWeight','bold','FontSize',13);

seqA = {'fin_a_E1_1','E_c/E_s=1/1';'fin_a_E1_4','1/4';'fin_a_E1_10','1/10';'fin_a_E4_1','4/1';'fin_a_E10_1','10/1'};
seqB = {'fin_b_E1_1p3','E_c/E_s=1/1.3';'fin_b_E1_1p5','1/1.5';'fin_b_E1_1','1/1';'fin_b_E1p3_1','1.3/1';'fin_b_E1p5_1','1.5/1'};
seqC = {'fin_m60_r1p5','60x20 r=1.5';'fin_m60_r1p5','60x20 r=1.5';'fin_m120_r1p5','120x40 r=1.5';'fin_m120_r3p0','120x40 r=3.0';'fin_m240_r1p5','240x80 r=1.5';'fin_m240_r6p0','240x80 r=6.0'};
seqD = {'fin_rx1p5_rp1p5','r_\chi=1.5 r_\phi=1.5';'fin_rx1p5_rp3p0','r_\chi=1.5 r_\phi=3.0';'fin_rx1p5_rp4p5','r_\chi=1.5 r_\phi=4.5';
        'fin_rx3p0_rp1p5','r_\chi=3.0 r_\phi=1.5';'fin_rx3p0_rp3p0','r_\chi=3.0 r_\phi=3.0';'fin_rx3p0_rp4p5','r_\chi=3.0 r_\phi=4.5';
        'fin_rx4p5_rp1p5','r_\chi=4.5 r_\phi=1.5';'fin_rx4p5_rp3p0','r_\chi=4.5 r_\phi=3.0';'fin_rx4p5_rp4p5','r_\chi=4.5 r_\phi=4.5'};

pa=tiledlayout(outer,1,5,'TileSpacing','tight','Padding','tight'); pa.Layout.Tile=1; pa.Layout.TileSpan=[1 1];
title(pa,'(a) Simple beam - modulus-ratio sweep (Fig. 4.11a): v^- comparison','FontWeight','bold','FontSize',11); fillp(pa,M,seqA,'v');
pb=tiledlayout(outer,1,5,'TileSpacing','tight','Padding','tight'); pb.Layout.Tile=2; pb.Layout.TileSpan=[1 1];
title(pb,'(b) Fixed-end square beam - modulus-ratio sweep (Fig. 4.11b): v^- comparison','FontWeight','bold','FontSize',11); fillp(pb,M,seqB,'v');
pc=tiledlayout(outer,3,2,'TileSpacing','tight','Padding','tight'); pc.Layout.Tile=3; pc.Layout.TileSpan=[3 1];
title(pc,'(c) Simple beam - mesh / filter radius (Fig. 4.12): c comparison','FontWeight','bold','FontSize',11); fillp(pc,M,seqC,'c');
pd_=tiledlayout(outer,3,3,'TileSpacing','tight','Padding','tight'); pd_.Layout.Tile=6; pd_.Layout.TileSpan=[3 1];
title(pd_,'(d) Simple beam - filter-radius grid r_\chi \times r_\phi (Fig. 4.13): c comparison','FontWeight','bold','FontSize',11); fillp(pd_,M,seqD,'c');

exportgraphics(fig,'validation_combined_final.png','Resolution',220);
close(fig);

% ---- Fig. 4.10 strip (volume-ratio sweep) -----------------------------
seq10 = {'fin_b010','\beta=0.10';'fin_b030','\beta=0.30';'fin_b050','\beta=0.50';'fin_b070','\beta=0.70';'fin_b090','\beta=0.90'};
f10 = figure('Color','w','Position',[60 60 1500 360],'Visible','off');
t10 = tiledlayout(f10,1,5,'TileSpacing','tight','Padding','compact');
title(t10,'Fig. 4.10 - Simple-beam volume-ratio sweep (damping ON): MOD_x / MOD_\phi / TCE  [ours (book)]','FontWeight','bold','FontSize',12);
for k=1:size(seq10,1)
    r=M(seq10{k,1});
    ax=nexttile(t10);
    S=load(fullfile(r.folder,'results.mat'));
    x=S.x; phi=S.phi;
    rgb=zeros(size(x,1),size(x,2),3);
    rgb(:,:,1)=1-x+x.*phi; rgb(:,:,2)=1-x; rgb(:,:,3)=1-x+x.*(1-phi);
    rgb=min(max(rgb,0),1);
    rgb=[fliplr(rgb), rgb];   % full beam
    image(ax,rgb); axis(ax,'image','off');
    lab=sprintf('%s\nMOD_x=%.1f (%.1f)\nMOD_\\phi=%.1f (%.1f)  TCE=%.1f (%.1f)', ...
        seq10{k,2}, r.MODx, r.bMODx, r.MODphi, r.bMODphi, r.TCE, r.bTCE);
    title(ax,lab,'FontSize',8,'FontWeight','normal');
end
exportgraphics(f10,'strip_Fig4.10_final.png','Resolution',220);   % one-row strip; the montage is written by run_validation_volume.m
close(f10);

disp('ALL_DONE_FINAL');
end

% -------------------------------------------------------------------------
function fillp(pl, M, seq, lmode)
for k=1:size(seq,1)
    ax=nexttile(pl);
    r=M(seq{k,1});
    S=load(fullfile(r.folder,'results.mat'));
    x=S.x; phi=S.phi;
    rgb=zeros(size(x,1),size(x,2),3);
    rgb(:,:,1)=1-x+x.*phi; rgb(:,:,2)=1-x; rgb(:,:,3)=1-x+x.*(1-phi);
    rgb=min(max(rgb,0),1);
    if r.ex==2; rgb=[fliplr(rgb), rgb]; end
    image(ax,rgb); axis(ax,'image','off');
    if strcmp(lmode,'c')
        lab=sprintf('%s\nc=%.1f  M_\\chi=%.0f%%',seq{k,2},S.c_hist(end),S.MODx_hist(end));
    else
        lab=sprintf('%s\nv^-=%.1f%%',seq{k,2},S.conc_ratio*100);
    end
    title(ax,lab,'FontSize',7.5,'FontWeight','normal');
end
end

function s=num2(v); if isnan(v); s='-'; else; s=sprintf('%.2f',v); end; end
function d=pd(o,b); if isnan(b)||b==0; d=NaN; else; d=(o-b)/b*100; end; end
