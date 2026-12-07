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
figname = 'fig_interaction_cyclone_adcp_sst';
%%
wcr_underway = wcr01_300_underway;
wcr = wcr01_300;
salt_min = 34;
idx = intersect(find_min_val_1d(wcr_underway.dist,wcr.dist(wcr.streamer_idx(1))):find_min_val_1d(wcr_underway.dist,wcr.dist(wcr.streamer_idx(end))), ...
                find(wcr_underway.sbe45s <= salt_min));
idx_adcp = find_min_val_1d(wcr.dist,wcr_underway.dist(idx(1))):find_min_val_1d(wcr.dist,wcr_underway.dist(idx(end)));


% close all
h = figure(12345); clf
set(gcf,'Units','inches','Position',[0 0 7 4])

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
p = m_pcolor(sst.lon,sst.lat,sst.data(:,:,find(sst.time==datetime(2023,04,07)))');
p.FaceAlpha = 0.9;
hold on
m_pcolor(sst_leo.lon,sst_leo.lat,sst_leo.data(:,:,find(sst_leo.time==datetime(2023,04,07)))','EdgeColor','none');
cmocean('thermal')
hold on;
idx_cruise_1 = find_min_val_1d(wcr01.dist,-130);
idx_cruise_2 = find_min_val_1d(wcr01.dist,130);
cruisetrack1 = m_plot([wcr01.lon(idx_cruise_1) wcr01.lon(idx_cruise_2)],[wcr01.lat(idx_cruise_1) wcr01.lat(idx_cruise_2)], ...
    'Color','r','LineWidth',1.2);
hold on
m_plot(wcr01.lon(idx_cruise_1),wcr01.lat(idx_cruise_1),'s','MarkerSize',8,'MarkerFaceColor','r','MarkerEdgeColor','w','LineWidth',0.5)
hold on
m_plot(wcr01.lon(idx_cruise_2),wcr01.lat(idx_cruise_2),'^','MarkerSize',8,'MarkerFaceColor','r','MarkerEdgeColor','w','LineWidth',0.5)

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
tind = find(adt.time==datetime(2023,04,07));
[~,~,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(tind),wcr_ellipse.lon(tind),wcr_ellipse.lat(tind),wcr_ellipse.a(tind),wcr_ellipse.b(tind));
hold on
m_plot(rotated_ellipse(1,:),rotated_ellipse(2,:),'k--','linewidth',1.2);

% Plot streamer markers
hold on;
m_plot(mean([wcr.lon(idx_adcp(1)) wcr.lon(idx_adcp(end))]),...
       mean([wcr.lat(idx_adcp(1)) wcr.lat(idx_adcp(end))]), ...
       'p','MarkerFaceColor','k','MarkerEdgeColor','w','MarkerSize',8);



hold on;

title('T1 (April 7-8)','FontSize',15,'FontWeight','normal')

k = colorbar('ticks',[5:5:25],'FontSize',11,'AxisLocation','out');
k.Label.String = 'SST [\circC]';
k.Label.FontSize = 12;
% k.Label.Rotation = 90;
k.Layout.Tile = 'east';
k.Label.HorizontalAlignment = 'center';
k.Label.VerticalAlignment = 'top';

%% Salinity
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
t_wcr1_salt = nexttile(t_sfc,1,[1 2]); cla

zmax = find_min_val_1d(wcr.depth,50);
streamer_vel = nanmean(nanmean(wcr.vprime(idx_adcp,zmax)));
RGB = orderedcolors("gem");
% xline(0,'-','Color',[0.2 0.2 0.2],'LineWidth',0.5)
hold on
yline(salt_min,'--')
plot(wcr_underway.dist,wcr_underway.sbe45s,'LineWidth',0.8,'Color',RGB(1,:))
ylim([31.5 37])
xticklabels({''})
xlim([-145 145])
xticks([-150:25:150])
ylabel('Salinity')
ax = gca;
ax.FontSize = 10;
ax.XAxis.TickDirection = 'both';
box on
ax.XAxisLocation = 'bottom';
grid on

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

%% Temperature
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
t_wcr1_temp = nexttile(t_sfc,3,[1 2]); cla
idx = intersect(find_min_val_1d(wcr_underway.dist,wcr.dist(wcr.streamer_idx(1))):find_min_val_1d(wcr_underway.dist,wcr.dist(wcr.streamer_idx(end))), ...
                find(wcr_underway.sbe45s <= salt_min));
hold on;
scatter(wcr_underway.dist(idx),wcr_underway.sbe45s(idx),10,'filled')
idx_adcp = find_min_val_1d(wcr.dist,wcr_underway.dist(idx(1))):find_min_val_1d(wcr.dist,wcr_underway.dist(idx(end)));

zmax = find_min_val_1d(wcr.depth,50);
streamer_vel = nanmean(nanmean(wcr.vprime(idx_adcp,zmax)));
RGB = orderedcolors("gem");
% xline(0,'-','Color',[0.2 0.2 0.2],'LineWidth',0.5)
hold on
hold on
plot(wcr_underway.dist,wcr_underway.sbe45t,'LineWidth',0.8,'Color',RGB(1,:))
% hold on;
% scatter(wcr_underway.dist(idx),wcr_underway.sbe45t(idx),2,'filled','MarkerFaceColor',RGB(1,:))
xline(wcr.dist(idx_adcp(1)),'-','LineWidth',2,'Color','red','Alpha',0.6)
xline(wcr.dist(idx_adcp(end)),'-','LineWidth',2,'Color','red','Alpha',0.6)
ylim([6 22])
xlim([-145 145])
xticks([-150:25:150])
ylabel('Temp [\circC]')
set(gca,'FontSize',10)
grid on
ax = gca; box on;

hold on
plot(-130,ax.YLim(end),'s','MarkerSize',7,'MarkerFaceColor','red','MarkerEdgeColor','none')
hold on
plot(130,ax.YLim(end),'^','MarkerSize',7,'MarkerFaceColor','red','MarkerEdgeColor','none')


t_sfc.TileSpacing = 'compact';
xlabel(t_sfc,'Distance from WCR center [km]');
%% Azimuthal vel

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Cropped
cropped_depth = 50;
t_wcr1_azimuthal_cropped = nexttile(t_azimuthal,1,[1 1]);
hold on
zind = find_min_val_1d(wcr_300.depth,cropped_depth);
contourf(wcr_300.dist,wcr_300.depth(1:zind),wcr_300.vprime(:,1:zind)',[-1.5:0.1:1.5],'EdgeColor','none');
xticklabels({});
set(gca,'YDir','reverse','layer','top','FontSize',10,'XAxisLocation','top')
grid on

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Full
t_wcr1_azimuthal_full = nexttile(t_azimuthal,2,[2 1]);

zind = find_min_val_1d(wcr.depth,cropped_depth);
hold on
contourf(wcr.dist,wcr.depth(zind:end),((wcr.vprime(:,zind:end)))',[-1.5:0.1:1.5],'EdgeColor','none')

set(gca,'YDir','reverse','layer','top','FontSize',10)
grid on

t_azimuthal.TileSpacing = 'none';

ylabel('Depth [m]')
xlabel('Azimuthal Velocity [m/s]')
grid on
set(gca,'YDir','reverse','FontSize',10)


%%
hold on
plot(-130,0,'s','MarkerSize',10,'MarkerFaceColor','red','MarkerEdgeColor','none')
hold on
plot(130,0,'^','MarkerSize',10,'MarkerFaceColor','red','MarkerEdgeColor','none')
clim([-1.5 1.5]);
colormap(t_wcr1_azimuthal,m_colmap('diverging',2*length(-1.5:0.1:1.5)))

xlim([-140 140])
xticks([-120:20:120])
xticklabels({'-120','','-80','','-40','','0','','40','','80','','120'})
% xticklabels({});
yticks([0:100:800]);
ylabel('Depth [m]','FontSize',13)
ylim([0 850])
set(gca,'YDir','reverse','FontSize',11,'TickDir','both','XTickLabelRotation',0)
ax = gca; ax.XRuler.TickLabelGapOffset = -5;
grid on

% title('T1 (April 7-8)','FontSize',15,'FontWeight','normal')

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Azimuthal velocity T2
t_wcr2_azimuthal = nexttile(t_azimuthal,3,[1 2]);
wcr = wcr02_rg;
contourf(wcr.dist,wcr.depth(1:57),((wcr.vprime(:,1:57)))',2*length(-1.5:0.1:1.5),'EdgeColor','none')
hold on
plot(-130,0,'s','MarkerSize',10,'MarkerFaceColor','red','MarkerEdgeColor','none')
hold on
plot(130,0,'^','MarkerSize',10,'MarkerFaceColor','red','MarkerEdgeColor','none')

clim([-1.5 1.5]);
colormap(t_wcr2_azimuthal,m_colmap('diverging',2*length(-1.5:0.1:1.5)))

xlim([-140 140])
xticks([-120:20:120])
xticklabels({'-120','','-80','','-40','','0','','40','','80','','120'})
% xticklabels({});
yticks([0:100:800]);
yticklabels({});
ylim([0 850])
set(gca,'YDir','reverse','FontSize',11,'TickDir','both','XTickLabelRotation',0)
grid on
ax = gca; ax.XRuler.TickLabelGapOffset = -5;

% Labels etc
% xlabel([t_azimuthal],'Distance from WCR Center [km]','FontSize',13)
% ylabel('Depth [m]','FontSize',13)
cb_azimuthal = colorbar('FontSize',11,'ticks',[-1.5:0.5:1.5],'fontsize',11);
ylabel(cb_azimuthal,{'u_{\theta}: Azimuthal','Velocity [m/s]'},'FontSize',12);
cb_azimuthal.Layout.Tile = 'east';
grid on



%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Along-transect velocity T1
t_wcr1_along = nexttile(t_along,1,[1 2]);
wcr = wcr01_rg;
contourf(wcr.dist,wcr.depth(1:57),((wcr.uprime(:,1:57)))',8*length(-0.4:0.1:0.4),'EdgeColor','none')
hold on
plot(-130,0,'s','MarkerSize',10,'MarkerFaceColor','red','MarkerEdgeColor','none')
hold on
plot(130,0,'^','MarkerSize',10,'MarkerFaceColor','red','MarkerEdgeColor','none')


clim([-0.4 0.4]);
colormap(t_wcr1_along,m_colmap('diverging',8*length(-0.4:0.1:0.4)))
xlim([-140 140])
xticks([-120:20:120])
xticklabels({'-120','','-80','','-40','','0','','40','','80','','120'})
ax = gca; ax.XRuler.TickLabelGapOffset = -5;

yticks([0:100:800]);
ylabel('Depth [m]','FontSize',13)
ylim([0 850])
set(gca,'YDir','reverse','FontSize',11,'TickDir','both','XTickLabelRotation',0)
grid on

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Along-transect velocity T2
t_wcr2_along = nexttile(t_along,3,[1 2]);

wcr = wcr02_rg;
contourf(wcr.dist,wcr.depth(1:57),((wcr.uprime(:,1:57)))',8*length(-0.4:0.1:0.4),'EdgeColor','none')
hold on
plot(-130,0,'s','MarkerSize',10,'MarkerFaceColor','red','MarkerEdgeColor','none')
hold on
plot(130,0,'^','MarkerSize',10,'MarkerFaceColor','red','MarkerEdgeColor','none')

clim([-0.4 0.4]);
colormap(t_wcr2_along,m_colmap('diverging',8*length(-0.4:0.1:0.4)))
xlim([-140 140])
xticks([-120:20:120])
xticklabels({'-120','','-80','','-40','','0','','40','','80','','120'})
yticks([0:100:800]);
yticklabels({});
ylim([0 850])
set(gca,'YDir','reverse','FontSize',11,'TickDir','both','XTickLabelRotation',0)
grid on

% Labels etc
xlabel(t0,'Distance from WCR Center [km]','FontSize',13)
ax = gca; ax.XRuler.TickLabelGapOffset = -5;
% ylabel('Depth [m]','FontSize',13)
cb_along = colorbar('FontSize',11,'ticks',[-0.4:0.2:0.2],'TickLabels',{'-40','-20','0','20','40'});
cb_along.Layout.Tile = 'east';
ylabel(cb_along,{'u_r: Along-transect','Velocity [m/s]'},'FontSize',12);
grid on


t0.TileSpacing = 'compact'; t0.Padding = 'none';
t_azimuthal.TileSpacing = 'compact';
t_along.TileSpacing = 'compact';
% set(gcf, 'Units', 'inches', 'Position', [0 0 9 4.5]);
set(gcf,'Units','inches','Position',[0 0 9 6]);
exportgraphics(h,strcat(figname,'.png'), ...
    Padding=0,Resolution=300)

%% Find max vel
load('/Users/ywang/Documents/research/reverse_geostrophy/wcr01_rg.mat')
load('/Users/ywang/Documents/research/reverse_geostrophy/wcr02_rg.mat')
clc
wcr = wcr01_rg; % change
z = repmat(wcr.depth',[1,length(wcr.vprime)]);

idx = find(wcr.dist == 0);
z_idx = find_min_val_1d(wcr.depth,100);
max_vel = max(max((wcr.vprime(z_idx,wcr.bnds_idx(1):idx)))); %onshore side for WCR01
disp(['During T1: ',num2str(max_vel),' at ',num2str(z(find(wcr.vprime == max_vel))), 'm'])
max_vel = min(min((wcr.vprime(z_idx,idx:wcr.bnds_idx(end)))));
disp(['During T1: ',num2str(max_vel),' at ',num2str(z(find(wcr.vprime == max_vel))), 'm'])

wcr = wcr02_rg; % change
z = repmat(wcr.depth',[1,length(wcr.vprime)]);

idx = find(wcr.dist == 0);
z_idx = find_min_val_1d(wcr.depth,100);
max_vel = min(min((wcr.vprime(z_idx,wcr.bnds_idx(1):idx)))); %onshore side for WCR01
disp(['During T2: ',num2str(max_vel),' at ',num2str(z(find(wcr.vprime == max_vel))), 'm'])
max_vel = max(max((wcr.vprime(z_idx,idx:wcr.bnds_idx(end)))));
disp(['During T2: ',num2str(max_vel),' at ',num2str(z(find(wcr.vprime == max_vel))), 'm'])


% z_idx = find_min_val_1d(wcr.depth,400);
% mean1 = mean(wcr.vprime(1:z_idx,wcr.bnds_idx(1):idx),1); mean(mean1)
% mean2 = mean(wcr.vprime(1:z_idx,idx:wcr.bnds_idx(3)),1); mean(mean2)
% figure(3532); clf
% plot(wcr.dist(wcr.bnds_idx(1):idx),mean1,'k')
% hold on
% plot(wcr.dist(idx:wcr.bnds_idx(3)),mean2,'k')
% 
% hold on
% wcr = wcr02_rg;
% z_idx = find_min_val_1d(wcr.depth,300);
% mean1 = mean(wcr.vprime(1:z_idx,wcr.bnds_idx(1):wcr.bnds_idx(2)),1); mean(mean1)
% mean2 = mean(wcr.vprime(1:z_idx,wcr.bnds_idx(2):wcr.bnds_idx(3)),1); mean(mean2)
% plot(wcr.dist(wcr.bnds_idx(1):idx),mean1,'r')
% hold on
% plot(wcr.dist(idx:wcr.bnds_idx(3)),mean2,'r')