%% Load data
dirName     = '/Users/ywang/Documents/research/adcp_wcr/surface/figures_for_paper/';
fileName    = 'sbfront_grd.mat';
load([dirName fileName]);
%%
dirName = '/Users/ywang/Documents/research/adcp_wcr/surface/figures_for_paper/';
load([dirName 'sbfront_grd.mat']);
fileName    = 'sbfront_his_delrho100_case48.mat';
load([dirName fileName])
sbfront100  = data;
clear data;
fileName    = 'sbfront_his_delrho50_case48.mat';
load([dirName fileName])
sbfront050  = data;
clear data;

%%% Save the WCR dye into the original structs
fileName    = 'sbfront_his_delrho100_case48_dye_wcr.mat';
load([dirName fileName])
sbfront100.dye_wcr = data.dye_wcr;
clear data;

%%
grdfile     = '/Users/ywang/Documents/research/roms/make_nc/sbfront_3d_grid_i4.nc'; 
ng          = roms_get_grid(grdfile);

z_r = grd.z_r;
z_v = grd.z_v;

xx = ng.lon_rho(1,:)/1e3; 
yy = ng.lat_rho(:,1)/1e3; 
xx_v = ng.lon_v(1,:)/1e3;
yy_v = ng.lat_v(:,1)/1e3;
% Get all in terms of dist from the initial WCR center and from the coast
xx_v = xx_v - xx(1,601);
yy_v = yy_v - yy(end,1); 
xx = xx - xx(1,601); 
yy = yy - yy(end,1); 

xrange = 201:1001;
yrange = 34:593;
% yy_ind = [294 99];
yy_ind = [find_min_val_1d(yy,-200) find_min_val_1d(yy,-300)];

xrange_v = find_min_val_1d(xx_v,xx(xrange(1))):find_min_val_1d(xx_v,xx(xrange(end)));
yrange_v = find_min_val_1d(yy_v,yy(yrange(1))):find_min_val_1d(yy_v,yy(yrange(end)));
yy_ind_v = [find_min_val_1d(yy_v,yy(yy_ind(1))) ...
            find_min_val_1d(yy_v,yy(yy_ind(end)))];
%% Delrho=1
cmap = flipud(cmocean('haline'));

