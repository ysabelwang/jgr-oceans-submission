% clear; close all; clc;
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_geostrophy_minorax.mat');
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_geostrophy_majorax.mat');
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_ellipse.mat');
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_coords.mat');
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_sst.mat');
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_adt.mat');
load('/Users/ywang/Documents/research/adcp_wcr/surface/isobath.mat');

ind_start = 44;
ind_end   = 217;
[lon_min,lon_max] = deal(-74,sst.lon(end));
[lat_min,lat_max] = deal(37.5,41);
sst.times_str     = datestr(sst.time,'YYYY-mm-DD');

%% Calculate GS mean path and std
data_GS = NaN([length(adt.time),length(adt.lon)]);
for tind = 44:217
    [cc,~] = contour(adt.lon,adt.lat,adt.data(:,:,tind)',...
                         [0.22 0.22],'Color','None');
    [gs_lon,gs_lat] = get_gs_coords(cc);
    % gs_lat = gs_lat + 0.25;
    
    idxx1 = find_min_val_1d(adt.lon,gs_lon(1));
    idxx2 = find_min_val_1d(adt.lon,gs_lon(end));
    idxall = idxx1:1:idxx2;
    [pt,~,~] = interparc(length(idxall),gs_lon,gs_lat);
    y = pt(:,2);
    data_GS(tind,end-length(idxall)+1:end) = y;
end

gs_mean = nanmean(data_GS,1);
gs_std  = nanstd(data_GS,1);

idx_gs_mean = ~isnan(gs_mean);
gs_mean = gs_mean(idx_gs_mean);
gs_std = gs_std(idx_gs_mean);
xx_fill = [adt.lon(idx_gs_mean)' flipud(adt.lon(idx_gs_mean))' adt.lon(10)];
yy_fill = [gs_mean-gs_std fliplr(gs_mean+gs_std) gs_mean(1)-gs_std(1)];
%%
% %% Eccentricity
% wcr_ellipse.ecc = NaN(size(wcr_ellipse.lon));
% for tind = 44:217
%     [a,b] = deal(wcr_ellipse.a(tind),wcr_ellipse.b(tind));
%     if a>b
%         wcr_ellipse.ecc(tind) = sqrt(1 - ((b^2)/(a^2)));
%     else
%         wcr_ellipse.ecc(tind) = sqrt(1 - ((a^2)/(b^2)));
%     end
% end


%% Load bathy
[bathy_lat,bathy_lon,bathy_depth] = get_bathy('/Users/ywang/Documents/research/bathy_gebco/GEBCO_05_Sep_2023_ab4a297eb6e0/gebco_2023_USNE.nc');
[idx_lon_min,~] = find_min_val_1d(bathy_lon,min(sst.lon));
[idx_lon_max,~] = find_min_val_1d(bathy_lon,max(sst.lon));
[idx_lat_min,~] = find_min_val_1d(bathy_lat,min(sst.lat));
[idx_lat_max,~] = find_min_val_1d(bathy_lat,max(sst.lat));
bathy_lon = bathy_lon(idx_lon_min:idx_lon_max);
bathy_lat = bathy_lat(idx_lat_min:idx_lat_max);
bathy_depth = bathy_depth(idx_lon_min:idx_lon_max,idx_lat_min:idx_lat_max);
%%
%% Plot of WCR track with time in color scatter

% figure(1); clf(1);
fig = figure('Units','normalized','Position',[0 0 0.8 0.45]);
ax1 = axes;


