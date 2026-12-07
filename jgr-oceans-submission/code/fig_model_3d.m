%%
clear; close all; clc;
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
z_r         = grd.z_r;
z_w         = grd.z_w;
xx = ng.lon_rho(1,:)/1e3; xx = xx - xx(1,601); % xx in terms of distance from initial wcr center
yy = ng.lat_rho(:,1)/1e3; yy = yy - yy(end,1); % yy in terms of distance from coast

% y-indices for the line locations - DO NOT CHANGE
yy_ind = [294  99];

x3d = ng.lon_rho(:,:)/1e3; 
x3d = x3d - ng.lon_rho(1,601)/1e3; % xx in terms of distance from initial wcr center
y3d = ng.lat_rho(:,:)/1e3; 
y3d = y3d - ng.lat_rho(end,1)/1e3; % yy in terms of distance from coast


x3d = reshape(repmat(x3d,60,1,1),60,842,1202);
y3d = reshape(repmat(y3d,60,1,1),60,842,1202);

cmap = flipud(cmocean('haline'));

%% LINE
bottom_depth = -70;
plot_titles = {'Day 1','Day 2','Day 3','Day 4'};

for dataInd = 1:2
    for line_ind = 1:2
        if dataInd == 1
            data = sbfront050; delrho = 50;
        elseif dataInd == 2
            data = sbfront100; delrho  = 100;
        end
        saveName = ['fig_model_3d_' num2str(delrho) '_line' num2str(line_ind)];
        
        
        h = figure(506); clf;
        t = tiledlayout(1,4);
        
        for tind = [2:2:8]
            nexttile(tind/2)
        
            % Create the contours in the 2-D planes to plot on the surfaces
            % with plot3 later

            %%% x-y plane
            % at z==0
            wcr_dye_xy_sfc = squeeze(squeeze(data.dye_wcr(tind,60,:,:))); 
            [c05_xy_sfc,~] = contour(xx,yy,wcr_dye_xy_sfc,[0.5 0.5],'color','m','ShowText','off','linewidth',0.8);
            c05_xy_sfc(:,1) = [];
            % at z==bottom_depth
            zind = find_min_val_1d(z_r(:,yy_ind(1),601),bottom_depth)+1;
            wcr_dye_xy_bottom = squeeze(squeeze(data.dye_wcr(tind,zind,:,:))); 
            [c05_xy_bottom,~] = contour(xx,yy,wcr_dye_xy_sfc,[0.5 0.5],'color','m','ShowText','off','linewidth',0.8);
            c05_xy_bottom(:,1) = [];
            
            %%% x-z plane
            wcr_dye_xz = squeeze((squeeze(data.dye_wcr(tind,:,yy_ind(line_ind),:)))); 
            [c05_xz,~] = contour(xx,z_r(:,yy_ind(line_ind),601),wcr_dye_xz,[0.5 0.5],'color','m','ShowText','off','linewidth',0.8);
            c05_xz(:,1) = [];
            
            %%% y-z plane
            wcr_dye_yz = squeeze(data.dye_wcr(tind,:,:,601));
            [c05_yz,~] = contour(yy,z_r(:,yy_ind(line_ind),601),wcr_dye_yz,[0.5 0.5],'color','m','ShowText','off','linewidth',0.8);
            c05_yz(:,1) = [];
            
            
            cla;
            
            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
            % Plot the x-z slice surf and plot
            surf(squeeze(x3d(:,yy_ind(line_ind),:)), ...
                 yy(yy_ind(line_ind))*squeeze(ones(size(z_r(:,yy_ind(2),:)))), ...
                 squeeze(z_r(:,yy_ind(line_ind),:)), ...
                 squeeze(data.dye_shelf(tind,:,yy_ind(line_ind),:)), ...
                 'EdgeColor','none');
            cmap = flipud(cmocean('haline'));
            hold on
            % WCR contour
            plot3(c05_xz(1,:),yy(yy_ind(line_ind))*ones(1,length(c05_xz)),c05_xz(2,:),'Color','m','LineWidth',1);
            clim([0 1])
            colormap(cmap);
            
            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
            % Plot the y-z slice surf and plot
            hold on
            data_to_plot = squeeze(data.dye_shelf(tind,:,:,601));
            surf(xx(601)*ones(842,60),...
                 repmat(yy,1,60), ...
                 repmat(z_r(:,yy_ind(line_ind),601)',842,1), ...
                 data_to_plot(:,:,:)', ...
                'EdgeColor','none');
            hold on
            % WCR contour
            plot3(xx(601)*ones(size(c05_yz)),c05_yz(1,:),c05_yz(2,:),'Color','m','LineWidth',1);
            clim([0 1])
            colormap(cmap);
            
            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
            % Plot the x-y slice surf and plot
            
            data_to_plot = squeeze(data.dye_shelf(tind,60,:,:));
            % data_to_plot = squeeze(sum(squeeze(data.dye_shelf(tind,:,:,:)),1));
            % NaN out the parts that shouldnt show up because they're in
            % the way of showing the slice
            data_to_plot(1:yy_ind(line_ind)-1,601:end) = NaN;
            hold on;
            surf(xx,yy,zeros(size(data_to_plot)),data_to_plot,'EdgeColor','none');
            % WCR Contour
            hold on
            plot3(c05_xy_sfc(1,:),c05_xy_sfc(2,:),zeros(length(c05_xy_sfc),1),'--','Color','m','LineWidth',1);
            to_plot = c05_xy_sfc;
            ixx = find(to_plot(1,:) < xx(601)); % east of the wcr center
            to_plot(:,ixx) = [];
            ixy = find(to_plot(2,:) < yy(yy_ind(line_ind))); % seaward of the line
            to_plot(:,ixy) = [];
            hold on
            plot3(to_plot(1,:),to_plot(2,:),zeros(length(to_plot),1),'LineStyle','-','Color','m','LineWidth',1);
        
            % hold on
            % plot3(c05_xy_bottom(1,:),c05_xy_bottom(2,:),bottom_depth*ones(length(c05_xy_sfc),1),'Color','m','LineWidth',1);
            clim([0 1])
            colormap(cmap);
            
            
            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

            axis equal
            zlim([-70 0]); zticks([-50:25:0]);
            xlim([0 110]); xticks([0:50:100]);
            ylim([-375 -130])
            
            view( 30.5609,18.3467)
            grid on
            
            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
            % Aesthetics
            hAxis = gca;
        
            if line_ind == 1
                line_color = [1 0 0];
            else
                line_color = [0 0 1];
            end
            % Additional lines for clarity
            % y-line through Line at z==0
            hold on
            plot3([xx(601) xx(end)],[yy(yy_ind(line_ind)) yy(yy_ind(line_ind))],[0 0], ...
                '-','color',line_color,'LineWidth',1.2);
            % y-line through Line at z==bottom_depth
            hold on
            plot3([xx(601) xx(end)],[yy(yy_ind(line_ind)) yy(yy_ind(line_ind))],[hAxis.ZLim(1) hAxis.ZLim(1)], ...
                  '-','color',line_color,'LineWidth',1.2);
            % x-line through WCR center and Line
            hold on
            plot3([xx(601) xx(601)],[yy(1) yy(yy_ind(line_ind))],[0 0],'color','k');
            % z-line through WCR center and Line
            hold on
            plot3([xx(601) xx(601)],[yy(yy_ind(line_ind)) yy(yy_ind(line_ind))],[-60 0],'color','k');
            

            % Add a semi-transparent surface in the y-z plane at xlim max from the line shoreward
            hold on
            y_patch = [yy(yy_ind(line_ind)) hAxis.YLim(end) hAxis.YLim(end) yy(yy_ind(line_ind)) yy(yy_ind(line_ind))];
            x_patch = hAxis.XLim(end)*ones(size(y_patch));
            z_patch = [hAxis.ZLim(1) hAxis.ZLim(1) hAxis.ZLim(end) hAxis.ZLim(end) hAxis.ZLim(1)];
            fill3(x_patch,y_patch,z_patch,cmap(1,:),'FaceAlpha',0.3)
            
            % Add a semi-transparent surface in the y-z plane at xlim 1 from the line shoreward
            hold on
            y_patch = [yy(yy_ind(line_ind)) hAxis.YLim(1) hAxis.YLim(1) yy(yy_ind(line_ind)) yy(yy_ind(line_ind))];
            x_patch = hAxis.XLim(1)*ones(size(y_patch));
            z_patch = [hAxis.ZLim(1) hAxis.ZLim(1) hAxis.ZLim(end) hAxis.ZLim(end) hAxis.ZLim(1)];
            fill3(x_patch,y_patch,z_patch,cmap(1,:),'FaceAlpha',0.3)
            
            % Add a semi-transparent surface in the x-y plane in the bottom
            hold on
            y_patch = [hAxis.YLim(1) hAxis.YLim(end) hAxis.YLim(end) hAxis.YLim(1) hAxis.YLim(1)];
            x_patch = [hAxis.XLim(end) hAxis.XLim(end) hAxis.XLim(1) hAxis.XLim(1) hAxis.XLim(end)];
            z_patch = hAxis.ZLim(1)*ones(size(y_patch));
            fill3(x_patch,y_patch,z_patch,cmap(1,:),'FaceAlpha',0.3)
            
            set(gca,'layer','top','FontSize',10)
            
            
            % Add grid lines on top of the surfaces
            %%% on x-z plane
            % z-lines
            for iz = 1:length(hAxis.ZTick)
                hold on
                plot3([xx(601) xx(end)], ...
                      [yy(yy_ind(line_ind)) yy(yy_ind(line_ind))],...
                      [hAxis.ZTick(iz) hAxis.ZTick(iz)], ...
                      'Color',[hAxis.ZColor hAxis.GridAlpha], ...
                      'LineWidth',hAxis.LineWidth)
            end
            % x-lines
            for ix = 1:length(hAxis.XTick)
                hold on
                plot3([hAxis.XTick(ix) hAxis.XTick(ix)], ...
                      [yy(yy_ind(line_ind)) yy(yy_ind(line_ind))],...
                      [hAxis.ZLim(1) hAxis.ZLim(end)], ...
                      'Color',[hAxis.ZColor hAxis.GridAlpha], ...
                      'LineWidth',hAxis.LineWidth)
            end
            % x-lines outside
            for ix = 1:length(hAxis.XTick)
                hold on
                if hAxis.XTick(ix) <= xx(601)
                    plot3([hAxis.XTick(ix) hAxis.XTick(ix)], ...
                          [hAxis.YLim(1) hAxis.YLim(1)],...
                          [hAxis.ZLim(1) hAxis.ZLim(end)], ...
                          'Color',[hAxis.ZColor hAxis.GridAlpha], ...
                          'LineWidth',hAxis.LineWidth)
                end
            end
            
            %%% on y-z plane
            % z-lines
            for iz = 1:length(hAxis.ZTick)
                hold on
                plot3([xx(601) xx(601)],...
                      [hAxis.YLim(1) hAxis.YLim(end)], ...
                      [hAxis.ZTick(iz) hAxis.ZTick(iz)], ...
                      'Color',[hAxis.ZColor hAxis.GridAlpha], ...
                      'LineWidth',hAxis.LineWidth)
            end
            % y-lines
            for iy = 1:length(hAxis.YTick)
                hold on
                plot3([xx(601) xx(601)],...
                      [hAxis.YTick(iy) hAxis.YTick(iy)], ...
                      [hAxis.ZLim(1) hAxis.ZLim(end)], ...
                      'Color',[hAxis.ZColor hAxis.GridAlpha], ...
                      'LineWidth',hAxis.LineWidth)
            end
            
            %%% on x-y plane
            % x-lines
            for ix = 1:length(hAxis.XTick)
                hold on
                if hAxis.XTick(ix) <= xx(601) % if the XTick is before the wcr center
                    plot3([hAxis.XTick(ix) hAxis.XTick(ix)],...
                          [hAxis.YLim(1) hAxis.YLim(end)], ...
                          [0 0], ...
                          'Color',[hAxis.ZColor hAxis.GridAlpha], ...
                          'LineWidth',hAxis.LineWidth)
                else % otherwise cut off
                    plot3([hAxis.XTick(ix) hAxis.XTick(ix)],...
                          [yy(yy_ind(line_ind)) hAxis.YLim(end)], ...
                          [0 0], ...
                          'Color',[hAxis.ZColor hAxis.GridAlpha], ...
                          'LineWidth',hAxis.LineWidth)
                end
            end
            % y-lines
            for iy = 1:length(hAxis.YTick)
                hold on
                if hAxis.YTick(iy) >= yy(yy_ind(line_ind)) % if the YTick is shoreward of the Line
                    plot3([hAxis.XLim(1) hAxis.XLim(end)],...
                          [hAxis.YTick(iy) hAxis.YTick(iy)],...
                          [0 0], ...
                          'Color',[hAxis.ZColor hAxis.GridAlpha], ...
                          'LineWidth',hAxis.LineWidth)
                else % otherwise cut off at the WCR center x-location
                    plot3([hAxis.XLim(1) xx(601)],...
                          [hAxis.YTick(iy) hAxis.YTick(iy)],...
                          [0 0], ...
                          'Color',[hAxis.ZColor hAxis.GridAlpha], ...
                          'LineWidth',hAxis.LineWidth)
                end
            end
            
            % Move the z-axis to be east of the slice
            hAxis.ZRuler.FirstCrossoverValue  = hAxis.XLim(end); % Z crossover with X axis
            hAxis.ZRuler.SecondCrossoverValue = yy(yy_ind(line_ind)); % Z crossover with Y axis
            
            
            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
            % Add a label in the first tile for the Line
            if tind/2 == 1
                hold on
                text(30,yy(yy_ind(line_ind))-53,hAxis.ZLim(1), ...
                     strcat('Line',{' '},num2str(line_ind)),'Color',line_color,'FontSize',14)
            end
        
            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
            % Title
            title(plot_titles(tind/2),'FontWeight','normal','FontSize',15)
        
            
        end
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % Tile colorbar and axis labels
        cb = colorbar;
        cb.FontSize = 11;
        ylabel(cb,'Shelf Tracer Conc [kg/m^3]','FontSize',12);
        cb.Layout.Tile = 'south';
        % y-axis labels
        if delrho == 50
            ylabel(t,['\Delta\rho = ',num2str(delrho) ' (less buoyant)'])
        else
            ylabel(t,['\Delta\rho = ',num2str(delrho) ' (more buoyant)'])
        end
        
        % Tile spacing and figure size
        t.TileSpacing = 'compact';
        set(gcf,'Units','inches','Position',[0 2.8333 13.0729 3.9167])
        
        exportgraphics(h,strcat(saveName,'.png'),Padding=0,Resolution=300)

    end
end
