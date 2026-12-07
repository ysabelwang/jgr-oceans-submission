load('/Users/ywang/Documents/research/adcp_wcr/wcr01_38/wcr01_38.mat')
load('/Users/ywang/Documents/research/adcp_wcr/wcr02_38/wcr02_38.mat')
load('/Users/ywang/Documents/research/adcp_wcr/wcr01_38/wcr01_38_underway.mat')
load('/Users/ywang/Documents/research/adcp_wcr/wcr02_38/wcr02_38_underway.mat')
load('/Users/ywang/Documents/research/reverse_geostrophy/wcr01_rg.mat')
load('/Users/ywang/Documents/research/reverse_geostrophy/wcr02_rg.mat')
figname = 'fig_interaction_cyclone_adcp';
wcr01_rg.vprime = wcr01_rg.vprime';
wcr02_rg.vprime = wcr02_rg.vprime';
wcr01_rg.uprime = wcr01_rg.uprime';
wcr02_rg.uprime = wcr02_rg.uprime';


wcr = wcr01_rg;
wcr.bnds_idx(1) = find_min_val_1d(wcr.vprime(:,1) , min(wcr.vprime(:,1)));
wcr.bnds_idx(3) = find_min_val_1d(wcr.vprime(:,1) , max(wcr.vprime(:,1)));
if wcr.bnds_idx(3) < wcr.bnds_idx(1)
    idx = wcr.bnds_idx(3):wcr.bnds_idx(1);
else
    idx = wcr.bnds_idx(1)-wcr.bnds_idx(3);
end
wcr.bnds_idx(2) = idx(find_min_val_1d(wcr.vprime(idx,1),0));
wcr01_rg = wcr;


wcr = wcr02_rg;
wcr.bnds_idx(1) = find_min_val_1d(wcr.vprime(:,1) , min(wcr.vprime(:,1)));
wcr.bnds_idx(3) = find_min_val_1d(wcr.vprime(:,1) , max(wcr.vprime(:,1)));
if wcr.bnds_idx(3) < wcr.bnds_idx(1)
    idx = wcr.bnds_idx(3):wcr.bnds_idx(1);
else
    idx = wcr.bnds_idx(1):wcr.bnds_idx(3);
end
wcr.bnds_idx(2) = idx(find_min_val_1d(wcr.vprime(idx,1),0));
wcr02_rg = wcr;
%% Velocities only
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
h = figure(1); clf

t0 = tiledlayout(2,1); % container tile
t_azimuthal = tiledlayout(t0,1,2); % azimuthal vel
t_along     = tiledlayout(t0,1,2); % along-transect vel

% t = tiledlayout(1,4); t.TileSpacing = 'tight'; t.Padding = 'none';

%%%%%%%%%%%%%%%%%%%%%%%
t_azimuthal.Layout.Tile = 1;
%%% SSH dd1
t_wcr1_azimuthal = nexttile(t_azimuthal);
wcr = wcr01_rg;

contourf(wcr.dist,wcr.depth(1:57),((wcr.vprime(:,1:57)))',64,'EdgeColor','none')

clim([-1.5 1.5]);
cmocean('balance','pivot',0)

xlim([-140 140])
xticks([-120:20:120])
xticklabels({'-120','','-80','','-40','','0','','40','','80','','120'})
yticks([0:200:1200]);
ylim([0 1250])
set(gca,'YDir','reverse','FontSize',11,'TickDir','both','XTickLabelRotation',0)
grid on

title('T1 (April 7-8)','FontSize',15,'FontWeight','normal')

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Across-transect velocity T2
t_wcr2_azimuthal = nexttile(t_azimuthal);
wcr = wcr02_rg;
contourf(wcr.dist,wcr.depth(1:57),((wcr.vprime(:,1:57)))',64,'EdgeColor','none')
% contourf(wcr.dist,wcr.depth(1:57),repmat(vel_barotropic,[1 57])',64,'EdgeColor','none')


clim([-1.5 1.5]);
cmocean('balance','pivot',0)

xlim([-140 140])
xticks([-120:20:120])
xticklabels({'-120','','-80','','-40','','0','','40','','80','','120'})
yticks([0:200:1200]);
ylim([0 1250])
set(gca,'YDir','reverse','FontSize',11,'TickDir','both','XTickLabelRotation',0)
grid on

% Labels etc
% xlabel([t_azimuthal],'Distance from WCR Center [km]','FontSize',13)
ylabel([t_azimuthal],'Depth [m]','FontSize',13)
cb_azimuthal = colorbar('FontSize',12,'Location','eastoutside');
ylabel(cb_azimuthal,'Azimuthal Velocity [m/s]','FontSize',12);
cb_azimuthal.Layout.Tile = 'east';
grid on
title('T2 (April 17)','FontSize',15,'FontWeight','normal')

% t_azimuthal.TileSpacing = 'tight';
% t_azimuthal.Padding = 'none';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Along-transect velocity T1

t_along.Layout.Tile = 2;
%%% SSH dd1
t_wcr1_along = nexttile(t_along);
wcr = wcr01_rg;
contourf(wcr.dist,wcr.depth(1:57),((wcr.uprime(:,1:57)))',64,'EdgeColor','none')
% contourf(wcr.dist,wcr.depth(1:57),repmat(vel_barotropic,[1 57])',64,'EdgeColor','none')

clim([-0.5 0.5]);
cmocean('balance','pivot',0)
xlim([-140 140])
xticks([-120:20:120])
xticklabels({'-120','','-80','','-40','','0','','40','','80','','120'})
yticks([0:200:1200]);
ylim([0 1250])
set(gca,'YDir','reverse','FontSize',11,'TickDir','both','XTickLabelRotation',0)
grid on

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Along-transect velocity T2
t_wcr2_along = nexttile(t_along);

wcr = wcr02_rg;
contourf(wcr.dist,wcr.depth(1:57),((wcr.uprime(:,1:57)))',64,'EdgeColor','none')

clim([-0.5 0.5]);
cmocean('balance','pivot',0)
xlim([-140 140])
xticks([-120:20:120])
xticklabels({'-120','','-80','','-40','','0','','40','','80','','120'})
yticks([0:200:1200]);
ylim([0 1250])
set(gca,'YDir','reverse','FontSize',11,'TickDir','both','XTickLabelRotation',0)
grid on

% Labels etc
xlabel([t_along],'Distance from WCR Center [km]','FontSize',13)
ylabel([t_along],'Depth [m]','FontSize',13)
cb_along = colorbar('FontSize',12,'ticks',[-0.5:0.2:0.5]);
ylabel(cb_along,'Along-transect Velocity [m/s]','FontSize',12);
cb_along.Layout.Tile = 'east';
grid on

t_along.TileSpacing = 'compact';
t_azimuthal.TileSpacing = 'compact';

t0.TileSpacing = 'tight'; t0.Padding = 'none';
set(gcf, 'Units', 'inches', 'Position', [0 0 9 4.5]);

% exportgraphics(h,strcat(figname,'.png'), ...
% Padding=0,Resolution=300)