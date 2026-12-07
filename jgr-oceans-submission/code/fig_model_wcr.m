clear; close all; clc;
%% Load data
dirName     = '/Users/ywang/Documents/research/adcp_wcr/surface/figures_for_paper/';
fileName    = 'sbfront_grd.mat';
load([dirName fileName]);
%%
dirName = '/Users/ywang/Documents/research/adcp_wcr/surface/figures_for_paper/';
load([dirName 'sbfront_grd.mat']);
fileName    = 'sbfront_his_delrho100_case48.mat';
load([dirName fileName])
sbfront100  = data;
clear data;
fileName    = 'sbfront_his_delrho50_case48.mat';
load([dirName fileName])
sbfront050  = data;
clear data;

%%% Save the WCR dye into the original structs
fileName    = 'sbfront_his_delrho100_case48_dye_wcr.mat';
load([dirName fileName])
sbfront100.dye_wcr = data.dye_wcr;
clear data;
%% 
grdfile     = '/Users/ywang/Documents/research/roms/make_nc/sbfront_3d_grid_i4.nc'; 
ng          = roms_get_grid(grdfile);
z_r         = grd.z_r;
z_w         = grd.z_w;
xx = ng.lon_rho(1,:)/1e3; xx = xx - xx(1,601); % xx in terms of distance from initial wcr center
yy = ng.lat_rho(:,1)/1e3; yy = yy - yy(end,1); % yy in terms of distance from coast

% y-indices for the line locations - DO NOT CHANGE
yy_ind = [294  99];

% % Get all of the above locations for the v-grids
% xrange_v = find_min_val_1d(xx_v,xx(201)):find_min_val_1d(xx_v,xx(1001));
% yrange_v = find_min_val_1d(yy_v,yy(34)):find_min_val_1d(yy_v,yy(593));
% yy_ind_v = [find_min_val_1d(yy_v,yy(294)) ...
%             find_min_val_1d(yy_v,yy(99))];
%% For timestep = 1
tind = 1;

h = figure(1); clf;
t = tiledlayout(3,1);

