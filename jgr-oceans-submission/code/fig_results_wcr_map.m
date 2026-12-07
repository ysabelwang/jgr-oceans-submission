clear; close all; clc
cd('/Users/ywang/Documents/research/adcp_wcr/surface/figures_for_paper')
%% Load data

load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_adt_2023.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_ellipse.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_adt.mat');
[lon_min,lon_max] = deal(-72.5,-64.5);
[lat_min,lat_max] = deal(37.5,41);
adt.times_str     = datestr(adt.time,'YYYY-mm-DD');

figname = 'fig_wcr_map_age';
%% Calculate GS mean path and std
% load('/Users/ywang/Documents/research/adcp_wcr/surface/gs_2023.mat');
data_GS = NaN([length(adt.time),length(adt.lon)]);
for tind = 1:length(adt.time)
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
% xx_fill = [adt.lon(idx_gs_mean)' flipud(adt.lon(idx_gs_mean))' adt.lon(10)];
% yy_fill = [gs_mean-gs_std fliplr(gs_mean+gs_std) gs_mean(1)-gs_std(1)];
xx_patch = [adt.lon(idx_gs_mean)' fliplr(adt.lon(idx_gs_mean)')];
yy_patch = [gs_mean+gs_std fliplr(gs_mean-gs_std)];

%% Load bathy
[bathy_lat,bathy_lon,bathy_depth] = get_bathy('/Users/ywang/Documents/research/bathy_gebco/GEBCO_05_Sep_2023_ab4a297eb6e0/gebco_2023_USNE.nc');
bathy_ticks = ([-7000:1000:0]);
%% Plot of WCR track with time in color scatter

% figure(1); clf(1);
h = figure(1); clf;
ax1 = axes;

m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
m_contourf(bathy_lon,bathy_lat,(bathy_depth)',[-7000:500:-1000 -1000:200:0 0],'EdgeColor','none')
hold on
m_grid('ylabeldir','end','linestyle','--','linewidth',0.1,'box','on', ...
    'xtick',-72:1:-65,...
    'ytick',38:1:lat_max, ...
    'tickdir','out','fontsize',10);
% Objects to paste in next tiles
[c200,h200] = m_contour(bathy_lon,bathy_lat,-1*(bathy_depth)',[200 200],'EdgeColor','k','LineWidth',0.6,"LabelFormat","%1d m");
clabel(c200,h200,'FontSize',12,'Color','k','FontName','Arial','LabelSpacing',1000);
% [c2000,h2000] = m_contour(bathy_lon,bathy_lat,-1*(bathy_depth)',[2000 2000],'EdgeColor','k','LineWidth',0.6,"LabelFormat","%1d m");
% clabel(c2000,h2000,'FontSize',12,'Color','k','FontName','Arial','LabelSpacing',1000);
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
cmap1 = ((cmocean('topo','pivot',0)));
colormap(ax1,cmap1);
% cb = colorbar('Color','k','Location','westoutside','FontSize',10,'XTick',unique(bathy_ticks),'YDir','reverse','XTickLabel',num2str(abs(unique(bathy_ticks'))/1000));
% ylabel(cb,'Depth [km]','FontSize',10)

hold on; 
m_patch([adt.lon(idx_gs_mean)' fliplr(adt.lon(idx_gs_mean)')],[gs_mean+gs_std fliplr(gs_mean-gs_std)],...
        'w','EdgeColor','none','FaceAlpha',0.3);
hold on
m_plot(adt.lon(idx_gs_mean),gs_mean,'k--','LineWidth',3);
% hold on; 

for tind = [find(adt.time == datetime(2023,3,23))...
            find(adt.time == datetime(2023,5,29))...
            find(adt.time == datetime(2023,9,12))]
    hold on
    [~,~,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(tind), ...
    wcr_ellipse.lon(tind), ...
    wcr_ellipse.lat(tind), ...
    wcr_ellipse.a(tind), ...
    wcr_ellipse.b(tind));
    m_patch([rotated_ellipse(1,:) rotated_ellipse(1,1)],[rotated_ellipse(2,:) rotated_ellipse(2,1)],'w','linestyle','none','FaceAlpha',0.2)
end
set(ax1,'layer','top','FontSize',12)
% clim(ax1,[-])

% xticks([-75:2:-55])

view(2)

ax2 = axes;
ax2.Color = 'none';
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);

m_grid('ylabeldir','end','linestyle','--','linewidth',0.1,'box','off', ...
    'xtick',-72:1:-65, ...
    'ytick',38:1:lat_max, ...
    'tickdir','out','backgroundcolor','none','xticklabels',[],'yticklabels',[]);
ind_start = 44;
ind_end   = 228;
times = month(adt.time(ind_start+1:ind_end));
hold on

m_scatter(wcr_ellipse.lon_in(ind_start+1:ind_end), ...
        wcr_ellipse.lat_in(ind_start+1:ind_end), ...
        20,times,'filled');


hold on
% xline(-0.0436332,'magenta','LineWidth',4,'Alpha',0.45);
% xline(0.0436332,'magenta','LineWidth',4,'Alpha',0.45);

    

clim(ax2,[3 10])
% Link
linkaxes([ax1,ax2])
%%Hide the top axes
ax2.Visible = 'off';
ax2.XTick = [];
ax2.YTick = [];

% cmap1 = ((cmocean('topo','pivot',0)));
% colormap(ax1,cmap1);
cm2 = flipud(autumn(length(3:9)));
% cm2(4,:) = [];
% cm2 = [cm2 ; [0.1 0 0]];
colormap(ax2,cm2)

% set(gcf,'Units','normalized','Position',[0 0 0.9 0.55],'color','white');
set(gcf, 'Units', 'inches', 'Position', [0 0 13 2.79],'color','white');

% hold on
% cb = colorbar();
% ylabel(cb,'SST_{deseasoned} [\circC]')
% grid on
% axis equal
% xlim([lon_min lon_max]); ylim([lat_min lat_max]);
% xlabel('\circE'); ylabel('\circN');
% set(gca,'layer','top','FontSize',15)

%%
%%Then add colorbars and get everything lined up

cb1 = colorbar(ax1,'Color','k','Location','westoutside','FontSize',10,'XTick',unique(bathy_ticks),'YDir','reverse','XTickLabel',num2str(abs(unique(bathy_ticks'))/1000));
ylabel(cb1,'Depth [km]','FontSize',12);

% for m = 4:9
%     cb2_ticks(m-3) = find(adt.time(len) == datetime(2023,m,01));
% end
cb2 = colorbar(ax2,'Location','eastoutside', ...
               'ticks',([3:10]+0.5), ...
               'TickLabels',{'Mar','Apr','May','Jun','Jul','Aug','Sep',''},...
               'FontSize',12);
ylabel(cb2,'Month in 2023','FontSize',12);

set([ax1,ax2],'Position',[.17 .11 .685 .815]);
set(gcf, 'Units', 'inches', 'Position', [0 0 13 2.79]);

% Add the 2000-m contour; have to do it here otherwise it messes up the
% colorbar
hold on
[c2000,h2000] = m_contour(bathy_lon,bathy_lat,-1*(bathy_depth)',[2000 2000],'EdgeColor','k','LineWidth',0.6,"LabelFormat","%1d m");
clabel(c2000,h2000,'FontSize',12,'Color','k','FontName','Arial','LabelSpacing',1000);

exportgraphics(h,strcat(figname,'.png'), ...
       Padding=0,Resolution=300)

% saveas(fig,'/Users/ywang/Documents/research/adcp_wcr/surface/figures_for_paper/fig_map_wcr_2023.png');