xline_line1 = [55 105];
xline_line2 = [55 105];
for delrho = 100
    if delrho == 50
        data = sbfront050;
    elseif delrho == 100
        data = sbfront100;
    end
    saveName = ['fig_model_ysection_' num2str(delrho)];

    h = figure(507); clf;
    t = tiledlayout(3,4);
    
    
    for tind = 2:2:8
        nexttile(tind/2)
        p = pcolor(xx,yy,(squeeze(data.dye_shelf(tind,60,:,:))),'EdgeColor','none');
        clim([0 1]);
        hold on; 
        wcr_dye = squeeze(data.dye_wcr(tind,60,:,:)); 
        
        contour(xx,yy,wcr_dye,[0.5 0.5],'color','m','ShowText','off','linewidth',0.8);
        
        cmap = flipud(cmocean('haline'));
        colormap(cmap);
        % hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
        % hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
        plot([xline_line1(1) xline_line1(end)],[yy(yy_ind(1)) yy(yy_ind(1))],'r','LineWidth',1.4)
        hold on
        plot([xline_line2(1) xline_line2(end)],[yy(yy_ind(2)) yy(yy_ind(2))],'b','LineWidth',1.4)
    
        if tind/2 == 1
            ylabel('Distance from coast [km]','FontSize',12)
        end
        
        axis equal
        xlim([-120 120]); %xticks([-100:50:100]); xticklabels({'-100','','0','','100'})
        ylim([-355 -150]); 
        if tind/2 ~= 1
            yticklabels({})
        end
        grid on
        set(gca,'layer','top','FontSize',11,'TickDir','both');
        title(['Day ' num2str(tind/2)],'FontWeight','normal','FontSize',15)
    end
    % For the cross-sections
    line_ind = 1;
    for tind = 2:2:8
        nexttile(tind/2+4)
    
        wcr_dye_xz = squeeze(data.dye_wcr(tind,:,yy_ind(line_ind),:)); 
        [c05_xz,~] = contour(xx,z_r(:,yy_ind(line_ind),601),wcr_dye_xz,[0.5 0.5],'color','m','ShowText','off','linewidth',0.8);
        
    
        pcolor(xx(xrange),squeeze(z_r(:,yy_ind(line_ind),xrange)),...
               squeeze(data.dye_shelf(tind,:,yy_ind(line_ind),xrange)),'EdgeColor','none');
        % shading interp
        colormap(cmap)
    
        clim([0 1])
    
        x_v_contour = repmat(xx_v(xrange_v),[60,1]);
        mask_shelf_tracer = squeeze(data.dye_shelf(tind,:,yy_ind(line_ind),xrange));
        mask_shelf_tracer(mask_shelf_tracer == 0) = NaN;
        hold on
        [cc,hh] = contour(x_v_contour,squeeze(z_v(:,yy_ind_v(line_ind),xrange_v)),...
                          abs(100*squeeze(data.v(tind,:,yy_ind_v(line_ind),xrange_v)) .* mask_shelf_tracer),...
                          [5 5],'-','LineWidth',0.6,'Color','k','ShowText','off');
        % clabel(cc,hh,'Color','k','FontSize',12,'LabelSpacing',1000)
        hold on
        [cc,hh] = contour(x_v_contour,squeeze(z_v(:,yy_ind_v(line_ind),xrange_v)),...
                          abs(100*squeeze(data.v(tind,:,yy_ind_v(line_ind),xrange_v)) .* mask_shelf_tracer),...
                          [20 20],'--','Color','w','LineWidth',1,'ShowText','off');
        % clabel(cc,hh,'Color','k','FontSize',12,'LabelSpacing',1000)
        [cc,hh] = contour(x_v_contour,squeeze(z_v(:,yy_ind_v(line_ind),xrange_v)),...
                          abs(100*squeeze(data.v(tind,:,yy_ind_v(line_ind),xrange_v)) .* mask_shelf_tracer),...
                          [30 30],'Color','w','LineWidth',1,'ShowText','off');
        % clabel(cc,hh,'Color','w','LineWidth',1,'FontSize',12,'LabelSpacing',1000)
    
        xlim([xline_line1(1) xline_line1(2)]);
        ylim([-65 0]);
    
        if tind/2 == 1
            ylabel('Depth [m]','FontSize',12)
        else
            yticklabels({});
        end
    
        hAxis = gca;
        % Add a red line to show it's one of the lines
        hold on
        if line_ind == 1
            yline(hAxis.YLim(end),'r','LineWidth',2)
            yline(hAxis.YLim(1),'r','LineWidth',1.5)
        elseif line_ind == 2
            yline(hAxis.YLim(end),'b','LineWidth',2)
            yline(hAxis.YLim(1),'b','LineWidth',1.5)
        end
    
        grid on
        set(gca,'Layer','top','TickDir','both','FontSize',11)
        
        
    end
    
    line_ind = 2;
    for tind = 2:2:8
        nexttile(tind/2+8)
    
        
        %%% WCR contour on x-z plane
        wcr_dye_xz = squeeze(data.dye_wcr(tind,:,yy_ind(line_ind),:)); 
        [c05_xz,~] = contour(xx,z_r(:,yy_ind(line_ind),601),wcr_dye_xz,[0.5 0.5],'color','m','ShowText','off','linewidth',0.8);
        
    
        pcolor(xx(xrange),squeeze(z_r(:,yy_ind(line_ind),xrange)),...
               squeeze(data.dye_shelf(tind,:,yy_ind(line_ind),xrange)),'EdgeColor','none');
        % shading interp
        colormap(cmap)
    
        clim([0 1])
    
        x_v_contour = repmat(xx_v(xrange_v),[60,1]);
        mask_shelf_tracer = squeeze(data.dye_shelf(tind,:,yy_ind(line_ind),xrange));
        mask_shelf_tracer(mask_shelf_tracer == 0) = NaN;
        hold on
        hold on
        [cc,hh] = contour(x_v_contour,squeeze(z_v(:,yy_ind_v(line_ind),xrange_v)),...
                          abs(100*squeeze(data.v(tind,:,yy_ind_v(line_ind),xrange_v)) .* mask_shelf_tracer),...
                          [5 5],'-','LineWidth',0.6,'Color','k','ShowText','off');
        % clabel(cc,hh,'Color','k','FontSize',12,'LabelSpacing',1000)
        hold on
        [cc,hh] = contour(x_v_contour,squeeze(z_v(:,yy_ind_v(line_ind),xrange_v)),...
                          abs(100*squeeze(data.v(tind,:,yy_ind_v(line_ind),xrange_v)) .* mask_shelf_tracer),...
                          [20 20],'--','Color','w','LineWidth',1,'ShowText','off');
        % clabel(cc,hh,'Color','k','FontSize',12,'LabelSpacing',1000)
        [cc,hh] = contour(x_v_contour,squeeze(z_v(:,yy_ind_v(line_ind),xrange_v)),...
                          abs(100*squeeze(data.v(tind,:,yy_ind_v(line_ind),xrange_v)) .* mask_shelf_tracer),...
                          [30 30],'Color','w','LineWidth',1,'ShowText','off');
        % clabel(cc,hh,'Color','w','LineWidth',1,'FontSize',12,'LabelSpacing',1000)
    
        xlim([xline_line2(1) xline_line2(2)]);
        ylim([-65 0]);
    
        if tind/2 == 1
            ylabel('Depth [m]','FontSize',12)
        else
            yticklabels({});
        end
    
        hAxis = gca;
        % Add a red line to show it's one of the lines
        hold on
        if line_ind == 1
            yline(hAxis.YLim(end),'r','LineWidth',2)
            yline(hAxis.YLim(1),'r','LineWidth',1.5)
        elseif line_ind == 2
            yline(hAxis.YLim(end),'b','LineWidth',2)
            yline(hAxis.YLim(1),'b','LineWidth',1.5)
        end
    
        grid on
        set(gca,'Layer','top','TickDir','both','FontSize',11)
        
        
    end
    cb = colorbar;
    cb.FontSize = 11;
    ylabel(cb,'Shelf Tracer Conc [kg/m^3]','FontSize',12);
    cb.Layout.Tile = 'east';
    
    xlabel(t,'Distance from WCR center [km]','FontSize',12)
    
    % if delrho == 50
    %     ylabel(t,['\Delta\rho = ',num2str(delrho) ' (less buoyant)'],'FontSize',12)
    % else
    %     ylabel(t,['\Delta\rho = ',num2str(delrho) ' (more buoyant)'],'FontSize',12)
    % end
    
    t.TileSpacing = 'compact';
    set(gcf,'Units','inches','Position',[0 1.9271 8.5938 5.5625])
    exportgraphics(h,strcat(saveName,'.png'),Padding=0,Resolution=300)
