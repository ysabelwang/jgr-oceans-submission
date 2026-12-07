% This script will create a 3x4 grid of SSH (row 1), SST (row 2), and SSC
% (row 3) for 4 different dates. Each row has its own colorbar located in
% the east.
clear; close all; clc;
%% Only things to change
figname = 'fig_interaction_wcr';

bathy_labels = 0; % if you want labels on the bathymetry contours like "200 m"; the tile in [1,1] will always have this
plot_titles  = 1; % if you want titles on the top row

[lon_min,lon_max] = deal(-71.5,-66.5);
[lat_min,lat_max] = deal(37.5,40.5);

dd1 = datetime(2023,7,22);
dd2 = datetime(2023,7,24);
dd3 = datetime(2023,7,27);
dd4 = datetime(2023,7,28);
%%
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_adt.mat');

data_dir = '/Users/ywang/Documents/research/streamers/chl/';
ncName  = [data_dir 'occci_subset_2023.nc'];
chl = struct;
chl.lon     = nc_varget(ncName,'lon');
chl.lat     = nc_varget(ncName,'lat');
chl.time    = datetime(1970,1,1,0,0,0) + days(nc_varget(ncName,'time'));
chl.data    = (nc_varget(ncName,'chlor_a'));

load('/Users/ywang/Documents/research/adcp_wcr/surface/sst_l3_products/leo/sst_leo.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_ellipse.mat')

[bathy_lat,bathy_lon,bathy_depth] = get_bathy('/Users/ywang/Documents/research/bathy_gebco/GEBCO_28_Oct_2025_aee2a89251bf/gebco_2025_n52.0_s30.0_w-80.0_e-50.0.nc');
[idx_lon_min,~] = find_min_val_1d(bathy_lon,min(sst_leo.lon));
[idx_lon_max,~] = find_min_val_1d(bathy_lon,max(sst_leo.lon));
[idx_lat_min,~] = find_min_val_1d(bathy_lat,min(sst_leo.lat));
[idx_lat_max,~] = find_min_val_1d(bathy_lat,max(sst_leo.lat));

%% Objects to save to make plotting faster
figure(123);
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);

