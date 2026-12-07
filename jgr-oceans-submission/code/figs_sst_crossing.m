% clear; close all; clc;
colors = [[1 0 0];
          [1 1 1];
          [0.3010 0.7450 0.9330]
          ];



cd('/Users/ywang/Documents/research/bathy_gebco/GEBCO_05_Sep_2023_ab4a297eb6e0')
bathyFileName = 'gebco_2023_USNE.nc';
bathy_lat = double(ncread(bathyFileName,'lat'));
bathy_lon = double(ncread(bathyFileName,'lon'));
bathy_depth = double(ncread(bathyFileName,'elevation'));
%%
cd('/Users/ywang/Documents/research/adcp_wcr/surface/figures_for_paper')
% cd('/Users/ywang/Documents/research/adcp_wcr')
% cd('/Users/ywang/Documents/research/2023_finesst/figures/fig2')
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_sst.mat')
load('/Users/ywang/Documents/research/adcp_wcr/files_raw/ar72a_os38nb_edt_dt.mat');
load('/Users/ywang/Documents/research/adcp_wcr/sst/wcr_0407.mat');
load('/Users/ywang/Documents/research/adcp_wcr/wcr01_38/wcr01_38.mat')
load('/Users/ywang/Documents/research/adcp_wcr/sst/wcr_0416.mat');
load('/Users/ywang/Documents/research/adcp_wcr/wcr02_38/wcr02_38.mat')
load('/Users/ywang/Documents/research/adcp_wcr/ssh/ssh_0407.mat')
load('/Users/ywang/Documents/research/adcp_wcr/ssh/ssh_0417.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_adt.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_ellipse.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/sst_l3_products/leo/sst_leo.mat')
lon = txy(:,2);
lat = txy(:,3);
% [lon_min,lon_max] = deal(floor(min(lon))-0.3,round(max(lon))+0.5);
[lon_min,lon_max] = deal(-70,round(max(lon))+0.5);
[lat_min,lat_max] = deal(floor(min(lat))-0.3,round(max(lat))+0.3);

% h = figure('Units','normalized','Position',[0 0 0.8 0.8]);
% h = figure();

%% WCR01
% tiledlayout(1,2)
% 
% nexttile
% close all;
h = figure;
i = 1;
data = wcr_0407; wcr = wcr01;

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

