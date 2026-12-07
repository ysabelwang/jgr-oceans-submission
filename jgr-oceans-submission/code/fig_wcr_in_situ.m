%%
cd('/Users/ywang/Documents/research/adcp_wcr/surface/figures_for_paper')
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_sst.mat')
load('/Users/ywang/Documents/research/adcp_wcr/sst/wcr_0407.mat');
load('/Users/ywang/Documents/research/adcp_wcr/sst/wcr_0416.mat');
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_adt.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_ellipse.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/sst_l3_products/leo/sst_leo.mat')
load('/Users/ywang/Documents/research/adcp_wcr/wcr01_38/wcr01_38.mat')
load('/Users/ywang/Documents/research/adcp_wcr/wcr02_38/wcr02_38.mat')
load('/Users/ywang/Documents/research/reverse_geostrophy/wcr01_rg.mat')
load('/Users/ywang/Documents/research/reverse_geostrophy/wcr02_rg.mat')
load('/Users/ywang/Documents/research/adcp_wcr/wcr01_300/wcr01_300.mat');
load('/Users/ywang/Documents/research/adcp_wcr/wcr01_300/wcr01_300_underway.mat');
load('/Users/ywang/Documents/research/adcp_wcr/wcr02_300/wcr02_300.mat');
load('/Users/ywang/Documents/research/adcp_wcr/wcr02_300/wcr02_300_underway.mat');


[bathy_lat,bathy_lon,bathy_depth] = get_bathy('/Users/ywang/Documents/research/bathy_gebco/GEBCO_28_Oct_2025_aee2a89251bf/gebco_2025_n52.0_s30.0_w-80.0_e-50.0.nc');
wcr01_rg.vprime = wcr01_rg.vprime';
wcr02_rg.vprime = wcr02_rg.vprime';
wcr01_rg.uprime = wcr01_rg.uprime';
wcr02_rg.uprime = wcr02_rg.uprime';


[lon_min,lon_max] = deal(-70,-63);
[lat_min,lat_max] = deal(37.8,41.5);
%%
% num_ring = '01';
% wcr_date = datetime(2023,04,7);
% wcr_underway = wcr01_300_underway;
% wcr_300 = wcr01_300;
% wcr = wcr01;
% title_text = 'T1 (April 7-8)';

num_ring = '02';
wcr_date = datetime(2023,04,17);
wcr_underway = wcr02_300_underway;
wcr_300 = wcr02_300;
wcr = wcr02;
title_text = 'T2 (April 17)';


salt_min = 34;

try
    idx = intersect(find_min_val_1d(wcr_underway.dist,wcr.dist(wcr.streamer_idx(1))):find_min_val_1d(wcr_underway.dist,wcr.dist(wcr.streamer_idx(end))), ...
                    find(wcr_underway.sbe45s <= salt_min));
    idx_adcp = find_min_val_1d(wcr.dist,wcr_underway.dist(idx(1))):find_min_val_1d(wcr.dist,wcr_underway.dist(idx(end)));
catch
    idx = intersect(find_min_val_1d(wcr_underway.dist,wcr.dist(wcr.streamer_idx_right(1))):find_min_val_1d(wcr_underway.dist,wcr.dist(wcr.streamer_idx_right(end))), ...
                    find(wcr_underway.sbe45s <= salt_min));
    idx_adcp = find_min_val_1d(wcr.dist,wcr_underway.dist(idx(1))):find_min_val_1d(wcr.dist,wcr_underway.dist(idx(end)));

end


% Plot SST + near-surface salt + near-surface temp
figname = ['wcr' num_ring '_adcp_top_panel'];
h1 = figure(12345); clf
set(gcf,'Units','inches','Position',[0 0 5.85 4])

t0 = tiledlayout(4,2);
t_sst       = tiledlayout(t0,2,2); t_sst.Layout.Tile = 1;       t_sst.Layout.TileSpan       = [2 2];
t_sfc       = tiledlayout(t0,2,2); t_sfc.Layout.Tile = 5;       t_sfc.Layout.TileSpan      = [2 2];
% t_temp      = tiledlayout(t0,1,2); t_temp.Layout.Tile = 7;      t_temp.Layout.TileSpan      = [1 2];
% t_azimuthal = tiledlayout(t0,3,1); t_azimuthal.Layout.Tile = 5; t_azimuthal.Layout.TileSpan = [3 1];
% t_along     = tiledlayout(t0,3,1); t_along.Layout.Tile = 8;     t_along.Layout.TileSpan     = [3 1];


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% SST map
t_sst_wcr1 = nexttile(t_sst,1,[2 2]);

