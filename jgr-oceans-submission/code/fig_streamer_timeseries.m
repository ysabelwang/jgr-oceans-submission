% clear; close all; clc;
%%

load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_streamer.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/sst_l3_products/leo/sst_leo.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_ellipse.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/isobath.mat')


%% Streamer timeseries
figname = 'fig_streamer_timeseries';
% fig = figure('Units','pixels','Position', [1 1 1160 341]); clf
fig = figure(200); clf;
depth   = 50;
spd_max = 0.6;
spd_min = 0.2;
streamer_max    = depth*spd_max*wcr_streamer.width/1e6/2;
streamer_min    = depth*spd_min*wcr_streamer.width/1e6/2;
streamer_mean   = 0.5*(streamer_max + streamer_min);

RGB = orderedcolors("gem");
H = rgb2hex(RGB);
cyclone_patch_color     = RGB(1,:); %index 1
spiral_patch_color      = RGB(2,:); %index 2
gsnw_patch_color        = RGB(3,:); %index 3
wcr_patch_color         = RGB(4,:); %index 4
collision_patch_color   = RGB(5,:); %index 5



t = tiledlayout(2,1);
t.TileSpacing = 'compact';

nexttile(1)
scatter(wcr_streamer.time,wcr_streamer.width/1e3,15,'filled','MarkerFaceColor','k')
ylabel({'Width [km]'})
grid on
datetick('x','mmm')
xticks([datetime(2023,03,01):calmonths(1):datetime(2023,9,20)])
xlim([datetime(2023,03,15) datetime(2023,9,20)])
ylim([0 60])
yticks([0:10:60]); yticklabels({'0','','20','','40','','60'})

hold on
total_interaction_dates = 0;
dd = datetime(2023,03,26):days(1):datetime(2023,04,04);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,gsnw_patch_color,[]);
dd = datetime(2023,04,05):days(1):datetime(2023,04,20);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,05,01):days(1):datetime(2023,05,06);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,05,10):days(1):datetime(2023,05,12);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,05,13):days(1):datetime(2023,05,25);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,05,27):days(1):datetime(2023,06,05);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,collision_patch_color,[]);
dd = datetime(2023,06,06):days(1):datetime(2023,06,10);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,06,13):days(1):datetime(2023,06,16);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,06,17):days(1):datetime(2023,06,25);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,06,26):days(1):datetime(2023,06,30);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,collision_patch_color,[]);
dd = datetime(2023,07,02):days(1):datetime(2023,07,11);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,07,27):days(1):datetime(2023,07,30);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,wcr_patch_color,[]);
dd = datetime(2023,07,31):days(1):datetime(2023,08,04);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,08,05):days(1):datetime(2023,08,28);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,08,30):days(1):datetime(2023,09,04);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,spiral_patch_color,[]);
wcr_lifespan = length(datetime(2023,3,17):days(1):datetime(2023,9,15));
disp(['Total interaction dates: ' num2str(total_interaction_dates) ...
      ' out of ' num2str(wcr_lifespan) ...
      ' or ' num2str(100*total_interaction_dates/wcr_lifespan) '%'])
 
set(gca,'FontSize',12,'TickDir', 'in','XTickLabel',{''},'box','on')

nexttile(2)

errorbar(wcr_streamer.time, streamer_mean,...
        streamer_mean-streamer_min,streamer_max-streamer_mean,hours(zeros(size(streamer_mean))),hours(zeros(size(streamer_mean))),...
        'Color','k','LineStyle','none','CapSize',4,'LineWidth',0.9);
ylabel({'Instantaneous','transport [Sv]'})
% xlabel('Date in 2023')
grid on
set(gca,'FontSize',12,'TickDir', 'in')
% datetick('x','mmm')
xticks([datetime(2023,03,01):calmonths(1):datetime(2023,9,20)])
xlim([datetime(2023,03,15) datetime(2023,9,20)])
xticklabels({'Mar','Apr','May','Jun','Jul','Aug','Sep'});
ylim([0 0.9]); 
yticks([0:0.1:1]); yticklabels({'0','','0.2','','0.4','','0.6','','0.8'})

hold on


dd = datetime(2023,03,26):days(1):datetime(2023,04,04);
lgd_gsnw = patch_events(dd,gsnw_patch_color,[]);
dd = datetime(2023,04,05):days(1):datetime(2023,04,20);
lgd_cyclone = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,05,01):days(1):datetime(2023,05,06);
lgd_spiral = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,05,10):days(1):datetime(2023,05,12);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,05,13):days(1):datetime(2023,05,25);
[~] = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,05,27):days(1):datetime(2023,06,05);
lgd_collision = patch_events(dd,collision_patch_color,[]);
dd = datetime(2023,06,06):days(1):datetime(2023,06,10);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,06,13):days(1):datetime(2023,06,16);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,06,17):days(1):datetime(2023,06,25);
[~] = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,06,26):days(1):datetime(2023,06,30);
[~] = patch_events(dd,collision_patch_color,[]);
dd = datetime(2023,07,02):days(1):datetime(2023,07,11);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,07,27):days(1):datetime(2023,07,30);
lgd_wcr = patch_events(dd,wcr_patch_color,[]);
dd = datetime(2023,07,31):days(1):datetime(2023,08,04);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,08,05):days(1):datetime(2023,08,28);
[~] = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,08,30):days(1):datetime(2023,09,04);
[~] = patch_events(dd,spiral_patch_color,[]);

