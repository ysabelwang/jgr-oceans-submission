% This script will create a 3x3 grid of SSH with the colorbar in the east
clear; close all; clc;
%% Only things to change
figname = 'fig_interaction_cyclone_ssh';

bathy_labels = 0; % if you want labels on the bathymetry contours like "200 m"; the tile in [1,1] will always have this
plot_titles  = 1; % if you want titles on the top row

[lon_min,lon_max] = deal(-70,-64);
[lat_min,lat_max] = deal(37.5,41.5);

%%
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_adt.mat');
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_ellipse.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/sst_l3_products/leo/sst_leo.mat')

[bathy_lat,bathy_lon,bathy_depth] = get_bathy('/Users/ywang/Documents/research/bathy_gebco/GEBCO_28_Oct_2025_aee2a89251bf/gebco_2025_n52.0_s30.0_w-80.0_e-50.0.nc');
[idx_lon_min,~] = find_min_val_1d(bathy_lon,min(sst_leo.lon));
[idx_lon_max,~] = find_min_val_1d(bathy_lon,max(sst_leo.lon));
[idx_lat_min,~] = find_min_val_1d(bathy_lat,min(sst_leo.lat));
[idx_lat_max,~] = find_min_val_1d(bathy_lat,max(sst_leo.lat));

%% Objects to save to make plotting faster
figure(123);
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);

% Get the bathy contours for 200m and 2000m
hold on
if bathy_labels == 1
    [c200,h200] = m_contour(bathy_lon,bathy_lat,-1*(bathy_depth)',[200 200],'EdgeColor','k','LineWidth',0.6,"LabelFormat","%1d m");
    clabel(c200,h200,'FontSize',8,'Color','k','FontName','Arial','LabelSpacing',400);
    hold on
    [c2000,h2000] = m_contour(bathy_lon,bathy_lat,-1*(bathy_depth)',[2000 2000],'EdgeColor','k','LineWidth',0.6,"LabelFormat","%1d m");
    clabel(c2000,h2000,'FontSize',8,'Color','k','FontName','Arial','LabelSpacing',400);
else
    [c200,h200] = m_contour(bathy_lon,bathy_lat,-1*(bathy_depth)',[200 200],'EdgeColor','k','LineWidth',0.6,"ShowText","off");
    hold on
    [c2000,h2000] = m_contour(bathy_lon,bathy_lat,-1*(bathy_depth)',[2000 2000],'EdgeColor','k','LineWidth',0.6,"ShowText",'off');
end

[c11,h11] = m_contour(bathy_lon,bathy_lat,-1*(bathy_depth)',[200 2000],'EdgeColor','k','LineWidth',0.6,"LabelFormat","%1d m");
tl_old = clabel(c11,h11,'manual','FontSize',10,'Color','k','FontName','Arial');

m_grid('ylabeldir','middle','linestyle','--','linewidth',0.1,'box','on','xtick',-69:2:-65,'ytick',38:1:41,'tickdir','out','fontsize',10);
%% SSH

h = figure(); clf
t0 = tiledlayout(3,3); % container tile

% Plot every 2 days from April 5 2023 to April 21 2023
for time_ind_adt = find(adt.time == datetime(2023,4,5)):2:find(adt.time == datetime(2023,4,21))
    tnew = nexttile(t0);
    m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
    m_pcolor(adt.lon,adt.lat,100*adt.data(:,:,time_ind_adt)');
    hold on
    % Bathy contour
    copyobj(h200,tnew); 
    hold on
    copyobj(h2000,tnew); 
    m_grid('ylabeldir','middle','linestyle','--','linewidth',0.1,'box','on','xtick',-69:2:-65,'ytick',38:1:41,'tickdir','out','fontsize',10);
    % GS 25-cm contour
    [cc,~]=contour(adt.lon,adt.lat,100*adt.data(:,:,time_ind_adt)',[25 25],'color','none');
    [gs_lon_dd1,gs_lat_dd1] = get_gs_coords(cc);
    m_plot(gs_lon_dd1,gs_lat_dd1,'--','LineWidth',3,'Color',[1 1 1 0.8]);
    hold on
    clim([-50 50]);
    colormap(m_colmap('diverging'));
    if plot_titles == 1
        title(datestr(adt.time(time_ind_adt),'mmm dd'),'FontSize',16,'FontWeight','normal','Color','k');
    end
end

nexttile(1);
tl = copyobj(tl_old,nexttile(1));
tl(1).HorizontalAlignment = 'right'; tl(1).Rotation = 8; tl(1).Position = [-0.0370697    0.7637         0];
tl(2).Rotation = 18; tl(2).Position = [-0.0269    0.7618         0];

cb_ssh = colorbar('Color','k','FontSize',12); 
cb_ssh.Layout.Tile = 'east';
ylabel(cb_ssh,'SSH [cm]');

set(gcf,'Units','inches','Position',[0 0 8.5 7],'Color','w');
t0.TileSpacing = 'tight';
t0.Padding = 'none';

exportgraphics(h,strcat(figname,'.png'), ...
       Units="inches",Width=8.5,Height=7, ...
       Padding=0,Resolution=300)