% Get the GS 25-cm contour for all dates
[cc,~]=contour(adt.lon,adt.lat,100*adt.data(:,:,find(adt.time == dd1))',[25 25],'color','none');
[gs_lon_dd1,gs_lat_dd1] = get_gs_coords(cc);
[cc,~]=contour(adt.lon,adt.lat,100*adt.data(:,:,find(adt.time == dd2))',[25 25],'color','none');
[gs_lon_dd2,gs_lat_dd2] = get_gs_coords(cc);
[cc,~]=contour(adt.lon,adt.lat,100*adt.data(:,:,find(adt.time == dd3))',[25 25],'color','none');
[gs_lon_dd3,gs_lat_dd3] = get_gs_coords(cc);
[cc,~]=contour(adt.lon,adt.lat,100*adt.data(:,:,find(adt.time == dd4))',[25 25],'color','none');
[gs_lon_dd4,gs_lat_dd4] = get_gs_coords(cc);

p_gs_dd1_w = m_plot(gs_lon_dd1,gs_lat_dd1,'--','LineWidth',3,'Color',[1 1 1 0.8]);
hold on
p_gs_dd2_w = m_plot(gs_lon_dd2,gs_lat_dd2,'--','LineWidth',3,'Color',[1 1 1 0.8]);
hold on
p_gs_dd3_w = m_plot(gs_lon_dd3,gs_lat_dd3,'--','LineWidth',3,'Color',[1 1 1 0.8]);
hold on
p_gs_dd4_w = m_plot(gs_lon_dd4,gs_lat_dd4,'--','LineWidth',3,'Color',[1 1 1 0.8]);
hold on

p_gs_dd1_k = m_plot(gs_lon_dd1,gs_lat_dd1,'--','LineWidth',3,'Color',[0 0 0 0.8]);
hold on
p_gs_dd2_k = m_plot(gs_lon_dd2,gs_lat_dd2,'--','LineWidth',3,'Color',[0 0 0 0.8]);
hold on
p_gs_dd3_k = m_plot(gs_lon_dd3,gs_lat_dd3,'--','LineWidth',3,'Color',[0 0 0 0.8]);
hold on
p_gs_dd4_k = m_plot(gs_lon_dd4,gs_lat_dd4,'--','LineWidth',3,'Color',[0 0 0 0.8]);

% Get the WCR center for all dates
hold on
p_wcr_dd1 = m_plot(wcr_ellipse.lon_in(find(sst_leo.time == dd1)+37),wcr_ellipse.lat_in(find(sst_leo.time == dd1)+37),'.','MarkerSize',15,'Color','k');
hold on
p_wcr_dd2 = m_plot(wcr_ellipse.lon_in(find(sst_leo.time == dd2)+37),wcr_ellipse.lat_in(find(sst_leo.time == dd2)+37),'.','MarkerSize',15,'Color','k');
hold on
p_wcr_dd3 = m_plot(wcr_ellipse.lon_in(find(sst_leo.time == dd3)+37),wcr_ellipse.lat_in(find(sst_leo.time == dd3)+37),'.','MarkerSize',15,'Color','k');
hold on
p_wcr_dd4 = m_plot(wcr_ellipse.lon_in(find(sst_leo.time == dd4)+37),wcr_ellipse.lat_in(find(sst_leo.time == dd4)+37),'.','MarkerSize',15,'Color','k');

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

m_grid('ylabeldir','middle','linestyle','--','linewidth',0.1,'box','on','xtick',-71:2:-65.5,'ytick',38:1:40,'tickdir','out','fontsize',10);
%% SSH

h = figure(10);
t0 = tiledlayout(3,1); % container tile
t_ssh = tiledlayout(t0,1,4); % ssh
t_sst = tiledlayout(t0,1,4); % sst
t_ssc = tiledlayout(t0,1,4); % ssc

% t = tiledlayout(1,4); t.TileSpacing = 'tight'; t.Padding = 'none';

%%%%%%%%%%%%%%%%%%%%%%%
t_ssh.Layout.Tile = 1;
%%% SSH dd1
t11 = nexttile(t_ssh);
time_ind_adt = find(adt.time == dd1);
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
m_pcolor(adt.lon,adt.lat,100*adt.data(:,:,time_ind_adt)');
hold on
m_grid('ylabeldir','middle','linestyle','--','linewidth',0.1,'box','on','xtick',-71:2:-65.5,'ytick',38:1:40,'tickdir','out','fontsize',10);
% Pasted objects
hold on; 
copyobj(h200,t11); 
copyobj(h2000,t11); 
copyobj(p_gs_dd1_w,t11);
copyobj(p_wcr_dd1,t11);
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');

clim([-30 30]);
colormap(t11,m_colmap('diverging'))



%%% dd2
t12 = nexttile(t_ssh);
time_ind_adt = find(adt.time == dd2);

m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
m_pcolor(adt.lon,adt.lat,100*adt.data(:,:,time_ind_adt)');
hold on
m_grid('ylabeldir','middle','linestyle','--','linewidth',0.1,'box','on','xtick',-71:2:-65.5,'ytick',38:1:40,'tickdir','out','fontsize',10);
% Pasted objects
hold on; 
copyobj(h200,t12); 
copyobj(h2000,t12); 
copyobj(p_gs_dd2_w,t12);
copyobj(p_wcr_dd2,t12);
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
clim([-30 30]);
colormap(t12,m_colmap('diverging'))

%%% dd3
t13 = nexttile(t_ssh);
time_ind_adt = find(adt.time == dd3);

m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
m_pcolor(adt.lon,adt.lat,100*adt.data(:,:,time_ind_adt)');
hold on
m_grid('ylabeldir','middle','linestyle','--','linewidth',0.1,'box','on','xtick',-71:2:-65.5,'ytick',38:1:40,'tickdir','out','fontsize',10);
% Pasted objects
hold on; 
copyobj(h200,t13); 
copyobj(h2000,t13); 
copyobj(p_gs_dd3_w,t13);
copyobj(p_wcr_dd3,t13);
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
clim([-30 30]);
colormap(t13,m_colmap('diverging'))

%%% dd4
t14 = nexttile(t_ssh);
time_ind_adt = find(adt.time == dd4);

m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
m_pcolor(adt.lon,adt.lat,100*adt.data(:,:,time_ind_adt)');
hold on
m_grid('ylabeldir','middle','linestyle','--','linewidth',0.1,'box','on','xtick',-71:2:-65.5,'ytick',38:1:40,'tickdir','out','fontsize',10);
% Pasted objects
hold on; 
copyobj(h200,t14); 
copyobj(h2000,t14); 
copyobj(p_gs_dd4_w,t14);
copyobj(p_wcr_dd4,t14);
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
clim([-30 30]);
colormap(t14,m_colmap('diverging'))

cb_ssh = colorbar('Color','k','FontSize',10,'XTick',[-30:15:30]); 
cb_ssh.Layout.Tile = 'east';
ylabel(cb_ssh,'SSH [cm]');


%%%%%%%%%%%%%%%%%%%%%%%
t_sst.Layout.Tile = 2;
%%% SST dd1
t21 = nexttile(t_sst);
time_ind = find(sst_leo.time == dd1);
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
m_pcolor(sst_leo.lon,sst_leo.lat,(squeeze(sst_leo.data(:,:,time_ind)')));
hold on
m_grid('ylabeldir','middle','linestyle','--','linewidth',0.1,'box','on','xtick',-71:2:-65.5,'ytick',38:1:40,'tickdir','out','fontsize',10);
% Pasted objects
hold on; 
copyobj(h200,t21); 
copyobj(h2000,t21); 
copyobj(p_gs_dd2_k,t21);
copyobj(p_wcr_dd1,t21);
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
clim([22 29]);
cmocean('thermal');

%%% SST dd2
t22 = nexttile(t_sst);
time_ind = find(sst_leo.time == dd2);
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
m_pcolor(sst_leo.lon,sst_leo.lat,(squeeze(sst_leo.data(:,:,time_ind)')));
hold on
m_grid('ylabeldir','middle','linestyle','--','linewidth',0.1,'box','on','xtick',-71:2:-65.5,'ytick',38:1:40,'tickdir','out','fontsize',10);
% Pasted objects
hold on; 
copyobj(h200,t22); 
copyobj(h2000,t22); 
copyobj(p_gs_dd2_k,t22);
copyobj(p_wcr_dd2,t22);
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
clim([22 29]);
cmocean('thermal');

%%% SST dd3
t23 = nexttile(t_sst);
time_ind = find(sst_leo.time == dd3);
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
m_pcolor(sst_leo.lon,sst_leo.lat,(squeeze(sst_leo.data(:,:,time_ind)')));
hold on
m_grid('ylabeldir','middle','linestyle','--','linewidth',0.1,'box','on','xtick',-71:2:-65.5,'ytick',38:1:40,'tickdir','out','fontsize',10);
% Pasted objects
hold on; 
copyobj(h200,t23); 
copyobj(h2000,t23); 
copyobj(p_gs_dd3_k,t23);
copyobj(p_wcr_dd3,t23);
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
clim([22 29]);
cmocean('thermal');

%%% SST dd4
t24 = nexttile(t_sst);
time_ind = find(sst_leo.time == dd4);
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
m_pcolor(sst_leo.lon,sst_leo.lat,(squeeze(sst_leo.data(:,:,time_ind)')));
hold on
m_grid('ylabeldir','middle','linestyle','--','linewidth',0.1,'box','on','xtick',-71:2:-65.5,'ytick',38:1:40,'tickdir','out','fontsize',10);
% Pasted objects
hold on; 
copyobj(h200,t24); 
copyobj(h2000,t24); 
copyobj(p_gs_dd4_k,t24);
copyobj(p_wcr_dd4,t24);
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
clim([22 29]);
cmocean('thermal');

cb_sst = colorbar('Color','k','FontSize',10); 
cb_sst.Layout.Tile = 'east';
ylabel(cb_sst,'SST [\circC]','FontSize',10);

%%%%%%%%%%%%%%%%%%%%%%%
t_ssc.Layout.Tile = 3;
%%% SSC dd1
t31 = nexttile(t_ssc);
time_ind = find(chl.time == dd1);
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
m_pcolor(chl.lon,chl.lat,squeeze(chl.data(time_ind,:,:)));
hold on
m_grid('ylabeldir','middle','linestyle','--','linewidth',0.1,'box','on','xtick',-71:2:-65.5,'ytick',38:1:40,'tickdir','out','fontsize',10);
% Pasted objects
hold on; 
copyobj(h200,t31); 
copyobj(h2000,t31); 
copyobj(p_gs_dd1_k,t31);
copyobj(p_wcr_dd1,t31);
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
clim([10^(-1.3) 10^(0.5)]);
cmocean('matter');
set(gca,'ColorScale','log')

%%% SSC dd2
t32 = nexttile(t_ssc);
time_ind = find(chl.time == dd2);
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
m_pcolor(chl.lon,chl.lat,squeeze(chl.data(time_ind,:,:)));
hold on
m_grid('ylabeldir','middle','linestyle','--','linewidth',0.1,'box','on','xtick',-71:2:-65.5,'ytick',38:1:40,'tickdir','out','fontsize',10);
% Pasted objects
hold on; 
copyobj(h200,t32); 
copyobj(h2000,t32); 
copyobj(p_gs_dd2_k,t32);
copyobj(p_wcr_dd2,t32);
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
clim([10^(-1.3) 10^(0.5)]);
cmocean('matter');
set(gca,'ColorScale','log')

%%% SSC dd3
t33 = nexttile(t_ssc);
time_ind = find(chl.time == dd3);
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
m_pcolor(chl.lon,chl.lat,squeeze(chl.data(time_ind,:,:)));
hold on
m_grid('ylabeldir','middle','linestyle','--','linewidth',0.1,'box','on','xtick',-71:2:-65.5,'ytick',38:1:40,'tickdir','out','fontsize',10);
% Pasted objects
hold on; 
copyobj(h200,t33); 
copyobj(h2000,t33); 
copyobj(p_gs_dd3_k,t33);
copyobj(p_wcr_dd3,t33);
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
clim([10^(-1.3) 10^(0.5)]);
cmocean('matter');
set(gca,'ColorScale','log')

%%% SSC dd4
t34 = nexttile(t_ssc,4);
time_ind = find(chl.time == dd4);
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
m_pcolor(chl.lon,chl.lat,squeeze(chl.data(time_ind,:,:)));
hold on
m_grid('ylabeldir','middle','linestyle','--','linewidth',0.1,'box','on','xtick',-71:2:-65.5,'ytick',38:1:40,'tickdir','out','fontsize',10);
% Pasted objects
hold on; 
copyobj(h200,t34); 
copyobj(h2000,t34); 
copyobj(p_gs_dd4_k,t34);
copyobj(p_wcr_dd4,t34);
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
clim([10^(-1.3) 10^(0.5)]);
cmocean('matter');
set(gca,'ColorScale','log')

cb_ssc = colorbar('Color','k','FontSize',10); 
cb_ssc.Layout.Tile = 'east';
ylabel(cb_ssc,'Chl-a conc. [mg/m^3]','FontSize',10);

if plot_titles == 1
    title(t11,datestr(dd1,'mmm dd'),'FontSize',18,'FontWeight','normal','Color','k');
    title(t12,datestr(dd2,'mmm dd'),'FontSize',18,'FontWeight','normal','Color','k');
    title(t13,datestr(dd3,'mmm dd'),'FontSize',18,'FontWeight','normal','Color','k');
    title(t14,datestr(dd4,'mmm dd'),'FontSize',18,'FontWeight','normal','Color','k');
end

tl = copyobj(tl_old,t11);
tl(1).HorizontalAlignment = 'right'; tl(1).Rotation = -2; tl(1).Position = [-0.0295    0.7637         0];
tl(2).Rotation = 5; tl(2).Position = [-0.030    0.7562         0];

set(gcf,'Units','inches','Position',[0 0 11 6.5],'Color','w');
t0.TileSpacing = 'none';
t0.Padding = 'none';

exportgraphics(h,strcat(figname,'.png'), ...
       Units="inches",Width=11,Height=6.5, ...
       Padding=0,Resolution=300)
% saveas(h,strcat(figname,'.fig'))