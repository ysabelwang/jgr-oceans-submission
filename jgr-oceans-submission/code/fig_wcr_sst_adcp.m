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

[bathy_lat,bathy_lon,bathy_depth] = get_bathy('/Users/ywang/Documents/research/bathy_gebco/GEBCO_28_Oct_2025_aee2a89251bf/gebco_2025_n52.0_s30.0_w-80.0_e-50.0.nc');
wcr01_rg.vprime = wcr01_rg.vprime';
wcr02_rg.vprime = wcr02_rg.vprime';
wcr01_rg.uprime = wcr01_rg.uprime';
wcr02_rg.uprime = wcr02_rg.uprime';


[lon_min,lon_max] = deal(-70,-63);
[lat_min,lat_max] = deal(37.8,41.5);
figname = 'fig_interaction_cyclone_adcp_sst';
%%
close all
h = figure(12345); clf
t0 = tiledlayout(3,4);
t_sst       = tiledlayout(t0,1,4); t_sst.Layout.Tile = 1; t_sst.Layout.TileSpan = [1 4];
t_azimuthal = tiledlayout(t0,1,4); t_azimuthal.Layout.Tile = 5; t_azimuthal.Layout.TileSpan = [1 4];
t_along     = tiledlayout(t0,1,4); t_along.Layout.Tile = 9; t_along.Layout.TileSpan = [1 4];
% WCR01
t_sst_wcr1 = nexttile(t_sst,1,[1 2]);


% % Find the indices in the SST file
% idx = zeros(2,2);
% x = abs(data.lon - lon_min); x = find(x == min(x));
% idx(1,1) = x(1);
% x = abs(data.lon - lon_max); x = find(x == min(x));
% idx(1,2) = x(end);
% y = abs(data.lat - lat_min); y = find(y == min(y));
% idx(2,1) = y(1);
% y = abs(data.lat - lat_max);   y = find(y == min(y));
% idx(2,2) = y(end);

% %%% Assign the cropped SST lat, lon, SST to "data"
% data.lon = data.lon(idx(1,1):idx(1,2));
% data.lat = data.lat(idx(2,1):idx(2,2));
% data.sst = data.sst(idx(1,1):idx(1,2),idx(2,1):idx(2,2));

m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);

