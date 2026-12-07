clear; close all; clc;
%%
data_dir = '/Users/ywang/Documents/research/streamers/chl/';

ncName  = [data_dir 'occci_subset_2023.nc'];
chl         = struct;
chl.lon     = nc_varget(ncName,'lon');
chl.lat     = nc_varget(ncName,'lat');
chl.time    = datetime(1970,1,1,0,0,0) + days(nc_varget(ncName,'time'));
chl.data    = (nc_varget(ncName,'chlor_a'));

load('/Users/ywang/Documents/research/adcp_wcr/surface/sst_l3_products/leo/sst_leo.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_ellipse.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_adt.mat')

[bathy_lat,bathy_lon,bathy_depth] = get_bathy('/Users/ywang/Documents/research/bathy_gebco/GEBCO_28_Oct_2025_aee2a89251bf/gebco_2025_n52.0_s30.0_w-80.0_e-50.0.nc');
[idx_lon_min,~] = find_min_val_1d(bathy_lon,min(sst_leo.lon));
[idx_lon_max,~] = find_min_val_1d(bathy_lon,max(sst_leo.lon));
[idx_lat_min,~] = find_min_val_1d(bathy_lat,min(sst_leo.lat));
[idx_lat_max,~] = find_min_val_1d(bathy_lat,max(sst_leo.lat));

%% Figure of WCR in 4 panels: bathy, ssh, sst, chla
figname = '/Users/ywang/Documents/research/adcp_wcr/surface/figures_for_paper/fig_wcr_ssh_sst_chl';
date_to_plot = datetime(2023,07,12);
[lon_min,lon_max] = deal(-74,-64);
[lat_min,lat_max] = deal(37,42);
bathy_ticks = ([-5000:1000:0]);

