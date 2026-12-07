% clear; close all; clc
dir = '/Users/ywang/Documents/research/streamers/roms/';
fileName = [dir 'case48_total_volume.mat'];
load(fileName)

figname = '/Users/ywang/Documents/research/adcp_wcr/surface/figures_for_paper/fig_model_transport';
% total_transport.line1 = [[0 0] ; (total_flux.line1(2:end,:)-total_flux.line1(1:end-1,:))]/(12*60);
% total_transport.line2 = [[0 0] ; (total_flux.line2(2:end,:)-total_flux.line2(1:end-1,:))]/(12*60);
% total_transport.line3 = [[0 0] ; (total_flux.line3(2:end,:)-total_flux.line3(1:end-1,:))]/(12*60);
%%

time = datetime(2006,1,1,0,0,0):hours(12):datetime(2006,1,5,12,0,0);
% time = time(1):hours(12):time(length(total_flux.line1(:,1)));
% Make an array for the xticklabels
xticklabels_hold = NaN(length(time),1);
xticklabels_hold(1:2:end) = 1:round(length(time)/2);
xticklabels_str = char;
for tind = 1:length(xticklabels_hold)
    if mod(tind,2) ~= 0 % for odd indices, add the day
        xticklabels_str{tind} = char(strcat('Day',{' '},num2str(xticklabels_hold(tind))));
    else
        xticklabels_str{tind} = '';
    end
end


h = figure(100); clf
RGB = orderedcolors("gem");
t = tiledlayout(2,1);

% Delrho 50


% Line 1
t1 = nexttile(1);
bar(time,total_flux.line1(1:10,1:2)/1e6,'EdgeColor','none')
grid on
datetick('x','mmm dd')
set(gca,'FontSize',11,'TickDir','both')
yticks(0:0.1:0.5);
ylim([0 0.45])
text(time(1)-hours(9),0.38-0.03,'Line 1','FontSize',20,'Color','r')
xticks(time)
xticklabels(xticklabels_str)
xlim([time(1)-hours(12) datetime(2006,1,6,0,0,0)])
xticklabels({})

% Line 3
t3 = nexttile(2);
bar(time,total_flux.line3(1:10,1:2)/1e6,'EdgeColor','none')
grid on
datetick('x','mmm dd')
% title('Line 3','FontWeight','normal')
set(gca,'FontSize',11,'TickDir','both')
yticks(0:0.05:0.15);
ylim([0 0.15])
text(time(1)-hours(9),0.15*0.38/0.45-0.01,'Line 2','FontSize',20,'Color','b')
xticks(time)
xticklabels(xticklabels_str)
xlim([time(1)-hours(12) datetime(2006,1,6,0,0,0)])
xticklabels({'12 AM','12 PM','12 AM','12 PM','12 AM','12 PM','12 AM','12 PM','12 AM','12 PM'});

ylabel(t,{'Instantaneous Transport [Sv]'})
% lgd = legend([p_5 p_10],{'\Delta\rho=-0.5','\Delta\rho=-1.0'},'NumColumns',2);
% lgd.Layout.Tile = 'south';

lgd = legend({'\Delta\rho = -0.5 (less buoyant)','\Delta\rho = -1.0 (more buoyant)'}, ...
    'NumColumns',2);
lgd.Layout.Tile = 'south';

set(gcf,'Units','inches','Position',[0 0 9.1354 3.2],'Color','w');

t0.TileSpacing = "tight";
t0.Padding     = "none";
exportgraphics(h,strcat(figname,'.png'), ...
       Units="inches",...
       Padding=0,Resolution=300)