p = m_pcolor(sst.lon,sst.lat,sst.data(:,:,find(sst.time==datetime(2023,04,07)))');
p.FaceAlpha = 0.9;
hold on
m_pcolor(sst_leo.lon,sst_leo.lat,sst_leo.data(:,:,find(sst_leo.time==datetime(2023,04,07)))','EdgeColor','none');
cmocean('thermal')
hold on;
idx_cruise_1 = find_min_val_1d(wcr01.dist,-130);
idx_cruise_2 = find_min_val_1d(wcr01.dist,130);
cruisetrack1 = m_plot([wcr01.lon(idx_cruise_1) wcr01.lon(idx_cruise_2)],[wcr01.lat(idx_cruise_1) wcr01.lat(idx_cruise_2)],'Color','r','LineWidth',1.2);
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
hold on;

hold on;
% k = colorbar('ticks',[5:5:25],'FontSize',11,'Location','eastoutside','AxisLocation','out');
% k.Label.String = 'SST [\circC]';
% k.Label.FontSize = 12;
% % k.Label.Rotation = 90;
% k.Label.HorizontalAlignment = 'center';
% k.Label.VerticalAlignment = 'top';

title('T1 (April 7-8)','FontSize',15,'FontWeight','normal')
% WCR02

t_sst_wcr2 = nexttile(t_sst,3,[1 2]);

data = wcr_0416; wcr = wcr02;

% Find the indices in the SST file
idx = zeros(2,2);
x = abs(data.lon - lon_min); x = find(x == min(x));
idx(1,1) = x(1);
x = abs(data.lon - lon_max); x = find(x == min(x));
idx(1,2) = x(end);
y = abs(data.lat - lat_min); y = find(y == min(y));
idx(2,1) = y(1);
y = abs(data.lat - lat_max);   y = find(y == min(y));
idx(2,2) = y(end);

%%% Assign the cropped SST lat, lon, SST to "data"
data.lon = data.lon(idx(1,1):idx(1,2));
data.lat = data.lat(idx(2,1):idx(2,2));
data.sst = data.sst(idx(1,1):idx(1,2),idx(2,1):idx(2,2));

m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);


p = m_pcolor(sst.lon,sst.lat,sst.data(:,:,find(sst.time==datetime(2023,04,17)))');
p.FaceAlpha = 0.95;
hold on
p2 = m_pcolor(sst_leo.lon,sst_leo.lat,sst_leo.data(:,:,find(sst_leo.time==datetime(2023,04,17)))');
cmocean('thermal')

hold on
tind = find(adt.time==datetime(2023,04,17));
[new_ver_line,new_horz_line,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(tind),wcr_ellipse.lon(tind),wcr_ellipse.lat(tind),wcr_ellipse.a(tind),wcr_ellipse.b(tind));
hold on
m_plot(rotated_ellipse(1,:),rotated_ellipse(2,:),'k--','linewidth',1.2);
hold on;

copyobj(hh,t_sst_wcr2);
hold on;
idx_cruise_1 = find_min_val_1d(wcr02.dist,-130);
idx_cruise_2 = find_min_val_1d(wcr02.dist,130);
cruisetrack2 = m_plot([wcr02.lon(idx_cruise_1) wcr02.lon(idx_cruise_2)],[wcr02.lat(idx_cruise_1) wcr02.lat(idx_cruise_2)],'Color','r','LineWidth',1.2);
hold on
m_plot(wcr02.lon(idx_cruise_1),wcr02.lat(idx_cruise_1),'s','MarkerSize',8,'MarkerFaceColor','r','MarkerEdgeColor','w','LineWidth',0.5);
hold on
m_plot(wcr02.lon(idx_cruise_2),wcr02.lat(idx_cruise_2),'^','MarkerSize',8,'MarkerFaceColor','r','MarkerEdgeColor','w','LineWidth',0.5);


hold on;
set(gca,'FontSize',12)
m_usercoast('usne','patch',[0.8 0.8 0.8],'edgecolor','none');
m_grid('linestyle','--','linewidth',0.1,'box','on','xtick',-69:2:-63,'ytick',38:1:42,'tickdir','out','fontsize',10);
clim([2 25]);


% % Add vectors
% depths = [0 500 1000];
% zit = 1;
% vels = [];
% for z = depths
%     zidx = find(abs(depth - z) == min(abs(depth - z)));
%     hold on;
%     vels = [vels m_vec(1,wcr.lon,wcr.lat, ...
%             wcr.u(:,zidx),wcr.v(:,zidx), ...
%             colors(zit,:),'shaftwidth',0.05,'headlength',3)];
%     vels_names(zit) = strcat('~',string(round(depth(zidx))),'m');
%     zit = zit + 1;
% end
% 
% m_vec(1,-70+0.3,38-0.05,1,0, 'k','shaftwidth',1);
% hold on;
% m_text(-70+1.56+0.3,38-0.03,'1 m/s','FontSize',15,'Color','k','FontWeight','normal')
% hold on;
% m_text(-70+0.3,38+0.1,'Scale:','FontSize',15,'Color','k','FontWeight','normal')

% hold on;
% 
% % Legend
% aa =  m_quiver(0,0,1,1,'off', ...
%     'Color',colors(1,:), 'LineWidth',1);
% ab =  m_quiver(0,0,1,1,'off', ...
%     'Color',colors(2,:), 'LineWidth',1);
% ac =  m_quiver(0,0,1,1,'off', ...
%     'Color',colors(3,:), 'LineWidth',1);
% lgd = legend([aa ab ac], vels_names, ...
%     'location','northeast', ...
% 'orientation','vertical','FontSize',15,'box','on');
% lgd.Title.String = {'Approx. Depth (m)'};
% lgd.Title.FontSize = 15;
% lgd.NumColumns = 1;
% lgd.BoxFace.get;
% set(lgd.BoxFace, 'ColorType','truecoloralpha', ...
%     'ColorData',uint8(255*[1;1;1;.7]));

k = colorbar('ticks',[5:5:25],'FontSize',11,'AxisLocation','out');
k.Label.String = 'SST [\circC]';
k.Label.FontSize = 12;
% k.Label.Rotation = 90;
k.Layout.Tile = 'east';
k.Label.HorizontalAlignment = 'center';
k.Label.VerticalAlignment = 'top';

title('T2 (April 17)','FontSize',15,'FontWeight','normal')
%
t_wcr1_azimuthal = nexttile(t_azimuthal,1,[1 2]);
wcr = wcr01_rg;

contourf(wcr.dist,wcr.depth(1:57),((wcr.vprime(:,1:57)))',2*length(-1.5:0.1:1.5),'EdgeColor','none')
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