time_ind_chl = find(chl.time == date_to_plot);
time_ind_sst = find(sst_leo.time == date_to_plot);
time_ind_adt = find(adt.time == date_to_plot);
time_ind_ellipse = time_ind_adt;
[~,~,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(time_ind_ellipse),wcr_ellipse.lon(time_ind_ellipse),wcr_ellipse.lat(time_ind_ellipse),wcr_ellipse.a(time_ind_ellipse),wcr_ellipse.b(time_ind_ellipse));
[cc,~] = contour(adt.lon,adt.lat,100*adt.data(:,:,time_ind_adt)',[25 25],'color','none');
[gs_lon,gs_lat] = get_gs_coords(cc);


h = figure(1); %set(gcf,'Units','pixels','Position',[1 1 1904 999]);

clf
t = tiledlayout(2,2); t.TileSpacing = 'compact'; t.Padding = 'none';

% Bathymetry full map
t1 = nexttile(1);
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
m_contourf(bathy_lon,bathy_lat,(bathy_depth)',[-7000:500:-1000 -1000:200:0 0],'EdgeColor','none')
hold on
m_grid('ylabeldir','end','linestyle','--','linewidth',0.1,'box','on', ...
    'xtick',-73:1:-65, 'xticklabels',['73\circ';'72\circ';'71\circ';'70\circ';'69\circ';'68\circ';'67\circ';'66\circ';'65\circ'],...
    'ytick',lat_min:1:lat_max, 'yticklabels',['37\circ';'38\circ';'39\circ';'40\circ';'41\circ';'42\circ'],...
    'tickdir','out','fontsize',10);
% Objects to paste in next tiles
[c200,h200] = m_contour(bathy_lon,bathy_lat,-1*(bathy_depth)',[200 200],'EdgeColor','k','LineWidth',0.6,"LabelFormat","%1d m",'FaceAlpha',0.6);
clabel(c200,h200,'FontSize',9,'Color','k','FontName','Helvetica','LabelSpacing',400);
[c2000,h2000] = m_contour(bathy_lon,bathy_lat,-1*(bathy_depth)',[2000 2000],'EdgeColor','k','LineWidth',0.6,"LabelFormat","%1d m",'FaceAlpha',0.6);
clabel(c2000,h2000,'FontSize',9,'Color','k','FontName','Helvetica','LabelSpacing',600);
p_gs = m_plot(gs_lon,gs_lat,'--','LineWidth',3,'Color',[1 1 1 0.8]);
hold on
p_wcr = m_plot(rotated_ellipse(1,:),rotated_ellipse(2,:),'-','LineWidth',1.1,'Color',[0 0 0 0.7]);
% p_rc_west = xline(-0.0349066,'magenta','LineWidth',2,'Alpha',0.45);
% p_rc_east = xline(0.0523599,'magenta','LineWidth',2,'Alpha',0.45);
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
clim([-5000 10]); 
cmap = ((cmocean('topo','pivot',0)));
colormap(t1,cmap);
cb = colorbar('Color','k','FontSize',10,'XTick',unique(bathy_ticks),'YDir','reverse','XTickLabel',num2str(abs(unique(bathy_ticks'))/1000));
% ylabel(cb,'Depth [km]','FontSize',12)
title('Depth [km]','FontSize',12,'FontWeight','normal','Color','k')


% SSH full map
t2 = nexttile(2);
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
m_pcolor(adt.lon,adt.lat,100*adt.data(:,:,time_ind_adt)');
m_grid('ylabeldir','end','linestyle','--','linewidth',0.1,'box','on', ...
    'xtick',-73:1:-65, 'xticklabels',['73\circ';'72\circ';'71\circ';'70\circ';'69\circ';'68\circ';'67\circ';'66\circ';'65\circ'],...
    'ytick',lat_min:1:lat_max, 'yticklabels',['37\circ';'38\circ';'39\circ';'40\circ';'41\circ';'42\circ'],...
    'tickdir','out','fontsize',10);
hold on; copyobj(h200,t2); copyobj(h2000,t2);
% copyobj(p_rc_west,t2); copyobj(p_rc_east,t2);
copyobj(p_gs,t2);
copyobj(p_wcr,t2);
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
clim([-50 50])
colormap(t2,m_colmap('diverging'))
cb = colorbar(t2,'Color','k','Ticks',[-50:25:50],'FontSize',10);
% ylabel(cb,'SSH [cm]','FontSize',12)
title('SSH [cm]','FontSize',12,'FontWeight','normal','Color','k')

% SST
t3 = nexttile(3);
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
% m_pcolor(sst_leo.lon,sst_leo.lat,fillmissing2(squeeze(sst_leo.data(:,:,time_ind)'),'cubic'),'FaceAlpha',0.8);
% hold on
m_pcolor(sst_leo.lon,sst_leo.lat,(squeeze(sst_leo.data(:,:,time_ind_sst)')));
m_grid('ylabeldir','end','linestyle','--','linewidth',0.1,'box','on', ...
    'xtick',-73:1:-65, 'xticklabels',['73\circ';'72\circ';'71\circ';'70\circ';'69\circ';'68\circ';'67\circ';'66\circ';'65\circ'],...
    'ytick',lat_min:1:lat_max, 'yticklabels',['37\circ';'38\circ';'39\circ';'40\circ';'41\circ';'42\circ'],...
    'tickdir','out','fontsize',10);
hold on; copyobj(h200,t3); copyobj(h2000,t3); 
%copyobj(p_gs,t3); copyobj(p_wcr,t3);
% hold on; copyobj(p_rc_west,t3); copyobj(p_rc_east,t3);
new_gs = copyobj(p_gs,t3); new_gs.Color = [0 0 0 0.8];
new_wcr = copyobj(p_wcr,t3); new_wcr.Color = [0 0 0 0.8];
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
cmocean('thermal'); clim([18 30])
cb = colorbar(t3,'Color','k','FontSize',10);
% ylabel(cb,'SST [\circC]','FontSize',12)
title('SST [\circC]','FontSize',12,'FontWeight','normal','Color','k')

% Chla
t4 = nexttile(4);
m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
% m_pcolor(lon,lat,fillmissing2(squeeze(chl(time_ind,:,:)),'linear'),'FaceAlpha','0.8');
% hold on
m_pcolor(chl.lon,chl.lat,squeeze(chl.data(time_ind_chl,:,:)));
m_grid('ylabeldir','end','linestyle','--','linewidth',0.1,'box','on', ...
    'xtick',-73:1:-65, 'xticklabels',['73\circ';'72\circ';'71\circ';'70\circ';'69\circ';'68\circ';'67\circ';'66\circ';'65\circ'],...
    'ytick',lat_min:1:lat_max, 'yticklabels',['37\circ';'38\circ';'39\circ';'40\circ';'41\circ';'42\circ'],...
    'tickdir','out','fontsize',10);
hold on; copyobj(h200,t4); hold on; copyobj(h2000,t4);
% copyobj(p_rc_west,t4); copyobj(p_rc_east,t4);
new_gs = copyobj(p_gs,t4); new_gs.Color = [0 0 0 0.8];
new_wcr = copyobj(p_wcr,t4); new_wcr.Color = [0 0 0 0.8];
m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
cmocean('matter')
cb = colorbar(t4,'Color','k','FontSize',10); clim([10^(-1.25) 10^(1)])
% ylabel(cb,'SSC [mg/m^3]','FontSize',12)
set(gca,'ColorScale','log')
title('SSC [mg/m^3]','FontSize',12,'FontWeight','normal','Color','k')

set(gcf, 'Units', 'inches', 'Position', [0 0 9 5.5]);
% exportgraphics(h,strcat(figname,'.png'), ...
%        Units="inches",Width=9,Height=5.5, ...
%        Padding=0,Resolution=300)
% savefig(strcat(figname,'.fig'))
exportgraphics(h,strcat(figname,'.png'),Padding=0,Resolution=300);

% % Zoomed-in view
% [lon_min,lon_max] = deal(-70.5,-67.5);
% [lat_min,lat_max] = deal(38.4,40.6);
% % h2 = figure(2); clf;
% % tiledlayout(1,2);
% 
% t1_cropped = nexttile(5);
% m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
% % m_pcolor(sst_leo.lon,sst_leo.lat,fillmissing2(squeeze(sst_leo.data(:,:,time_ind)'),'cubic'),'FaceAlpha',0.8);
% % hold on
% m_pcolor(sst_leo.lon,sst_leo.lat,(squeeze(sst_leo.data(:,:,time_ind_sst)')));
% m_grid('ylabeldir','end','linestyle','--','linewidth',0.1,'box','on', ...
%     'xtick',-70:1:-68,...
%     'ytick',38:1:41, ...
%     'tickdir','out','fontsize',10);
% hold on;
% [~,h200_cropped] = m_contour(bathy_lon,bathy_lat,-1*(bathy_depth)',[200 200],'EdgeColor','k','LineWidth',0.6,'ShowText','off','FaceAlpha',0.5);
% hold on;
% [~,h2000_cropped] = m_contour(bathy_lon,bathy_lat,-1*(bathy_depth)',[2000 2000],'EdgeColor','k','LineWidth',0.6,'ShowText','off','FaceAlpha',0.5);
% hold on;
% new_gs = copyobj(p_gs,t1_cropped); new_gs.Color = [0 0 0 0.8];
% m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
% cmocean('thermal'); clim([20 28])
% cb = colorbar(t3,'Color','k','FontSize',10);
% ylabel(cb,'SST [\circC]','FontSize',12)
% % ylabel(cb,'SST [\circC]','FontSize',10)
% % title('SST [\circC]','FontSize',12,'FontWeight','normal','Color','k')
% 
% t2_cropped = nexttile(6);
% m_proj('mercator','lat',[lat_min lat_max],'lon',[lon_min lon_max]);
% m_pcolor(chl.lon,chl.lat,squeeze(chl.data(time_ind_chl,:,:)));
% m_grid('ylabeldir','end','linestyle','--','linewidth',0.1,'box','on', ...
%     'xtick',-70:1:-68,...
%     'ytick',38:1:41, ...
%     'tickdir','out','fontsize',10);
% hold on; 
% copyobj(h200_cropped,t2_cropped); 
% hold on; copyobj(h2000_cropped,t2_cropped); 
% m_usercoast('usne','patch',[0.2249    0.3018    0.2103],'edgecolor','none');
% cmocean('matter')
% cb = colorbar(t2_cropped,'Color','k','FontSize',10); clim([10^(-1.2) 10^(0.3)])
% % ylabel(cb,'Chl-a [mg/m^3]','FontSize',10)
% set(gca,'ColorScale','log')
% % title('SSC [mg/m^3]','FontSize',12,'FontWeight','normal','Color','k')
% ylabel(cb,'SSC [mg/m^3]','FontSize',12)
% set(gca,'ColorScale','log')
% 
% set(gcf, 'Units', 'inches', 'Position', [0 0 9 8.25]);
% exportgraphics(h2,strcat(figname,'_cropped.png'), ... ...
%        Padding=0,Resolution=300)

%%
function [wcr_lon_min,wcr_lon_max,wcr_lat_min,wcr_lat_max,rotated_ellipse] = wcr_bnd_box(wcr_ellipse,time_ind,dlon,dlat)
    tind_sst_large = time_ind + 37;    
    [~,~,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(tind_sst_large),wcr_ellipse.lon(tind_sst_large), ...
                                    wcr_ellipse.lat(tind_sst_large),wcr_ellipse.a(tind_sst_large), ...
                                    wcr_ellipse.b(tind_sst_large));
    wcr_lon_min = min(rotated_ellipse(1,:))-dlon;
    wcr_lon_max = max(rotated_ellipse(1,:))+dlon;
    wcr_lat_min = min(rotated_ellipse(2,:))-dlat;
    wcr_lat_max = max(rotated_ellipse(2,:))+dlat;
end
function [sst_val] = wcr_sst(wcr_ellipse,sst,time_ind)
    [idx_lon,idx_lat] = deal(find_min_val_1d(sst.lon,wcr_ellipse.lon_in(time_ind+37)),...
                             find_min_val_1d(sst.lat,wcr_ellipse.lat_in(time_ind+37)));
    sst_val = nanmean(nanmean(sst.data(idx_lon-5:idx_lon+5, ...
                                       idx_lat-5:idx_lat+5, ...
                                       time_ind)));
end
function [chl_val] = wcr_chl(wcr_ellipse,chl_lon,chl_lat,chl_data,time_ind)
    [idx_lon,idx_lat] = deal(find_min_val_1d(chl_lon,wcr_ellipse.lon_in(time_ind+37)),...
                             find_min_val_1d(chl_lat,wcr_ellipse.lat_in(time_ind+37)));
    chl_val = nanmean(nanmean(chl_data(time_ind, ...
                                       idx_lat-30:idx_lat+30, ...
                                       idx_lon-30:idx_lon+30)));
end