%%% Density
t_rho = tiledlayout(t,1,2);
t_rho.Layout.Tile = 1;
% plot of delrho50 density
data  = sbfront050;
tile1_rho = nexttile(t_rho,[1 1]);
p = pcolor(xx,yy,squeeze(data.rho(tind,60,:,:)),'EdgeColor','none');
clim([26 26.3])
cmap = colormap('sky');
colormap(tile1_rho,cmap);
hold on; yline(yy(yy_ind(1)),'k--','Line 1','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','Line 2','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on
% [cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','k','ShowText','on','linewidth',0.4);
% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% [cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','on','linewidth',0.8);
% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 
contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);
axis equal
xlim([-225 225]); xticks([-200:100:200]);
xticklabels({});
ylim([-400 -100]);
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');
title('\Delta\rho=0.5 (less buoyant)','FontWeight','normal','FontSize',12)

% plot of delrho100 density
data  = sbfront100;
tile2_rho = nexttile(t_rho,[1 1]);
p = pcolor(xx,yy,squeeze(data.rho(tind,60,:,:)),'EdgeColor','none');
clim([26 26.3])
cmap = colormap('sky');
colormap(tile2_rho,cmap);
hold on; yline(yy(yy_ind(1)),'k--','Line 1','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','Line 2','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on
% [cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','k','ShowText','on','linewidth',0.4);
% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% [cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','on','linewidth',0.8);
% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 
contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([-225 225]); xticks([-200:100:200]);
xticklabels({});
ylim([-400 -100]);
yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');
title('\Delta\rho=1.0 (more buoyant)','FontWeight','normal','FontSize',12)

cb = colorbar(); 
ylabel(cb,'Density [kg/m^3]','FontSize',12);
cb.Layout.Tile = 'east';

t_rho.TileSpacing = 'compact'; t_rho.Padding = 'none';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% SSH
t_ssh = tiledlayout(t,1,2);
t_ssh.Layout.Tile = 2;
% plot of delrho50 
data  = sbfront050;
tile1_ssh = nexttile(t_ssh,[1 1]);
p = pcolor(xx,yy,100*squeeze(data.zeta(tind,:,:)),'EdgeColor','none');
clim([0 120])
cmap = cmocean('balance','pivot',0);
colormap(tile1_ssh,cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on
% [cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','w','ShowText','off','linewidth',0.4);
% [cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','off','linewidth',0.8);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 
contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);
axis equal
xlim([-225 225]); xticks([-200:100:200]);
xticklabels({});
ylim([-400 -100]);
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');

% plot of delrho100 density
data  = sbfront100;
tile2_ssh = nexttile(t_ssh,[1 1]);
p = pcolor(xx,yy,100*squeeze(data.zeta(tind,:,:)),'EdgeColor','none');
clim([0 120])
cmap = cmocean('balance','pivot',0);
colormap(tile2_ssh,cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on
% [cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','w','ShowText','off','linewidth',0.4);
% [cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','off','linewidth',0.8);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 
contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);
axis equal
xlim([-225 225]); xticks([-200:100:200]);
xticklabels({});
ylim([-400 -100]);
yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');

cb = colorbar(); 
ylabel(cb,'SSH [cm]','FontSize',12);
cb.Layout.Tile = 'east';

t_ssh.TileSpacing = 'compact'; t_ssh.Padding = 'none';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Dye
t_dye = tiledlayout(t,1,2);
t_dye.Layout.Tile = 3;
% plot of delrho50 density
data  = sbfront050;
tile1_dye = nexttile(t_dye,[1 1]);
p = pcolor(xx,yy,squeeze(data.dye_shelf(tind,60,:,:)),'EdgeColor','none');
clim([0 1])
cmap = flipud(cmocean('haline'));
colormap(tile1_dye,cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on
% [cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','k','ShowText','off','linewidth',0.4);
% % clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','off','linewidth',0.8);
% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 
contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);
axis equal
xlim([-225 225]); xticks([-200:100:200]);
ylim([-400 -100]);
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');

% plot of delrho100 shelf tracer
data  = sbfront100;
tile2_dye = nexttile([1 1]);
p = pcolor(xx,yy,squeeze(data.dye_shelf(tind,60,:,:)),'EdgeColor','none');
clim([0 1])
% clim([26 26.3])
% clim([0 1])
% cmap = flipud(cmocean('haline'));
cmap = flipud(cmocean('haline'));
colormap(tile2_dye,cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on
% [cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','k','ShowText','off','linewidth',0.4);
% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% [cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','off','linewidth',0.8);
% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 
contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);
axis equal
xlim([-225 225]); xticks([-200:100:200]); 
ylim([-400 -100]);
yticklabels({});
grid on
set(gca,'layer','top','FontSize',11);

cb = colorbar(); 
ylabel(cb,'Shelf Tracer Conc [kg/m^3]','FontSize',12);
cb.Layout.Tile = 'east';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
title(t,'Day 1 00:00','FontSize',15,'FontWeight','normal');
t_dye.TileSpacing = 'compact'; t_dye.Padding = 'none';

xlabel(t,'Along-shore distance from WCR center [km]');
ylabel(t,'Cross-shore distance from coast [km]')

t.TileSpacing = 'compact';
set(gcf,'Units','inches','Position',[1.6875 0 8.0729 7.3333])

%% For timestep = 5 (day 3 00:00)
tind = 3;

h2 = figure(2); clf;
t = tiledlayout(3,1);

%%% Density
t_rho = tiledlayout(t,1,2);
t_rho.Layout.Tile = 1;
% plot of delrho50 density
data  = sbfront050;
tile1_rho = nexttile(t_rho,[1 1]);
p = pcolor(xx,yy,squeeze(data.rho(tind,60,:,:)),'EdgeColor','none');
clim([26 26.3])
cmap = colormap('sky');
colormap(tile1_rho,cmap);
hold on; yline(yy(yy_ind(1)),'k--','Line 1','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','Line 2','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','k','ShowText','on','linewidth',0.4);
clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','on','linewidth',0.8);
clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([-225 225]); xticks([-200:100:200]);
xticklabels({});
ylim([-400 -100]);
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');
title('\Delta\rho=0.5 (less buoyant)','FontWeight','normal','FontSize',12)

% plot of delrho100 density
data  = sbfront100;
tile2_rho = nexttile(t_rho,[1 1]);
p = pcolor(xx,yy,squeeze(data.rho(tind,60,:,:)),'EdgeColor','none');
clim([26 26.3])
cmap = colormap('sky');
colormap(tile2_rho,cmap);
hold on; yline(yy(yy_ind(1)),'k--','Line 1','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','Line 2','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','k','ShowText','on','linewidth',0.4);
clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','on','linewidth',0.8);
clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([-225 225]); xticks([-200:100:200]);
xticklabels({});
ylim([-400 -100]);
yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');
title('\Delta\rho=1.0 (more buoyant)','FontWeight','normal','FontSize',12)

cb = colorbar(); 
ylabel(cb,'Density [kg/m^3]','FontSize',12);
cb.Layout.Tile = 'east';

t_rho.TileSpacing = 'compact'; t_rho.Padding = 'none';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% SSH
t_ssh = tiledlayout(t,1,2);
t_ssh.Layout.Tile = 2;
% plot of delrho50 
data  = sbfront050;
tile1_ssh = nexttile(t_ssh,[1 1]);
p = pcolor(xx,yy,100*squeeze(data.zeta(tind,:,:)),'EdgeColor','none');
clim([0 60])
cmap = cmocean('balance','pivot',0);
colormap(tile1_ssh,cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','k','ShowText','off','linewidth',0.4);
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','off','linewidth',0.8);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([-225 225]); xticks([-200:100:200]);
xticklabels({});
ylim([-400 -100]);
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');

% plot of delrho100 density
data  = sbfront100;
tile2_ssh = nexttile(t_ssh,[1 1]);
p = pcolor(xx,yy,100*squeeze(data.zeta(tind,:,:)),'EdgeColor','none');
clim([0 60])
cmap = cmocean('balance','pivot',0);
colormap(tile2_ssh,cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','w','ShowText','off','linewidth',0.4);
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','off','linewidth',0.8);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([-225 225]); xticks([-200:100:200]);
xticklabels({});
ylim([-400 -100]);
yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');

cb = colorbar(); 
ylabel(cb,'SSH [cm]','FontSize',12);
cb.Layout.Tile = 'east';

t_ssh.TileSpacing = 'compact'; t_ssh.Padding = 'none';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Dye
t_dye = tiledlayout(t,1,2);
t_dye.Layout.Tile = 3;
% plot of delrho50 density
data  = sbfront050;
tile1_dye = nexttile(t_dye,[1 1]);
p = pcolor(xx,yy,squeeze(data.dye_shelf(tind,60,:,:)),'EdgeColor','none');
clim([0 1])
cmap = flipud(cmocean('haline'));
colormap(tile1_dye,cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','k','ShowText','off','linewidth',0.4);
% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','off','linewidth',0.8);
% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([-225 225]); xticks([-200:100:200]);
ylim([-400 -100]);
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');

% plot of delrho100 density
data  = sbfront100;
tile2_dye = nexttile([1 1]);
p = pcolor(xx,yy,squeeze(data.dye_shelf(tind,60,:,:)),'EdgeColor','none');
clim([0 1])
% clim([26 26.3])
% clim([0 1])
% cmap = flipud(cmocean('haline'));
cmap = flipud(cmocean('haline'));
colormap(tile2_dye,cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','k','ShowText','off','linewidth',0.4);
% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','off','linewidth',0.8);
% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([-225 225]); xticks([-200:100:200]); 
ylim([-400 -100]);
yticklabels({});
grid on
set(gca,'layer','top','FontSize',11);

cb = colorbar(); 
ylabel(cb,'Shelf Tracer Conc [kg/m^3]','FontSize',12);
cb.Layout.Tile = 'east';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
title(t,'Day 3 00:00','FontSize',15,'FontWeight','normal');
t_dye.TileSpacing = 'compact'; t_dye.Padding = 'none';

xlabel(t,'Along-shore distance from WCR center [km]');
ylabel(t,'Cross-shore distance from coast [km]')

t.TileSpacing = 'compact';
set(gcf,'Units','inches','Position',[1.6875 0 8.0729 7.3333])

%% For timestep = 5 (day 3 00:00)
tind = 3;

h3 = figure(3); clf;
t = tiledlayout(3,1);

%%% Density
t_rho = tiledlayout(t,1,2);
t_rho.Layout.Tile = 1;
% plot of delrho50 density
data  = sbfront050;
tile1_rho = nexttile(t_rho,[1 1]);
p = pcolor(xx,yy,squeeze(data.rho(tind,60,:,:)),'EdgeColor','none');
clim([26 26.3])
cmap = colormap('sky');
colormap(tile1_rho,cmap);
hold on; yline(yy(yy_ind(1)),'k--','Line 1','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','Line 2','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','k','ShowText','on','linewidth',0.4);
clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','on','linewidth',0.8);
clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([-225 225]); xticks([-200:100:200]);
xticklabels({});
ylim([-400 -100]);
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');
title('\Delta\rho=0.5 (less buoyant)','FontWeight','normal','FontSize',12)

% plot of delrho100 density
data  = sbfront100;
tile2_rho = nexttile(t_rho,[1 1]);
p = pcolor(xx,yy,squeeze(data.rho(tind,60,:,:)),'EdgeColor','none');
clim([26 26.3])
cmap = colormap('sky');
colormap(tile2_rho,cmap);
hold on; yline(yy(yy_ind(1)),'k--','Line 1','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','Line 2','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','k','ShowText','on','linewidth',0.4);
clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','on','linewidth',0.8);
clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([-225 225]); xticks([-200:100:200]);
xticklabels({});
ylim([-400 -100]);
yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');
title('\Delta\rho=1.0 (more buoyant)','FontWeight','normal','FontSize',12)

cb = colorbar(); 
ylabel(cb,'Density [kg/m^3]','FontSize',12);
cb.Layout.Tile = 'east';

t_rho.TileSpacing = 'compact'; t_rho.Padding = 'none';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% SSH
t_ssh = tiledlayout(t,1,2);
t_ssh.Layout.Tile = 2;
% plot of delrho50 
data  = sbfront050;
tile1_ssh = nexttile(t_ssh,[1 1]);
p = pcolor(xx,yy,100*squeeze(data.zeta(tind,:,:)),'EdgeColor','none');
clim([0 60])
cmap = cmocean('balance','pivot',0);
colormap(tile1_ssh,cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','k','ShowText','off','linewidth',0.4);
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','off','linewidth',0.8);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([-225 225]); xticks([-200:100:200]);
xticklabels({});
ylim([-400 -100]);
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');

% plot of delrho100 density
data  = sbfront100;
tile2_ssh = nexttile(t_ssh,[1 1]);
p = pcolor(xx,yy,100*squeeze(data.zeta(tind,:,:)),'EdgeColor','none');
clim([0 60])
cmap = cmocean('balance','pivot',0);
colormap(tile2_ssh,cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelHorizontalAlignment','left','LabelVerticalAlignment','middle','FontSize',12)
hold on
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','w','ShowText','off','linewidth',0.4);
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','off','linewidth',0.8);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([-225 225]); xticks([-200:100:200]);
xticklabels({});
ylim([-400 -100]);
yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');

cb = colorbar(); 
ylabel(cb,'SSH [cm]','FontSize',12);
cb.Layout.Tile = 'east';

t_ssh.TileSpacing = 'compact'; t_ssh.Padding = 'none';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Dye
t_dye = tiledlayout(t,1,2);
t_dye.Layout.Tile = 3;
% plot of delrho50 density
data  = sbfront050;
tile1_dye = nexttile(t_dye,[1 1]);
p = pcolor(xx,yy,squeeze(data.dye_shelf(tind,60,:,:)),'EdgeColor','none');
clim([0 1])
cmap = flipud(cmocean('haline'));
colormap(tile1_dye,cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','k','ShowText','off','linewidth',0.4);
% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','off','linewidth',0.8);
% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([-225 225]); xticks([-200:100:200]);
ylim([-400 -100]);
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');

% plot of delrho100 density
data  = sbfront100;
tile2_dye = nexttile([1 1]);
p = pcolor(xx,yy,squeeze(data.dye_shelf(tind,60,:,:)),'EdgeColor','none');
clim([0 1])
% clim([26 26.3])
% clim([0 1])
% cmap = flipud(cmocean('haline'));
cmap = flipud(cmocean('haline'));
colormap(tile2_dye,cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26 26],'color','k','ShowText','off','linewidth',0.4);
% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
[cc,hh] = contour(xx,yy,squeeze(data.rho(tind,60,:,:)),[26.3 26.3],'color','k','ShowText','off','linewidth',0.8);
% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([-225 225]); xticks([-200:100:200]); 
ylim([-400 -100]);
yticklabels({});
grid on
set(gca,'layer','top','FontSize',11);

cb = colorbar(); 
ylabel(cb,'Shelf Tracer Conc [kg/m^3]','FontSize',12);
cb.Layout.Tile = 'east';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
title(t,'Day 4 12:00','FontSize',15,'FontWeight','normal');
t_dye.TileSpacing = 'compact'; t_dye.Padding = 'none';

xlabel(t,'Along-shore distance from WCR center [km]');
ylabel(t,'Cross-shore distance from coast [km]')

t.TileSpacing = 'compact';
set(gcf,'Units','inches','Position',[1.6875 0 8.0729 7.3333])

%% Top-down plots of depth-integrated shelf tracer
%% For shelf tracer

h = figure(4); clf;
t = tiledlayout(2,7);

%%% timesteps 1,3,5,7
data  = sbfront050;

nexttile(1); 
tind = 1;
p = pcolor(xx,yy,squeeze(sum(squeeze(data.dye_shelf(tind,:,:,:)),1)),'EdgeColor','none');
clim([0 1]);
hold on; 
wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 

contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);

cmap = flipud(cmocean('haline'));
colormap(cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([0 120]); xticklabels({});
ylim([-260 -150]); 
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');
title('Day 1 00:00','FontWeight','normal','FontSize',12)

nexttile(2); 
tind = 2;
p = pcolor(xx,yy,squeeze(sum(squeeze(data.dye_shelf(tind,:,:,:)),1)),'EdgeColor','none');
clim([0 1]);
hold on; 
wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 

contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);

cmap = flipud(cmocean('haline'));
colormap(cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([0 120]); xticklabels({});
ylim([-260 -150]); yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');
title('Day 1 12:00','FontWeight','normal','FontSize',12)

nexttile(3); 
tind = 3;
p = pcolor(xx,yy,squeeze(sum(squeeze(data.dye_shelf(tind,:,:,:)),1)),'EdgeColor','none');
clim([0 1]); hold on; wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 

contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);

cmap = flipud(cmocean('haline'));
colormap(cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([0 120]); xticklabels({});
ylim([-260 -150]); yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');
title('Day 2 00:00','FontWeight','normal','FontSize',12)

nexttile(4); 
tind = 4;
p = pcolor(xx,yy,squeeze(sum(squeeze(data.dye_shelf(tind,:,:,:)),1)),'EdgeColor','none');
clim([0 1]); hold on; wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 

contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);

cmap = flipud(cmocean('haline'));
colormap(cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([0 120]); xticklabels({});
ylim([-260 -150]); yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');
title('Day 2 12:00','FontWeight','normal','FontSize',12)

nexttile(5); 
tind = 5;
p = pcolor(xx,yy,squeeze(sum(squeeze(data.dye_shelf(tind,:,:,:)),1)),'EdgeColor','none');
clim([0 1]); hold on; wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 

contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);

cmap = flipud(cmocean('haline'));
colormap(cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([0 120]); xticklabels({});
ylim([-260 -150]); yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');
title('Day 3 00:00','FontWeight','normal','FontSize',12)

nexttile(6); 
tind = 6;
p = pcolor(xx,yy,squeeze(sum(squeeze(data.dye_shelf(tind,:,:,:)),1)),'EdgeColor','none');
clim([0 1]); hold on; wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 

contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);

cmap = flipud(cmocean('haline'));
colormap(cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([0 120]); xticklabels({});
ylim([-260 -150]); yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');
title('Day 3 12:00','FontWeight','normal','FontSize',12)

nexttile(7); 
tind = 7;
p = pcolor(xx,yy,squeeze(sum(squeeze(data.dye_shelf(tind,:,:,:)),1)),'EdgeColor','none');
clim([0 1]); hold on; wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 

contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);

cmap = flipud(cmocean('haline'));
colormap(cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([0 120]); xticklabels({});
ylim([-260 -150]); yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');
title('Day 4 00:00','FontWeight','normal','FontSize',12)

%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
data  = sbfront100;

nexttile(8); 
tind = 1;
p = pcolor(xx,yy,squeeze(sum(squeeze(data.dye_shelf(tind,:,:,:)),1)),'EdgeColor','none');
clim([0 1]);
hold on; 
wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 

contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);

cmap = flipud(cmocean('haline'));
colormap(cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([0 120]); 
ylim([-260 -150]); 
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');

nexttile(9); 
tind = 2;
p = pcolor(xx,yy,squeeze(sum(squeeze(data.dye_shelf(tind,:,:,:)),1)),'EdgeColor','none');
clim([0 1]);
hold on; 
wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 

contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);

cmap = flipud(cmocean('haline'));
colormap(cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([0 120]); 
ylim([-260 -150]); yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');

nexttile(10); 
tind = 3;
p = pcolor(xx,yy,squeeze(sum(squeeze(data.dye_shelf(tind,:,:,:)),1)),'EdgeColor','none');
clim([0 1]); hold on; wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 

contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);

cmap = flipud(cmocean('haline'));
colormap(cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([0 120]); 
ylim([-260 -150]); yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');

nexttile(11); 
tind = 4;
p = pcolor(xx,yy,squeeze(sum(squeeze(data.dye_shelf(tind,:,:,:)),1)),'EdgeColor','none');
clim([0 1]); hold on; wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 

contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);

cmap = flipud(cmocean('haline'));
colormap(cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([0 120]); 
ylim([-260 -150]); yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');

nexttile(12); 
tind = 5;
p = pcolor(xx,yy,squeeze(sum(squeeze(data.dye_shelf(tind,:,:,:)),1)),'EdgeColor','none');
clim([0 1]); hold on; wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 

contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);

cmap = flipud(cmocean('haline'));
colormap(cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([0 120]); 
ylim([-260 -150]); yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');

nexttile(13); 
tind = 6;
p = pcolor(xx,yy,squeeze(sum(squeeze(data.dye_shelf(tind,:,:,:)),1)),'EdgeColor','none');
clim([0 1]); hold on; wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 

contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);

cmap = flipud(cmocean('haline'));
colormap(cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([0 120]); 
ylim([-260 -150]); yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');

nexttile(14); 
tind = 7;
p = pcolor(xx,yy,squeeze(sum(squeeze(data.dye_shelf(tind,:,:,:)),1)),'EdgeColor','none');
clim([0 1]); hold on; wcr_dye = squeeze(sum(squeeze(data.dye_wcr(tind,:,:,:)),1)); 

contour(xx,yy,wcr_dye,[10 40],'color','m','ShowText','off','linewidth',0.8);

cmap = flipud(cmocean('haline'));
colormap(cmap);
hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
hold on

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);

% clabel(cc,hh,'color','k','LabelSpacing',400,'FontSize',11);
% hold on; plot([xx(xrange(1)) xx(xrange(end))],[yy(yrange(1)) yy(yrange(end))],'k--','LineWidth',1.5)
axis equal
xlim([0 120]); 
ylim([-260 -150]); yticklabels({});
grid on
set(gca,'layer','top','FontSize',11,'TickDir','both');


cb = colorbar();
ylabel(cb,'Depth-Integrated Shelf Tracer Conc [kg/m^3]','FontSize',12);
cb.Layout.Tile = 'east';

xlabel(t,'Along-shore distance from WCR center [km]');
ylabel(t,'Cross-shore distance from coast [km]')

t.TileSpacing = 'compact';
set(gcf,'Units','inches','Position',[0.4688 2.3646 12.8020 3.4896])