lgd = ...
    legend([lgd_cyclone lgd_gsnw lgd_spiral lgd_collision lgd_wcr], ...
        {'Slope Sea cyclone', ...
        'GS North Wall - no significant water exchange', ...
        'GS North Wall - spiral streamer formation', ...
        'GS North Wall - collision with crest', ...
        'Younger WCR'}, ...
    'NumColumns',3, 'box','off','FontSize',11, ...
    'Location','southoutside');
lgd.Title.String = 'Interactions between the WCR and the GS System';
lgd.Title.FontWeight = 'normal';
lgd.Title.FontSize   = 12;
set(gcf,'Units','inches','Position',[0 0 11 4],'Color','w');

exportgraphics(fig,strcat(figname,'.png'), ...
       Units="inches",Width=11,Height=4, ...
       Padding=0,Resolution=300)

%% Streamer timeseries with histogram of streamer widths
figname = 'fig_streamer_timeseries_histogram';
% fig = figure('Units','pixels','Position', [1 1 1160 341]); clf
fig = figure(201); clf;

t0 = tiledlayout(2,3); % container tile
% t = tiledlayout(1,4); t.TileSpacing = 'tight'; t.Padding = 'none';

%%%%%%%%%%%%%%%%%%%%%%%

t11 = nexttile(1,[1 2]);
scatter(wcr_streamer.time,wcr_streamer.width/1e3,15,'filled','MarkerFaceColor','k')
ylabel({'Width [km]'})
grid on
datetick('x','mmm')
xticks([datetime(2023,03,01):calmonths(1):datetime(2023,9,20)])
xlim([datetime(2023,03,15) datetime(2023,9,20)])
xticklabels({});
ylim([0 60])
yticks([0:10:60]); yticklabels({'0','','20','','40','','60'})

hold on
total_interaction_dates = 0;
dd = datetime(2023,03,26):days(1):datetime(2023,04,04);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,gsnw_patch_color,[]);
dd = datetime(2023,04,05):days(1):datetime(2023,04,20);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,05,01):days(1):datetime(2023,05,06);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,05,10):days(1):datetime(2023,05,12);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,05,13):days(1):datetime(2023,05,25);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,05,27):days(1):datetime(2023,06,05);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,collision_patch_color,[]);
dd = datetime(2023,06,06):days(1):datetime(2023,06,10);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,06,13):days(1):datetime(2023,06,16);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,06,17):days(1):datetime(2023,06,25);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,06,26):days(1):datetime(2023,06,30);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,collision_patch_color,[]);
dd = datetime(2023,07,02):days(1):datetime(2023,07,11);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,07,27):days(1):datetime(2023,07,30);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,wcr_patch_color,[]);
dd = datetime(2023,07,31):days(1):datetime(2023,08,04);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,08,05):days(1):datetime(2023,08,28);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,08,30):days(1):datetime(2023,09,04);
total_interaction_dates = total_interaction_dates + length(dd);
[~] = patch_events(dd,spiral_patch_color,[]);
wcr_lifespan = length(datetime(2023,3,17):days(1):datetime(2023,9,15));
disp(['Total interaction dates: ' num2str(total_interaction_dates) ...
      ' out of ' num2str(wcr_lifespan) ...
      ' or ' num2str(100*total_interaction_dates/wcr_lifespan) '%'])
 
set(gca,'FontSize',12,'TickDir', 'in','box','on')
ax = gca;
xax = ax.XAxis; % xax = get(ax,'XAxis'); 
set(xax,'TickDirection','both')


t21 = nexttile(4,[1 2]);

errorbar(wcr_streamer.time, streamer_mean,...
        streamer_mean-streamer_min,streamer_max-streamer_mean,hours(zeros(size(streamer_mean))),hours(zeros(size(streamer_mean))),...
        'Color','k','LineStyle','none','CapSize',4,'LineWidth',0.9);