p = m_pcolor(sst.lon,sst.lat,sst.data(:,:,find(sst.time==datetime(2023,04,07)))');
p.FaceAlpha = 1;
hold on
p2 = m_pcolor(sst_leo.lon,sst_leo.lat,sst_leo.data(:,:,find(sst_leo.time==datetime(2023,04,07)))');
% m_pcolor(data.lon,data.lat,data.sst'); 
cmocean('thermal')
hold on;
[C,hh] = m_contour(bathy_lon, ...
         bathy_lat, ...
         bathy_depth',...
         -[10 50 100 200 300 500 1000 2000 3000 4000 5000], ...
         'LineWidth',0.5,...
         'ShowText','off','LineWidth',0.5,'Color',[0.7 0.7 0.7]...
         );

hold on;
% cruisetrack1 = m_plot(cruise.lon(idx1),cruise.lat(idx1),'.','MarkerSize',5,'Color','r','LineWidth',1.2);
% hold on;
% cruisetrack2 = m_plot(cruise.lon(idx2),cruise.lat(idx2),'.','Color','b','LineWidth',1.2);
% xlabel('Longitude [\circ]')
% ylabel('Latitude [\circ]')
set(gca,'FontSize',12)
%         m_gshhs_h('patch',[0.7 0.7 0.7],'edgecolor','none');
% m_gshhs_h('save','map');
hold on
[C,hh] = m_contour(bathy_lon, ...
         bathy_lat, ...
         abs(bathy_depth)',...
         [200 200],...
         'LineWidth',0.8,...
         'ShowText','on','LineWidth',0.9,'Color','k'...
         );
clabel(C,hh,'FontSize',12,'Color','k',...
   'FontName','Arial', ...
   'LabelSpacing',1000);

m_usercoast('usne','patch',[0.8 0.8 0.8],'edgecolor','none');
m_grid('linestyle','none','box','on','tickdir','out','fontsize',13);

clim([5 25]);
k = colorbar('ticks',[5:5:25],'FontSize',13,'Location','eastoutside','AxisLocation','out');
k.Label.String = 'SST [\circC]';
k.Label.FontSize = 15;
% k.Label.Rotation = 90;
k.Label.HorizontalAlignment = 'center';
k.Label.VerticalAlignment = 'top';

hold on
tind = find(adt.time==datetime(2023,04,07));
[new_ver_line,new_horz_line,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(tind),wcr_ellipse.lon(tind),wcr_ellipse.lat(tind),wcr_ellipse.a(tind),wcr_ellipse.b(tind));
hold on
m_plot(rotated_ellipse(1,:),rotated_ellipse(2,:),'k--','linewidth',1.2);
hold on;
% tind_0407 = find(adt.time == datetime(2023,4,7));
% [C_ssh,hh_ssh] = m_contour(adt.lon, ...
%          adt.lat, ...
%          100*adt.data(:,:,tind_0407)',...
%          [25 25],...
%          'LineStyle','--',...
%          'LineWidth',0.8,...
%          'ShowText','on','LineWidth',0.9,'Color','w',...
%          "LabelFormat","%0.1f cm"...
%          );
% clabel(C_ssh,hh_ssh,'FontSize',10,'Color','w',...
%    'FontName','Arial', ...
%    'LabelSpacing',230);

% Add vectors
depths = [0 500 1000];
zit = 1;
vels = [];
for z = depths
    zidx = find(abs(depth - z) == min(abs(depth - z)));
    hold on;
    vels = [vels m_vec(1,wcr.lon,wcr.lat, ...
            wcr.u(:,zidx),wcr.v(:,zidx), ...
            colors(zit,:),'shaftwidth',0.05,'headlength',3)];
    vels_names(zit) = strcat('~',string(round(depth(zidx))),'m');
    zit = zit + 1;
end
    
m_vec(1,-70+0.3,38-0.05,1,0, 'k','shaftwidth',1);
hold on;
m_text(-70+1.56+0.3,38-0.03,'1 m/s','FontSize',15,'Color','k','FontWeight','normal')
hold on;
m_text(-70+0.3,38+0.1,'Scale:','FontSize',15,'Color','k','FontWeight','normal')

hold on;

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

% cbarrow
% saveas(h,'wcr_crossing_0407','png');
% saveas(h,'wcr_crossing_0407_with_ellipse','png');
%% WCR02
% tiledlayout(1,2)
% 
% nexttile
% close all;
h = figure;
i = 1;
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
p.FaceAlpha = 0.9;
hold on
p2 = m_pcolor(sst_leo.lon,sst_leo.lat,sst_leo.data(:,:,find(sst_leo.time==datetime(2023,04,17)))');
cmocean('thermal')
hold on;
[C,hh] = m_contour(bathy_lon, ...
         bathy_lat, ...
         bathy_depth',...
         -[10 50 100 200 300 500 1000 2000 3000 4000 5000], ...
         'LineWidth',0.5,...
         'ShowText','off','LineWidth',0.5,'Color',[0.7 0.7 0.7]...
         );
% clabel(C,hh,'FontSize',8,'Color',[0.6 0.6 0.6],...
%        'FontName','Arial', ...
%        'LabelSpacing',1500);

hold on
tind = find(adt.time==datetime(2023,04,17));
[new_ver_line,new_horz_line,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(tind),wcr_ellipse.lon(tind),wcr_ellipse.lat(tind),wcr_ellipse.a(tind),wcr_ellipse.b(tind));
hold on
m_plot(rotated_ellipse(1,:),rotated_ellipse(2,:),'w--','linewidth',1.2);
hold on;

[C,hh] = m_contour(bathy_lon, ...
         bathy_lat, ...
         abs(bathy_depth)',...
         [200 200],...
         'LineWidth',0.8,...
         'ShowText','on','LineWidth',0.9,'Color','w'...
         );
clabel(C,hh,'FontSize',12,'Color','w',...
   'FontName','Arial', ...
   'LabelSpacing',1000);


hold on;
% cruisetrack1 = m_plot(cruise.lon(idx1),cruise.lat(idx1),'.','MarkerSize',5,'Color','r','LineWidth',1.2);
% hold on;
% cruisetrack2 = m_plot(cruise.lon(idx2),cruise.lat(idx2),'.','Color','b','LineWidth',1.2);
% xlabel('Longitude [\circ]')
% ylabel('Latitude [\circ]')
set(gca,'FontSize',12)
%         m_gshhs_h('patch',[0.7 0.7 0.7],'edgecolor','none');
% m_gshhs_h('save','map');
m_usercoast('usne','patch',[0.8 0.8 0.8],'edgecolor','none');
m_grid('linestyle','none','box','on','tickdir','out','fontsize',13);

clim([5 25]);
k = colorbar('ticks',[5:5:25],'FontSize',13,'Location','eastoutside','AxisLocation','out');
k.Label.String = 'SST [\circC]';
k.Label.FontSize = 15;
% k.Label.Rotation = 90;
k.Label.HorizontalAlignment = 'center';
k.Label.VerticalAlignment = 'top';



% hold on
% tind = find(adt.time==datetime(2023,04,17));
% [new_ver_line,new_horz_line,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(tind),wcr_ellipse.lon(tind),wcr_ellipse.lat(tind),wcr_ellipse.a(tind),wcr_ellipse.b(tind));
% hold on
% m_plot(rotated_ellipse(1,:),rotated_ellipse(2,:),'k');


% Add vectors
depths = [0 500 1000];
zit = 1;
vels = [];
for z = depths
    zidx = find(abs(depth - z) == min(abs(depth - z)));
    hold on;
    vels = [vels m_vec(1,wcr.lon,wcr.lat, ...
            wcr.u(:,zidx),wcr.v(:,zidx), ...
            colors(zit,:),'shaftwidth',0.05,'headlength',3)];
    vels_names(zit) = strcat('~',string(round(depth(zidx))),'m');
    zit = zit + 1;
end
    
m_vec(1,-70+0.3,38-0.05,1,0, 'k','shaftwidth',1);
hold on;
m_text(-70+1.56+0.3,38-0.03,'1 m/s','FontSize',15,'Color','k','FontWeight','normal')
hold on;
m_text(-70+0.3,38+0.1,'Scale:','FontSize',15,'Color','k','FontWeight','normal')

hold on;

% Legend
aa =  m_quiver(0,0,1,1,'off', ...
    'Color',colors(1,:), 'LineWidth',1);
ab =  m_quiver(0,0,1,1,'off', ...
    'Color',colors(2,:), 'LineWidth',1);
ac =  m_quiver(0,0,1,1,'off', ...
    'Color',colors(3,:), 'LineWidth',1);
lgd = legend([aa ab ac], vels_names, ...
    'location','northeast', ...
'orientation','vertical','FontSize',15,'box','on');
lgd.Title.String = {'Approx. Depth (m)'};
lgd.Title.FontSize = 15;
lgd.NumColumns = 1;
lgd.BoxFace.get;
set(lgd.BoxFace, 'ColorType','truecoloralpha', ...
    'ColorData',uint8(255*[1;1;1;.7]));

cbarrow
saveas(h,'wcr_crossing_0417','png');
% saveas(h,'wcr_crossing_0417_with_ellipse','png');
