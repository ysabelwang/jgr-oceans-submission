% Plot the x-section of the WCR from the 300kHz ADCP
clear; close all; clc;
%% Load
cd('/Users/ywang/Documents/research/adcp_wcr/surface/figures_for_paper')
load('/Users/ywang/Documents/research/adcp_wcr/wcr01_300/wcr01_300.mat');
load('/Users/ywang/Documents/research/adcp_wcr/wcr01_300/wcr01_300_underway.mat');
load('/Users/ywang/Documents/research/adcp_wcr/wcr02_300/wcr02_300.mat');
load('/Users/ywang/Documents/research/adcp_wcr/wcr02_300/wcr02_300_underway.mat');
%%
wcr_underway = wcr01_300_underway;
wcr = wcr01_300;
salt_min = 34;
figname = 'fig_wcr01_streamer_xsection';
%%
figure(1); clf;
plot(wcr_underway.dist,wcr_underway.sbe45s)
% idx = intersect(find(wcr_underway.sbe45s <= 34.5),find(wcr_underway.dist > 0));
% breaks = find(diff([NaN, idx', NaN]) ~= 1);
% idx(idx<idx(breaks(2))) = [];
% breaks = find(diff(idx) ~= 1);
% idx = idx(1):idx(breaks);
idx = intersect(find_min_val_1d(wcr_underway.dist,wcr.dist(wcr.streamer_idx(1))):find_min_val_1d(wcr_underway.dist,wcr.dist(wcr.streamer_idx(end))), ...
                find(wcr_underway.sbe45s <= salt_min));
hold on;
scatter(wcr_underway.dist(idx),wcr_underway.sbe45s(idx),10,'filled')
%% Get the equivalent locations in the ADCP
% if wcr_underway.dist(idx(1)) < wcr_underway.dist(idx(end))
    idx_adcp = find_min_val_1d(wcr.dist,wcr_underway.dist(idx(1))):find_min_val_1d(wcr.dist,wcr_underway.dist(idx(end)));
% else
%     idx_adcp = find_min_val_1d(wcr.dist,wcr_underway.dist(idx(end)));
% end
zmax = find_min_val_1d(wcr.depth,50);
streamer_vel = nanmean(nanmean(wcr.vprime(idx_adcp,zmax)));
RGB = orderedcolors("gem");

h = figure(2); clf;
t = tiledlayout(7,3);

nexttile([1 2])
xline(0,'-','Color',[0.2 0.2 0.2],'LineWidth',0.5)
hold on
yline(salt_min,'--',strcat('Streamer salinity =',{' '},num2str(salt_min)), ...
    'LabelHorizontalAlignment','center','LabelVerticalAlignment','bottom')
plot(wcr_underway.dist,wcr_underway.sbe45s,'LineWidth',0.8,'Color',RGB(1,:))
% hold on;
% scatter(wcr_underway.dist(idx),wcr_underway.sbe45s(idx),2,'filled','MarkerFaceColor',RGB(1,:))
xline(wcr.dist(idx_adcp(1)),'-','LineWidth',2,'Color','red','Alpha',0.6)
xline(wcr.dist(idx_adcp(end)),'-','LineWidth',2,'Color','red','Alpha',0.6)
% yticks([32:1:37]);
ylim([31.5 37])
xticklabels({''})
xlim([-145 145])
xticks([-150:25:150])
ylabel('Salinity')
set(gca,'FontSize',10)
grid on
ax = gca; ax.XAxis.TickDirection = 'both';

nexttile([1 2])
xline(0,'-','Color',[0.2 0.2 0.2],'LineWidth',0.5)
hold on
plot(wcr_underway.dist,wcr_underway.sbe45t,'LineWidth',0.8,'Color',RGB(1,:))
% hold on;
% scatter(wcr_underway.dist(idx),wcr_underway.sbe45t(idx),2,'filled','MarkerFaceColor',RGB(1,:))
xline(wcr.dist(idx_adcp(1)),'-','LineWidth',2,'Color','red','Alpha',0.6)
xline(wcr.dist(idx_adcp(end)),'-','LineWidth',2,'Color','red','Alpha',0.6)
ylim([6 22])
xticklabels({''})
xlim([-145 145])
xticks([-150:25:150])
ylabel('Temp [\circC]')
set(gca,'FontSize',10)
grid on
ax = gca; ax.XAxis.TickDirection = 'both';

nexttile([3 2])
xline(0,'-','Color',[0.2 0.2 0.2],'LineWidth',0.5)
hold on
contourf(wcr.dist,wcr.depth,wcr.vprime',[-1.5:0.1:1.5],'EdgeColor','none');
% hold on
% contourf(wcr.dist(idx_adcp),wcr.depth,wcr.vprime(idx_adcp,:)',[-1.5:0.1:1.5],'EdgeColor','none')
hold on
[cc,hh] = contour(wcr.dist,wcr.depth,wcr.vprime',[-1 -1],'Color','w','LineWidth',0.6,'ShowText','on');
clabel(cc,hh,'FontSize',10,'Color','w','FontName','Helvetica');
hold on
contour(wcr.dist(idx_adcp,:),wcr.depth,wcr.vprime(idx_adcp,:)',[-0.5 -0.1],'Color','k','LineWidth',0.6,'ShowText','on')
clim([-1.5 1.5])
cmocean('balance','pivot',0)
ylim([10 53])
ylabel('Depth [m]')
cb = colorbar('Location','eastoutside','FontSize',10);
ylabel(cb,'Azimuthal Velocity [m/s]','FontSize',10)
xline(wcr.dist(idx_adcp(1)),'-','LineWidth',2,'Color','red','Alpha',0.6)
xline(wcr.dist(idx_adcp(end)),'-','LineWidth',2,'Color','red','Alpha',0.6)
xline(0,'-','Color',[0.2 0.2 0.2],'LineWidth',0.5)
hold on
grid on
set(gca,'YDir','reverse','Layer','top','FontSize',10)
xlim([-145 145])
xticks([-150:25:150])
xticklabels({''})
ax = gca; ax.XAxis.TickDirection = 'both';

t_per_depth = nexttile([2 2]);
xline(0,'-','Color',[0.2 0.2 0.2],'LineWidth',0.5)
yline(0,'-','Color',[0.2 0.2 0.2],'LineWidth',0.5)
hold on
colors = cmocean('deep',(length(1:zmax)-1));
for ii = length(colors):-1:1
    plot(wcr.dist,wcr.vprime(:,ii),'Color',colors(ii,:),'LineWidth',0.2);
    hold on
    plot(wcr.dist(idx_adcp),wcr.vprime(idx_adcp,ii),'Color',colors(ii,:),'LineWidth',0.6);
end
colormap(t_per_depth,(colors));
colorbar
cb = colorbar('Ticks',[0:0.2:1],'TickLabels',{'0','10','20','30','40','50'},'FontSize',10);
ylabel(cb,'Depth [m]','FontSize',10);
xline(wcr.dist(idx_adcp(1)),'-','LineWidth',2,'Color','red','Alpha',0.6)
xline(wcr.dist(idx_adcp(end)),'-','LineWidth',2,'Color','red','Alpha',0.6)
grid on
yticks([-1.5:0.5:1.5])
ylim([-1.5 1.5]); %yticklabels({'-1.5','','-1','','-0.5','','0','','0.5','','1.0','','1.5'})
ylabel('Azimuthal Velocity [m/s]')
xlim([-145 145])
xticks([-150:25:150])
strarray = num2str([-150:25:150]');
for ii = 2:2:length(strarray)
    strarray(ii,:) = '    ';
end
xticklabels(strarray)
xlabel('Distance from WCR center [km]')
set(gca,'FontSize',10)
ax = gca; ax.XAxis.TickDirection = 'both';

t_per_dist = nexttile([7 1]);
colors = abyss(length(idx_adcp));
for ii = 1:length(colors)
    plot(wcr.vprime(idx_adcp(ii),:),wcr.depth,'Color',colors(ii,:),'LineWidth',0.6);
    hold on
end
colormap(t_per_dist,(colors));

cb = colorbar('FontSize',10,'Ticks',[0:0.2:1],'TickLabels',num2str(floor(linspace(wcr.dist(idx_adcp(1)),wcr.dist(idx_adcp(end)),length(0:0.2:1)))'));
ylabel(cb,'Distance from WCR Center [km]','FontSize',10)

plot(nanmean(wcr.vprime(idx_adcp,:)),wcr.depth,'LineWidth',3,'color','red')

% text(nanmean(wcr.vprime(idx_adcp,1)),5,)
ylim([10 53])
ylabel('Depth [m]')
xlabel('Azimuthal Velocity [m/s]')
grid on
set(gca,'YDir','reverse','FontSize',10)
str = strcat('$v_{streamer}=',num2str(round(100*streamer_vel)),{'$ '},'cm/s');
title(t_per_dist,str,'FontSize',12,'Interpreter','latex','Color','red','FontWeight','normal');



t.TileSpacing = 'compact';

set(gcf,'Units','inches','Position',[0 0 10 6.5],'Color','w');
exportgraphics(h,strcat(figname,'.png'), ...
       Units="inches",Width=10,Height=6.5, ...
       Padding=0,Resolution=300)