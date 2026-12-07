clear; close all; clc
cd('/Users/ywang/Documents/research/adcp_wcr/surface/figures_for_paper')
%% Load data

load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_adt_2023.mat')

[lon_min,lon_max] = deal(-75,-55);
[lat_min,lat_max] = deal(37.5,43);
adt.times_str     = datestr(adt.time,'YYYY-mm-DD');

%% Calculate GS mean path and std
load('/Users/ywang/Documents/research/adcp_wcr/surface/gs_2023.mat');
% data_GS = NaN([length(adt.time),length(adt.lon)]);
% for tind = 1:length(adt.time)
%     [cc,~] = contour(adt.lon,adt.lat,adt.data(:,:,tind)',...
%                          [0.22 0.22],'Color','None');
%     [gs_lon,gs_lat] = get_gs_coords(cc);
%     % gs_lat = gs_lat + 0.25;
% 
%     idxx1 = find_min_val_1d(adt.lon,gs_lon(1));
%     idxx2 = find_min_val_1d(adt.lon,gs_lon(end));
%     idxall = idxx1:1:idxx2;
%     [pt,~,~] = interparc(length(idxall),gs_lon,gs_lat);
%     y = pt(:,2);
%     data_GS(tind,end-length(idxall)+1:end) = y;
% end
% 
% gs_mean = nanmean(data_GS,1);
% gs_std  = nanstd(data_GS,1);
% 
% idx_gs_mean = ~isnan(gs_mean);
% gs_mean = gs_mean(idx_gs_mean);
% gs_std = gs_std(idx_gs_mean);
% xx_fill = [adt.lon(idx_gs_mean)' flipud(adt.lon(idx_gs_mean))' adt.lon(10)];
% yy_fill = [gs_mean-gs_std fliplr(gs_mean+gs_std) gs_mean(1)-gs_std(1)];

%% Load bathy
[bathy_lat,bathy_lon,bathy_depth] = get_bathy('/Users/ywang/Documents/research/bathy_gebco/GEBCO_05_Sep_2023_ab4a297eb6e0/gebco_2023_USNE.nc');
%% Plot of WCR track with time in color scatter

% figure(1); clf(1);
fig = figure('Units','normalized','Position',[0 0 0.9 0.55]);
ax1 = axes;


contourf(bathy_lon,bathy_lat,bathy_depth',[-7000:500:-2500 -2500:250:-1000 -1000:100:0 0 100],'EdgeColor','none')
hold on
contour(bathy_lon,bathy_lat,bathy_depth',[-200 -200],'color','k');
hold on
% plot(isobath.lon_200,isobath.lat_200,'k','LineWidth',0.6)
hold on
fill(xx_fill,yy_fill,'w','linestyle','none','FaceAlpha',0.3)
hold on
plot(adt.lon(idx_gs_mean),gs_mean,'k--','LineWidth',3);
hold on; 




% xline(-65,'--','LineWidth',0.8);
% xline(-70,'--','LineWidth',0.8);
xlabel(ax1,'\circE'); ylabel(ax1,'\circN');
grid on
axis equal
xlim([lon_min lon_max]); ylim([lat_min lat_max]);
hold on
xline(-71,'--','color','k','linewidth',1.2)
hold on
xline(-66,'--','color','k','linewidth',1.2)
set(ax1,'layer','top','FontSize',15)
% clim(ax1,[-])

xticks([-75:2:-55])
view(2)
ax2 = axes;

cd('/Users/ywang/Documents/research/adcp_wcr/surface/trajectories_2023')
filesInDir = dir;
filesInDir(1:2,:) = [];
files = {};
for i = 1:length(filesInDir)
    holder = getfield(filesInDir(i),'name');
    if contains(holder,'.nc')
        k = length(files);
        files{k+1} = char(holder);
    end
end
% possibly paddy: 3,5
for i = 3:length(files)
    filename = string(files(i));
    lon = ncread(filename,'Lon');
    lat = ncread(filename,'Lat');
    time = datetime(ncread(filename,'Date'),'ConvertFrom','datenum');
    idx = find(year(time) == 2023);
   
    hold on
    plot(lon(idx),lat(idx),'color','w','linewidth',1)
    if i == 3
        hold on
        plot(lon(idx),lat(idx),'color','w','linewidth',1.2)
        hold on
        scatter(lon(idx),lat(idx),45,month(time(idx)),'filled','Marker','^')
    else
        hold on
        scatter(lon(idx),lat(idx),45,month(time(idx)),'filled')
    end
end


clim(ax2,[1 12])


% Link
linkaxes([ax1,ax2])
%%Hide the top axes
ax2.Visible = 'off';
ax2.XTick = [];
ax2.YTick = [];

cm1 = flipud(cmocean('deep',64));
colormap(ax1,cm1(1:end,:))
cm2 = flipud(autumn(12));
colormap(ax2,cm2)

% hold on
% cb = colorbar();
% ylabel(cb,'SST_{deseasoned} [\circC]')
grid on
axis equal
xlim([lon_min lon_max]); ylim([lat_min lat_max]);
xlabel('\circE'); ylabel('\circN');
set(gca,'layer','top','FontSize',15)


%%Then add colorbars and get everything lined up
set([ax1,ax2],'Position',[.17 .11 .685 .815]);
cb1 = colorbar(ax1,'Position',[.09 .2 .02 .6], ...
               'ticks',[-6000:1000:0], ...
               'TickLabels',{'6','5','4','3','2','1','0'});
ylabel(cb1,'Depth [km]','FontSize',14);

% for m = 4:9
%     cb2_ticks(m-3) = find(adt.time(len) == datetime(2023,m,01));
% end
cb2 = colorbar(ax2,'Position',[.88 .2 .02 .6], ...
               'ticks',([1:1:12]), ...
               'TickLabels',{'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'},...
               'FontSize',14);
ylabel(cb2,'Month in 2023','FontSize',14);

% saveas(fig,'/Users/ywang/Documents/research/adcp_wcr/surface/figures_for_paper/fig_map_wcr_2023.png');