end

%% Delrho=0.5
cmap = flipud(cmocean('haline'));

xline_line1 = [55 105];
xline_line2 = [55 105];
for delrho = 50
    if delrho == 50
        data = sbfront050;
    elseif delrho == 100
        data = sbfront100;
    end
    saveName = ['fig_model_ysection_' num2str(delrho)];

    h = figure(507); clf;
    t = tiledlayout(2,4);
    
    
    for tind = 2:2:8
        nexttile(tind/2)
        p = pcolor(xx,yy,(squeeze(data.dye_shelf(tind,60,:,:))),'EdgeColor','none');
        clim([0 1]);
        hold on; 
        wcr_dye = squeeze(data.dye_wcr(tind,60,:,:)); 
        
        contour(xx,yy,wcr_dye,[0.5 0.5],'color','m','ShowText','off','linewidth',0.8);
        
        cmap = flipud(cmocean('haline'));
        colormap(cmap);
        % hold on; yline(yy(yy_ind(1)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
        % hold on; yline(yy(yy_ind(2)),'k--','LineWidth',1.1,'LabelVerticalAlignment','middle','FontSize',12)
        plot([xline_line1(1) xline_line1(end)],[yy(yy_ind(1)) yy(yy_ind(1))],'r','LineWidth',1.4)
        hold on
        plot([xline_line2(1) xline_line2(end)],[yy(yy_ind(2)) yy(yy_ind(2))],'b','LineWidth',1.4)
    
        if tind/2 == 1
            ylabel('Distance from coast [km]','FontSize',12)
        end
        
        axis equal
        xlim([-120 120]); %xticks([-100:50:100]); xticklabels({'-100','','0','','100'})
        ylim([-355 -150]); 
        if tind/2 ~= 1
            yticklabels({})
        end
        grid on
        set(gca,'layer','top','FontSize',11,'TickDir','both');
        title(['Day ' num2str(tind/2)],'FontWeight','normal','FontSize',15)
    end
    % For the cross-sections
    line_ind = 1;
    for tind = 2:2:8
        nexttile(tind/2+4)
    
        wcr_dye_xz = squeeze(data.dye_wcr(tind,:,yy_ind(line_ind),:)); 
        [c05_xz,~] = contour(xx,z_r(:,yy_ind(line_ind),601),wcr_dye_xz,[0.5 0.5],'color','m','ShowText','off','linewidth',0.8);
        
    
        pcolor(xx(xrange),squeeze(z_r(:,yy_ind(line_ind),xrange)),...
               squeeze(data.dye_shelf(tind,:,yy_ind(line_ind),xrange)),'EdgeColor','none');
        % shading interp
        colormap(cmap)
    
        clim([0 1])
    
        x_v_contour = repmat(xx_v(xrange_v),[60,1]);
        mask_shelf_tracer = squeeze(data.dye_shelf(tind,:,yy_ind(line_ind),xrange));
        mask_shelf_tracer(mask_shelf_tracer == 0) = NaN;
        hold on
        [cc,hh] = contour(x_v_contour,squeeze(z_v(:,yy_ind_v(line_ind),xrange_v)),...
                          abs(100*squeeze(data.v(tind,:,yy_ind_v(line_ind),xrange_v)) .* mask_shelf_tracer),...
                          [5 5],'-','LineWidth',0.6,'Color','k','ShowText','off');
        % clabel(cc,hh,'Color','k','FontSize',12,'LabelSpacing',1000)
        hold on
        [cc,hh] = contour(x_v_contour,squeeze(z_v(:,yy_ind_v(line_ind),xrange_v)),...
                          abs(100*squeeze(data.v(tind,:,yy_ind_v(line_ind),xrange_v)) .* mask_shelf_tracer),...
                          [20 20],'--','Color','w','LineWidth',1,'ShowText','off');
        % clabel(cc,hh,'Color','k','FontSize',12,'LabelSpacing',1000)
        [cc,hh] = contour(x_v_contour,squeeze(z_v(:,yy_ind_v(line_ind),xrange_v)),...
                          abs(100*squeeze(data.v(tind,:,yy_ind_v(line_ind),xrange_v)) .* mask_shelf_tracer),...
                          [30 30],'Color','w','LineWidth',1,'ShowText','off');
        % clabel(cc,hh,'Color','w','LineWidth',1,'FontSize',12,'LabelSpacing',1000)
    
        xlim([xline_line1(1) xline_line1(2)]);
        ylim([-65 0]);
    
        if tind/2 == 1
            ylabel('Depth [m]','FontSize',12)
        else
            yticklabels({});
        end
    
        hAxis = gca;
        % Add a red line to show it's one of the lines
        hold on
        if line_ind == 1
            yline(hAxis.YLim(end),'r','LineWidth',2)
            yline(hAxis.YLim(1),'r','LineWidth',1.5)
        elseif line_ind == 2
            yline(hAxis.YLim(end),'b','LineWidth',2)
            yline(hAxis.YLim(1),'b','LineWidth',1.5)
        end
    
        grid on
        set(gca,'Layer','top','TickDir','both','FontSize',11)
        
        
    end
    
    % line_ind = 2;
    % for tind = 2:2:8
    %     nexttile(tind/2+8)
    % 
    % 
    %     %%% WCR contour on x-z plane
    %     wcr_dye_xz = squeeze(data.dye_wcr(tind,:,yy_ind(line_ind),:)); 
    %     [c05_xz,~] = contour(xx,z_r(:,yy_ind(line_ind),601),wcr_dye_xz,[0.5 0.5],'color','m','ShowText','off','linewidth',0.8);
    % 
    % 
    %     pcolor(xx(xrange),squeeze(z_r(:,yy_ind(line_ind),xrange)),...
    %            squeeze(data.dye_shelf(tind,:,yy_ind(line_ind),xrange)),'EdgeColor','none');
    %     % shading interp
    %     colormap(cmap)
    % 
    %     clim([0 1])
    % 
    %     x_v_contour = repmat(xx_v(xrange_v),[60,1]);
    %     mask_shelf_tracer = squeeze(data.dye_shelf(tind,:,yy_ind(line_ind),xrange));
    %     mask_shelf_tracer(mask_shelf_tracer == 0) = NaN;
    %     hold on
    %     hold on
    %     [cc,hh] = contour(x_v_contour,squeeze(z_v(:,yy_ind_v(line_ind),xrange_v)),...
    %                       abs(100*squeeze(data.v(tind,:,yy_ind_v(line_ind),xrange_v)) .* mask_shelf_tracer),...
    %                       [5 5],'-','LineWidth',0.6,'Color','k','ShowText','off');
    %     % clabel(cc,hh,'Color','k','FontSize',12,'LabelSpacing',1000)
    %     hold on
    %     [cc,hh] = contour(x_v_contour,squeeze(z_v(:,yy_ind_v(line_ind),xrange_v)),...
    %                       abs(100*squeeze(data.v(tind,:,yy_ind_v(line_ind),xrange_v)) .* mask_shelf_tracer),...
    %                       [20 20],'--','Color','w','LineWidth',1,'ShowText','off');
    %     % clabel(cc,hh,'Color','k','FontSize',12,'LabelSpacing',1000)
    %     [cc,hh] = contour(x_v_contour,squeeze(z_v(:,yy_ind_v(line_ind),xrange_v)),...
    %                       abs(100*squeeze(data.v(tind,:,yy_ind_v(line_ind),xrange_v)) .* mask_shelf_tracer),...
    %                       [30 30],'Color','w','LineWidth',1,'ShowText','off');
    %     % clabel(cc,hh,'Color','w','LineWidth',1,'FontSize',12,'LabelSpacing',1000)
    % 
    %     xlim([xline_line2(1) xline_line2(2)]);
    %     ylim([-65 0]);
    % 
    %     if tind/2 == 1
    %         ylabel('Depth [m]','FontSize',12)
    %     else
    %         yticklabels({});
    %     end
    % 
    %     hAxis = gca;
    %     % Add a red line to show it's one of the lines
    %     hold on
    %     if line_ind == 1
    %         yline(hAxis.YLim(end),'r','LineWidth',2)
    %         yline(hAxis.YLim(1),'r','LineWidth',1.5)
    %     elseif line_ind == 2
    %         yline(hAxis.YLim(end),'b','LineWidth',2)
    %         yline(hAxis.YLim(1),'b','LineWidth',1.5)
    %     end
    % 
    %     grid on
    %     set(gca,'Layer','top','TickDir','both','FontSize',11)
    % 
    % 
    % end
    cb = colorbar;
    cb.FontSize = 11;
    ylabel(cb,'Shelf Tracer Conc [kg/m^3]','FontSize',12);
    cb.Layout.Tile = 'east';
    
    xlabel(t,'Distance from WCR center [km]','FontSize',12)
    
    % if delrho == 50
    %     ylabel(t,['\Delta\rho = ',num2str(delrho) ' (less buoyant)'],'FontSize',12)
    % else
    %     ylabel(t,['\Delta\rho = ',num2str(delrho) ' (more buoyant)'],'FontSize',12)
    % end
    
    t.TileSpacing = 'compact';
    set(gcf,'Units','inches','Position',[0 1.9271 8.5938 2*5.5625/3])
    exportgraphics(h,strcat(saveName,'.png'),Padding=0,Resolution=300)
end

    
%% Calculate widths and depth
tracer_limit = 0.1;

%%% Width
data = sbfront050;
width_50 = zeros(2,8);
for line_ind = 1:2
    for tind = 1:1:8
        sfc_tracer_50 = squeeze(data.dye_shelf(tind,60,yy_ind(line_ind),:));
        sfc_tracer_50(sfc_tracer_50>=tracer_limit) = 1;
        sfc_tracer_50(sfc_tracer_50<tracer_limit) = 0;
        idx = find(sfc_tracer_50 == 1);
        if ~isempty(idx)
            width_50(line_ind,tind) = xx(idx(end))-xx(idx(1));
        end
        
        
    end
end

data = sbfront100; delrho  = 100;

width_100 = zeros(2,8);
for line_ind = 1:2
    for tind = 1:1:8
        sfc_tracer_50 = squeeze(data.dye_shelf(tind,60,yy_ind(line_ind),:));
        sfc_tracer_50(sfc_tracer_50>=tracer_limit) = 1;
        sfc_tracer_50(sfc_tracer_50<tracer_limit) = 0;
        idx = find(sfc_tracer_50 == 1);
        if ~isempty(idx)
            width_100(line_ind,tind) = xx(idx(end))-xx(idx(1));
        end
        
        
    end
end

%%% Depths
data = sbfront050;
depth_50 = zeros(2,8);
for line_ind = 1:2
    for tind = 1:1:8
        z_tracer_50 = squeeze(data.dye_shelf(tind,:,yy_ind(line_ind),:));
        z_tracer_50(z_tracer_50 >= tracer_limit) = 1;
        z_tracer_50(z_tracer_50 <  tracer_limit) = 0;
        for zind = 1:60
            if sum(z_tracer_50(zind,:)) >= 1
                depth_50(line_ind,tind) = squeeze(z_r(zind,yy_ind(line_ind),601));
                break
            end
        end
    end
end


data = sbfront100;
depth_100 = zeros(2,8);
for line_ind = 1:2
    for tind = 1:1:8
        z_tracer_100 = squeeze(data.dye_shelf(tind,:,yy_ind(line_ind),:));
        z_tracer_100(z_tracer_100 >= tracer_limit) = 1;
        z_tracer_100(z_tracer_100 <  tracer_limit) = 0;
        for zind = 1:60
            if sum(z_tracer_100(zind,:)) >= 1
                depth_100(line_ind,tind) = squeeze(z_r(zind,yy_ind(line_ind),601));
                break
            end
        end
    end
end

%% Calculate average velocity

x_v_contour = repmat(xx_v(xrange_v),[60,1]);

data = sbfront100;
vel_100 = zeros(2,8);
for line_ind = 1:2
    for tind = 1:1:8
        mask_shelf_tracer = squeeze(data.dye_shelf(tind,:,yy_ind(line_ind),xrange));
        mask_shelf_tracer(mask_shelf_tracer < tracer_limit) = NaN;
        vel_masked = abs(100*squeeze(data.v(tind,:,yy_ind_v(line_ind),xrange_v)) .* mask_shelf_tracer);

        vel_100(line_ind,tind) = nanmean(nanmean(vel_masked));

    end
end

data = sbfront050;
vel_50 = zeros(2,8);
for line_ind = 1:2
    for tind = 1:1:8
        mask_shelf_tracer = squeeze(data.dye_shelf(tind,:,yy_ind(line_ind),xrange));
        mask_shelf_tracer(mask_shelf_tracer < tracer_limit) = NaN;
        vel_masked = abs(100*squeeze(data.v(tind,:,yy_ind_v(line_ind),xrange_v)) .* mask_shelf_tracer);
        vel_50(line_ind,tind) = nanmean(nanmean(vel_masked));

    end
end

%%
data = sbfront100;
tind = 3; line_ind = 1;
mask_shelf_tracer = squeeze(data.dye_shelf(tind,:,yy_ind(line_ind),xrange));
mask_shelf_tracer(mask_shelf_tracer < tracer_limit) = NaN;
vel_masked = abs(100*squeeze(data.v(tind,:,yy_ind_v(line_ind),xrange_v)) .* mask_shelf_tracer);

figure(5001); clf
tiledlayout(1,2);

nexttile(1);
pcolor(xx(xrange),squeeze(z_r(:,yy_ind(line_ind),xrange)),squeeze(data.dye_shelf(tind,:,yy_ind(line_ind),xrange)),'edgecolor','none');
xlim([55 105]); ylim([-65 0])
colorbar

nexttile(2);
pcolor(x_v_contour,squeeze(z_r(:,yy_ind(line_ind),xrange)),vel_masked,'edgecolor','none');
xlim([55 105]); ylim([-65 0])
colorbar
title(num2str(nanmean(nanmean(vel_masked))));

sgtitle(num2str(tind))