m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
p = m_pcolor(sst.lon,sst.lat,sst.data(:,:,find(sst.time==wcr_date))');
p.FaceAlpha = 0.9;
hold on
m_pcolor(sst_leo.lon,sst_leo.lat,sst_leo.data(:,:,find(sst_leo.time==wcr_date))','EdgeColor','none');
cmocean('thermal')
hold on;
idx_cruise_1 = find_min_val_1d(wcr.dist,-130);
idx_cruise_2 = find_min_val_1d(wcr.dist,130);
cruisetrack1 = m_plot([wcr.lon(idx_cruise_1) wcr.lon(idx_cruise_2)], ...
    [wcr.lat(idx_cruise_1) wcr.lat(idx_cruise_2)], ...
    'Color','r','LineWidth',1.2);
hold on
m_plot(wcr.lon(idx_cruise_1),wcr.lat(idx_cruise_1),'s','MarkerSize',8,'MarkerFaceColor','r','MarkerEdgeColor','w','LineWidth',0.5)
hold on
m_plot(wcr.lon(idx_cruise_2),wcr.lat(idx_cruise_2),'^','MarkerSize',8,'MarkerFaceColor','r','MarkerEdgeColor','w','LineWidth',0.5)

hold on
[C,hh] = m_contour(bathy_lon, ...
         bathy_lat, ...
         abs(bathy_depth)',...
         [200 200],...
         'LineWidth',0.8,...
         'ShowText','on','LineWidth',0.6,'Color','k'...
         );
clabel(C,hh,'FontSize',12,'Color','k',...
   'FontName','Arial', ...
   'LabelSpacing',300);

m_usercoast('usne','patch',[0.8 0.8 0.8],'edgecolor','none');
m_grid('linestyle','--','linewidth',0.1,'box','on','xtick',-69:2:-63,'ytick',38:1:42,'tickdir','out','fontsize',10);
clim([2 25]);

hold on
tind = find(adt.time==wcr_date);
[~,~,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(tind),wcr_ellipse.lon(tind),wcr_ellipse.lat(tind),wcr_ellipse.a(tind),wcr_ellipse.b(tind));
hold on
m_plot(rotated_ellipse(1,:),rotated_ellipse(2,:),'k--','linewidth',1.2);

% Plot streamer markers
hold on;
m_plot(mean([wcr.lon(idx_adcp(1)) wcr.lon(idx_adcp(end))]),...
       mean([wcr.lat(idx_adcp(1)) wcr.lat(idx_adcp(end))]), ...
       'p','MarkerFaceColor','k','MarkerEdgeColor','w','MarkerSize',8);



hold on;

title(title_text,'FontSize',15,'FontWeight','normal')

k = colorbar('ticks',[5:5:25],'FontSize',11,'AxisLocation','out');
k.Label.String = 'SST [\circC]';
k.Label.FontSize = 12;
% k.Label.Rotation = 90;
k.Layout.Tile = 'east';
k.Label.HorizontalAlignment = 'center';
k.Label.VerticalAlignment = 'top';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Salinity

t_wcr1_salt = nexttile(t_sfc,1,[1 2]); cla

zmax = find_min_val_1d(wcr.depth,50);
streamer_vel = nanmean(nanmean(wcr.vprime(idx_adcp,zmax)));
RGB = orderedcolors("gem");
% xline(0,'-','Color',[0.2 0.2 0.2],'LineWidth',0.5)
hold on
yline(salt_min,'--','LineWidth',0.8,'Alpha',0.6)
plot(wcr_underway.dist,wcr_underway.sbe45s,'LineWidth',0.8,'Color',RGB(1,:))
ylim([31.5 37])
xticklabels({''})
xlim([-145 145])
xticks([-150:25:150])
ylabel('Salinity','FontSize',13)
ax = gca;
ax.FontSize = 10;
ax.XAxis.TickDirection = 'both';
% box on
ax.XAxisLocation = 'bottom';
grid on

% Fix the box
yline(ax.YLim(end),'LineWidth',ax.XAxis.LineWidth,'Color',ax.XAxis.Color);
xline(ax.XLim(end),'LineWidth',ax.XAxis.LineWidth,'Color',ax.XAxis.Color);
% Plot the WCR markers
hold on
plot(-130,ax.YLim(end),'s','MarkerSize',7,'MarkerFaceColor','red','MarkerEdgeColor','none')
hold on
plot(130,ax.YLim(end),'^','MarkerSize',7,'MarkerFaceColor','red','MarkerEdgeColor','none')

% Plot the streamer markers
hold on
plot(mean([wcr.dist(idx_adcp(1)) wcr.dist(idx_adcp(end))]), ...
    mean([ax.YLim(end) ax.YLim(end)]),'p','MarkerSize',12,'MarkerFaceColor','k','MarkerEdgeColor','w')
xline(wcr.dist(idx_adcp(1)),'-','LineWidth',0.8,'Color','k','Alpha',0.6)
xline(wcr.dist(idx_adcp(end)),'-','LineWidth',0.8,'Color','k','Alpha',0.6)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Temperature

t_wcr1_temp = nexttile(t_sfc,3,[1 2]); cla
zmax = find_min_val_1d(wcr.depth,50);
streamer_vel = nanmean(nanmean(wcr.vprime(idx_adcp,zmax)));
RGB = orderedcolors("gem");
% xline(0,'-','Color',[0.2 0.2 0.2],'LineWidth',0.5)
hold on
hold on
plot(wcr_underway.dist,wcr_underway.sbe45t,'LineWidth',0.8,'Color',RGB(1,:))
% hold on;
% scatter(wcr_underway.dist(idx),wcr_underway.sbe45t(idx),2,'filled','MarkerFaceColor',RGB(1,:))
ylim([6 22])
xlim([-145 145])
xticks([-150:25:150])
ylabel('Temp [\circC]','FontSize',13)
set(gca,'FontSize',10)
grid on
ax = gca; box on;

hold on
plot(-130,ax.YLim(end),'s','MarkerSize',7,'MarkerFaceColor','red','MarkerEdgeColor','none')
hold on
plot(130,ax.YLim(end),'^','MarkerSize',7,'MarkerFaceColor','red','MarkerEdgeColor','none')

% Fix the box
yline(ax.YLim(end),'LineWidth',ax.XAxis.LineWidth,'Color',ax.XAxis.Color);
xline(ax.XLim(end),'LineWidth',ax.XAxis.LineWidth,'Color',ax.XAxis.Color);
% Plot the WCR markers
hold on
plot(-130,ax.YLim(end),'s','MarkerSize',7,'MarkerFaceColor','red','MarkerEdgeColor','none')
hold on
plot(130,ax.YLim(end),'^','MarkerSize',7,'MarkerFaceColor','red','MarkerEdgeColor','none')

% Plot the streamer markers
hold on
plot(mean([wcr.dist(idx_adcp(1)) wcr.dist(idx_adcp(end))]), ...
    mean([ax.YLim(end) ax.YLim(end)]),'p','MarkerSize',12,'MarkerFaceColor','k','MarkerEdgeColor','w')
xline(wcr.dist(idx_adcp(1)),'-','LineWidth',0.8,'Color','k','Alpha',0.6)
xline(wcr.dist(idx_adcp(end)),'-','LineWidth',0.8,'Color','k','Alpha',0.6)

t_sfc.TileSpacing = 'compact';
xlabel(t_sfc,'Distance from WCR center [km]','FontSize',13);

exportgraphics(h1,strcat(figname,'.png'),Padding=0,Resolution=300)
%% Plot azimuthal velocity
figname = ['wcr' num_ring '_adcp_azimuthal'];

h2 = figure(12346); clf;
set(gcf,'Units','inches','Position',[0 0 5.85 2.79])
t0 = tiledlayout(3,1);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Cropped
cropped_depth = 50;
t_cropped = nexttile(1,[1 1]);
hold on
zind = find_min_val_1d(wcr_300.depth,cropped_depth);
contourf(wcr_300.dist,wcr_300.depth(1:zind),wcr_300.vprime(:,1:zind)',2*length(-1.6:0.1:1.6),'EdgeColor','none');
hold on
[cc,hh] = contour(wcr_300.dist,wcr_300.depth(1:zind), ...
                  smoothdata(wcr_300.vprime(:,1:zind),'movmean',10)',[1 1],'Color','w','LineWidth',0.6,'ShowText','on');
clabel(cc,hh,'FontSize',10,'Color','w','FontName','Helvetica');
hold on
[cc,hh] = contour(wcr_300.dist,wcr_300.depth(1:zind), ...
                  smoothdata(wcr_300.vprime(:,1:zind),'movmean',10)',[-1 -1],'Color','w','LineWidth',0.6,'ShowText','on');
clabel(cc,hh,'FontSize',10,'Color','w','FontName','Helvetica');
xticklabels({});
set(gca,'YDir','reverse','layer','top','FontSize',10,'XAxisLocation','top')
grid on
xlim([-145 145])
xticks([-150:25:150])
yticks([0:10:40])
box off
clim([-1.6 1.6]);

ax = gca;
% Fix the box
yline(ax.YLim(1),'LineWidth',ax.XAxis.LineWidth,'Color',ax.XAxis.Color);
xline(ax.XLim(end),'LineWidth',ax.XAxis.LineWidth,'Color',ax.XAxis.Color);
% Plot the WCR markers
hold on
plot(-130,ax.YLim(1),'s','MarkerSize',7,'MarkerFaceColor','red','MarkerEdgeColor','none')
hold on
plot(130,ax.YLim(1),'^','MarkerSize',7,'MarkerFaceColor','red','MarkerEdgeColor','none')

% Plot the streamer markers

xline(wcr.dist(idx_adcp(1)),'-','LineWidth',0.8,'Color','k','Alpha',0.6)
xline(wcr.dist(idx_adcp(end)),'-','LineWidth',0.8,'Color','k','Alpha',0.6)

hold on
plot([wcr.dist(idx_adcp(1)) wcr.dist(idx_adcp(end))],[ax.YLim(1) ax.YLim(1)], ...
    'color','k','LineWidth',2.5)
hold on
plot(mean([wcr.dist(idx_adcp(1)) wcr.dist(idx_adcp(end))]), ...
    mean([ax.YLim(1) ax.YLim(1)]),'p','MarkerSize',12,'MarkerFaceColor','k','MarkerEdgeColor','w')



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Full
t_full = nexttile(2,[2 1]);

zind = find_min_val_1d(wcr.depth,cropped_depth);
contourf(wcr.dist,wcr.depth(zind:end),((wcr.vprime(:,zind:end)))',2*length(-1.6:0.1:1.6),'EdgeColor','none')

set(gca,'YDir','reverse','layer','top','FontSize',10)
grid on
box off
yline(wcr.depth(zind),'LineWidth',ax.XAxis.LineWidth,'Color',ax.XAxis.Color);
xline(ax.XLim(end),'LineWidth',ax.XAxis.LineWidth,'Color',ax.XAxis.Color);

hold on
[cc,hh] = contour(wcr.dist,wcr.depth,wcr.vprime',[-1 -1],'Color','w','LineWidth',0.6,'ShowText','off');
% clabel(cc,hh,'FontSize',10,'Color','w','FontName','Helvetica');
hold on
[cc,hh] = contour(wcr.dist,wcr.depth,smoothdata2(wcr.vprime,'movmean',2)',[1 1],'Color','w','LineWidth',0.6,'ShowText','off');
% clabel(cc,hh,'FontSize',10,'Color','w','FontName','Helvetica');

grid on

clim([-1.6 1.6]);
colormap(m_colmap('diverging',2*length(-1.6:0.1:1.6)))

xlim([-145 145])
xticks([-150:25:150])
yticks([0:100:800]);

ylim([wcr.depth(zind) 850])
set(gca,'YDir','reverse','FontSize',10,'TickDir','both','XTickLabelRotation',0)
ax = gca; ax.XRuler.TickLabelGapOffset = -5;
grid on

xlabel(t0,'Distance from WCR center [km]','FontSize',13);
ylabel(t0,'Depth [m]','FontSize',13)
t0.TileSpacing = 'none';

% Labels etc
cb_azimuthal = colorbar('FontSize',11,'ticks',[-1.5:0.5:1.5],'fontsize',11);
ylabel(cb_azimuthal,{'u_{\theta}: Azimuthal Velocity [m/s]'},'FontSize',12);
cb_azimuthal.Layout.Tile = 'east';
grid on
exportgraphics(h2,strcat(figname,'.png'),Padding=0,Resolution=300)
%% Plot along-transect velocity
figname = ['wcr' num_ring '_adcp_along'];

h3 = figure(12347); clf;
set(gcf,'Units','inches','Position',[0 0 5.85 2.79])
t0 = tiledlayout(3,1);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Cropped
cropped_depth = 50;
t_cropped = nexttile(1,[1 1]);
hold on
zind = find_min_val_1d(wcr_300.depth,cropped_depth);
contourf(wcr_300.dist,wcr_300.depth(1:zind),wcr_300.uprime(:,1:zind)',8*length(-0.4:0.1:0.4),'EdgeColor','none');
xticklabels({});
set(gca,'YDir','reverse','layer','top','FontSize',10,'XAxisLocation','top')
grid on
xlim([-145 145])
xticks([-150:25:150])
yticks([0:10:40])
box off
clim([-0.4 0.4])

ax = gca;
% Fix the box
yline(ax.YLim(1),'LineWidth',ax.XAxis.LineWidth,'Color',ax.XAxis.Color);
xline(ax.XLim(end),'LineWidth',ax.XAxis.LineWidth,'Color',ax.XAxis.Color);
% Plot the WCR markers
hold on
plot(-130,ax.YLim(1),'s','MarkerSize',7,'MarkerFaceColor','red','MarkerEdgeColor','none')
hold on
plot(130,ax.YLim(1),'^','MarkerSize',7,'MarkerFaceColor','red','MarkerEdgeColor','none')

% Plot the streamer markers
hold on
plot([wcr.dist(idx_adcp(1)) wcr.dist(idx_adcp(end))],[ax.YLim(1) ax.YLim(1)], ...
    'color','k','LineWidth',2.5)
hold on
plot(mean([wcr.dist(idx_adcp(1)) wcr.dist(idx_adcp(end))]), ...
    mean([ax.YLim(1) ax.YLim(1)]),'p','MarkerSize',12,'MarkerFaceColor','k','MarkerEdgeColor','w')
xline(wcr.dist(idx_adcp(1)),'-','LineWidth',0.8,'Color','k','Alpha',0.6)
xline(wcr.dist(idx_adcp(end)),'-','LineWidth',0.8,'Color','k','Alpha',0.6')


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Full
t_full = nexttile(2,[2 1]);

zind = find_min_val_1d(wcr.depth,cropped_depth);
contourf(wcr.dist,wcr.depth(zind:end),((wcr.uprime(:,zind:end)))',8*length(-0.4:0.1:0.4),'EdgeColor','none')

set(gca,'YDir','reverse','layer','top','FontSize',10)
grid on
box off
yline(wcr.depth(zind),'LineWidth',ax.XAxis.LineWidth,'Color',ax.XAxis.Color);
xline(ax.XLim(end),'LineWidth',ax.XAxis.LineWidth,'Color',ax.XAxis.Color);

grid on

clim([-0.4 0.4]);
colormap(m_colmap('diverging',8*length(-0.4:0.1:0.4)))

xlim([-145 145])
xticks([-150:25:150])
yticks([0:100:800]);

ylim([wcr.depth(zind) 850])
set(gca,'YDir','reverse','FontSize',10,'TickDir','both','XTickLabelRotation',0)
ax = gca; ax.XRuler.TickLabelGapOffset = -5;
grid on

xlabel(t0,'Distance from WCR center [km]','FontSize',13);
ylabel(t0,'Depth [m]','FontSize',13)
t0.TileSpacing = 'none';

% Labels etc
cb_along = colorbar('FontSize',11,'ticks',[-0.4:0.2:0.4]);
cb_along.Layout.Tile = 'east';
ylabel(cb_along,{'u_r: Along-transect Velocity [m/s]'},'FontSize',12);
grid on
exportgraphics(h3,strcat(figname,'.png'),Padding=0,Resolution=300)