ylabel({'Instantaneous','transport [Sv]'})
% xlabel('Date in 2023')
grid on
set(gca,'FontSize',12,'TickDir', 'in')
% datetick('x','mmm')
xticks([datetime(2023,03,01):calmonths(1):datetime(2023,9,20)])
xlim([datetime(2023,03,15) datetime(2023,9,20)])
xticklabels({'Mar','Apr','May','Jun','Jul','Aug','Sep'});
ylim([0 0.9]); 
yticks([0:0.1:1]); yticklabels({'0','','0.2','','0.4','','0.6','','0.8'})

ax = gca;
xax = ax.XAxis; % xax = get(ax,'XAxis'); 
set(xax,'TickDirection','both')
hold on


dd = datetime(2023,03,26):days(1):datetime(2023,04,04);
lgd_gsnw = patch_events(dd,gsnw_patch_color,[]);
dd = datetime(2023,04,05):days(1):datetime(2023,04,20);
lgd_cyclone = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,05,01):days(1):datetime(2023,05,06);
lgd_spiral = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,05,10):days(1):datetime(2023,05,12);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,05,13):days(1):datetime(2023,05,25);
[~] = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,05,27):days(1):datetime(2023,06,05);
lgd_collision = patch_events(dd,collision_patch_color,[]);
dd = datetime(2023,06,06):days(1):datetime(2023,06,10);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,06,13):days(1):datetime(2023,06,16);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,06,17):days(1):datetime(2023,06,25);
[~] = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,06,26):days(1):datetime(2023,06,30);
[~] = patch_events(dd,collision_patch_color,[]);
dd = datetime(2023,07,02):days(1):datetime(2023,07,11);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,07,27):days(1):datetime(2023,07,30);
lgd_wcr = patch_events(dd,wcr_patch_color,[]);
dd = datetime(2023,07,31):days(1):datetime(2023,08,04);
[~] = patch_events(dd,spiral_patch_color,[]);
dd = datetime(2023,08,05):days(1):datetime(2023,08,28);
[~] = patch_events(dd,cyclone_patch_color,[]);
dd = datetime(2023,08,30):days(1):datetime(2023,09,04);
[~] = patch_events(dd,spiral_patch_color,[]);




function [filled_patch] = patch_events(dd,color,label)
    hold on
    xpatch = [dd fliplr(dd)];
    ypatch = [-1000*ones(size(dd)) 1000*ones(size(dd))];
    filled_patch = fill(xpatch,ypatch,color,'linestyle','none','FaceAlpha',0.2);
    if ~isempty(label)
        hold on
        xline(dd(1),'-',label,'FontSize',8,'linewidth',0.05,'Color',color,'Alpha',0, ...
        'LabelOrientation','horizontal','LabelVerticalAlignment','top');
    else
        hold on
        xline(dd(1),'-','linewidth',0.6,'Color',color,'Alpha',0);

    end
end


t12 = nexttile(3,[2 1]);
histogram(wcr_streamer.width/1e3,"BinEdges",[0:5:60]);
ylabel('No. of Streamers');
xlabel('Streamer Width [km]')
xticks(0:10:60)
ylim([0 17]); yticks([0:2:17])
grid on
set(gca,'FontSize',12)

% ax = linkaxes([t11 t21]);
lgd = legend([lgd_gsnw lgd_spiral lgd_collision lgd_cyclone lgd_wcr], ...
        {'GS North Wall - no significant water exchange', ...
        'GS North Wall - spiral streamer formation', ...
        'GS North Wall - collision with crest', ...
        'Slope Sea cyclone', ...
        'Younger WCR'}, ...
    'NumColumns',3, 'box','off','FontSize',11);
lgd.Title.String = 'Interactions between the WCR and the GS System';
lgd.Title.FontWeight = 'normal';
lgd.Layout.Tile   = 'south';
lgd.Layout.TileSpan   = [1 3];
lgd.Title.FontSize   = 12;

set(gcf,'Units','inches','Position',[0 0 11 4],'Color','w');

t0.TileSpacing = "compact";
t0.Padding     = "compact";
exportgraphics(fig,strcat(figname,'.png'), ...
       Units="inches",Width=11,Height=4, ...
       Padding=0,Resolution=300)

%% Calculate average width for spiral streamer
dd = [datetime(2023,03,26):days(1):datetime(2023,04,04) ...
      datetime(2023,05,01):days(1):datetime(2023,05,06) ...
      datetime(2023,05,10):days(1):datetime(2023,05,12) ...
      datetime(2023,06,06):days(1):datetime(2023,06,10) ...
      datetime(2023,06,13):days(1):datetime(2023,06,16) ...
      datetime(2023,07,02):days(1):datetime(2023,07,11) ...
      datetime(2023,07,31):days(1):datetime(2023,08,04) ...
      datetime(2023,08,30):days(1):datetime(2023,09,04)];
idx = ismember(wcr_streamer.time,dd);
ave_transport_spiral = nanmean(wcr_streamer.width(idx))*50*0.2/1e6 %m3/s
ave_transport_spiral*seconds(days(365))