contourf(bathy_lon,bathy_lat,bathy_depth',[-7000:500:-2500 -2500:250:-1000 -1000:100:0 0 100],'EdgeColor','none')
hold on
plot(isobath.lon_200,isobath.lat_200,'k','LineWidth',0.6)
hold on
fill(xx_fill,yy_fill,'w','linestyle','none','FaceAlpha',0.3)
hold on
plot(adt.lon(idx_gs_mean),gs_mean,'k--','LineWidth',3);
hold on; 
[cc,~] = contour(adt.lon,adt.lat,adt.data(:,:,find(adt.time == datetime(2023,5,26)))',...
                         [0.25 0.25],'Color','None');
[gs_lon,gs_lat] = get_gs_coords(cc);
plot(gs_lon,gs_lat,'-','color',[1 1 1 0.8],'LineWidth',2);

hold on
[cc,~] = contour(adt.lon,adt.lat,adt.data(:,:,find(adt.time == datetime(2023,6,27)))',...
                         [0.25 0.25],'Color','None');
[gs_lon,gs_lat] = get_gs_coords(cc);
plot(gs_lon,gs_lat,':','color',[1 1 1 0.8],'LineWidth',2.5);
hold on

tind = 44;
[~,~,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(tind), ...
wcr_ellipse.lon(tind), ...
wcr_ellipse.lat(tind), ...
wcr_ellipse.a(tind), ...
wcr_ellipse.b(tind));
fill(rotated_ellipse(1,:),rotated_ellipse(2,:),'w','linestyle','none','FaceAlpha',0.2)
hold on

tind = 101;
[~,~,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(tind), ...
wcr_ellipse.lon(tind), ...
wcr_ellipse.lat(tind), ...
wcr_ellipse.a(tind), ...
wcr_ellipse.b(tind));
% plot(rotated_ellipse(1,:),rotated_ellipse(2,:),'linewidth',0.8,'color','k');
% contour(adt.lon,adt.lat,adt.data(:,:,120)',[0.25,0.25],'LineStyle',':','Color','k','LineWidth',2);
fill(rotated_ellipse(1,:),rotated_ellipse(2,:),'w','linestyle','none','FaceAlpha',0.2)
hold on

tind = 214;
[~,~,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(tind), ...
wcr_ellipse.lon(tind), ...
wcr_ellipse.lat(tind), ...
wcr_ellipse.a(tind), ...
wcr_ellipse.b(tind));
% plot(rotated_ellipse(1,:),rotated_ellipse(2,:),'linewidth',0.8,'color','k');
% contour(adt.lon,adt.lat,adt.data(:,:,120)',[0.25,0.25],'LineStyle',':','Color','k','LineWidth',2);
fill(rotated_ellipse(1,:),rotated_ellipse(2,:),'w','linestyle','none','FaceAlpha',0.2)
hold on



% xline(-65,'--','LineWidth',0.8);
% xline(-70,'--','LineWidth',0.8);
xlabel(ax1,'\circE'); ylabel(ax1,'\circN');
grid on
axis equal
xlim([lon_min -63.25]); ylim([lat_min lat_max]);
set(ax1,'layer','top','FontSize',15)
% clim(ax1,[-])

view(2)
ax2 = axes;
scatter(wcr_ellipse.lon_in(ind_start:ind_end), ...
        wcr_ellipse.lat_in(ind_start:ind_end), ...
        20,1:length(wcr_ellipse.lon(ind_start:ind_end)),'filled');
clim(ax2,[1 length(wcr_ellipse.lon(ind_start:ind_end))])


% Link
linkaxes([ax1,ax2])
%%Hide the top axes
ax2.Visible = 'off';
ax2.XTick = [];
ax2.YTick = [];

cm1 = flipud(cmocean('deep',64));
colormap(ax1,cm1(1:end,:))
cm2 = flipud(autumn);
colormap(ax2,cm2)

% hold on
% cb = colorbar();
% ylabel(cb,'SST_{deseasoned} [\circC]')
grid on
axis equal
xlim([lon_min -63.25]); ylim([lat_min lat_max]);
xlabel('\circE'); ylabel('\circN');
set(gca,'layer','top','FontSize',15)


%%Then add colorbars and get everything lined up
set([ax1,ax2],'Position',[.17 .11 .685 .815]);
cb1 = colorbar(ax1,'Position',[.09 .2 .02 .6], ...
               'ticks',[-6000:1000:0], ...
               'TickLabels',{'6','5','4','3','2','1','0'});
ylabel(cb1,'Depth [km]','FontSize',14);

len = ind_start:ind_end;
cb2_ticks = NaN(6,1);
for m = 4:9
    cb2_ticks(m-3) = find(adt.time(len) == datetime(2023,m,01));
end
cb2 = colorbar(ax2,'Position',[.88 .2 .02 .6], ...
               'ticks',(cb2_ticks), ...
               'TickLabels',{'Apr','May','Jun','Jul','Aug','Sep'},...
               'FontSize',14);
ylabel(cb2,'Month in 2023','FontSize',14);

saveas(fig,'/Users/ywang/Documents/research/adcp_wcr/surface/figures_for_paper/fig_map_age.png');