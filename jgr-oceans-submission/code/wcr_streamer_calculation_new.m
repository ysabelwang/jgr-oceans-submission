%% Plot everything
cd('/Users/ywang/Documents/research/adcp_wcr/surface/')
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_sst.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/wcr_ellipse.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/sst_l3_products/leo/sst_leo.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/mask_200_leo.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/mask_1000_leo.mat')
load('/Users/ywang/Documents/research/adcp_wcr/surface/isobath.mat')

shelf_mask = mask_1000;

% Convert the 1000 isobath mask to correspond to seaward of the isobath
mask_1000 = mask_1000 - 1;
mask_1000(isnan(mask_1000)) = 1;
mask_1000(mask_1000 == 0) = NaN;


sst_leo.times_str     = datestr(sst_leo.time,'YYYY-mm-DD');

sst_leo.lat = flipud(sst_leo.lat);
sst_leo.data = fliplr(sst_leo.data);

%% Find the lat locations of the isobath to mark where to start the box
[bathy_lat,bathy_lon,bathy_depth] = get_bathy('/Users/ywang/Documents/research/bathy_gebco/GEBCO_05_Sep_2023_ab4a297eb6e0/gebco_2023_USNE.nc');

[idx_lon_min,~] = find_min_val_1d(bathy_lon,min(sst_leo.lon(1)));
[idx_lon_max,~] = find_min_val_1d(bathy_lon,max(sst_leo.lon(end)));
[idx_lat_min,~] = find_min_val_1d(bathy_lat,min(sst_leo.lat(1)));
[idx_lat_max,~] = find_min_val_1d(bathy_lat,max(sst_leo.lat(end)));
[cc,~] = contour(bathy_lon(idx_lon_min:idx_lon_max), ...
                 bathy_lat(idx_lat_min:idx_lat_max), ...
                 bathy_depth(idx_lon_min:idx_lon_max,idx_lat_min:idx_lat_max)', ...
                 [-1000 -1000]);

[gs_lon,gs_lat] = get_gs_coords(cc);

idxx1 = find_min_val_1d(sst_leo.lon,gs_lon(1));
idxx2 = find_min_val_1d(sst_leo.lon,gs_lon(end));
if idxx1 > idxx2
    id = idxx1;
    idxx1 = idxx2;   
    idxx2 = id;
end
idxall = idxx1:1:idxx2;

lon_unique = unique(gs_lon);
idx_lon = NaN(length(lon_unique),1);
for ixx = 1:length(lon_unique)
    xx = find(gs_lon == lon_unique(ixx));
    idx_lon(ixx) = xx(1);
end
y = interp1(gs_lon(idx_lon),gs_lat(idx_lon),sst_leo.lon(idxall));
y = [NaN(length(1:idxx1-1),1) ; y ; NaN(length(idxx2+1:length(sst_leo.lon)),1)];

iso_lat_idx = NaN(size(sst_leo.lon));
for ii = 1:length(iso_lat_idx)
    if ~isnan(y(ii))
        iso_lat_idx(ii) = find_min_val_1d(sst_leo.lat,y(ii));
    end
end

clear bathy_depth bathy_lat bathy_lon cc gs_lat gs_lon
%% Create struct
wcr_streamer.time   = sst_leo.time;
wcr_streamer.widths = NaN(length(sst_leo.time),50);
% For the largest streamer width found
wcr_streamer.lon_max   = NaN(length(sst_leo.time),2);
wcr_streamer.lat_max   = NaN(length(sst_leo.time),1);
wcr_streamer.width_max = NaN(length(sst_leo.time),1);
% For the smallest streamer width found
wcr_streamer.lon_min   = NaN(length(sst_leo.time),2);
wcr_streamer.lat_min   = NaN(length(sst_leo.time),1);
wcr_streamer.width_min = NaN(length(sst_leo.time),1);
% For the mean values 
wcr_streamer.lon_mean    = NaN(length(sst_leo.time),2);
wcr_streamer.lat_mean    = NaN(length(sst_leo.time),1);
wcr_streamer.width_mean  = NaN(length(sst_leo.time),1);
wcr_streamer.width_std   = NaN(length(sst_leo.time),1);

%%

h = figure();
%%
isotherm_old = 12;
% Create holders to store the widths and coordinates of each
% streamer latitude
widths = []; lons   = []; lats   = [];
idxx_max = [NaN NaN]; idxy_max = NaN;
idxx_min = [NaN NaN]; idxy_min = NaN;

idx_start = find(sst_leo.time(1) == sst.time);
for tind = 10:length(sst_leo.time)

    % Find the coordinates of the WCR center using the SST grid
    tind_sst_large = tind + 37;
    idxx = find_min_val_1d(sst_leo.lon,wcr_ellipse.lon_in(tind_sst_large));
    idxy = find_min_val_1d(sst_leo.lat,wcr_ellipse.lat_in(tind_sst_large));
    % Find the extreme points on the WCR
    [~,~,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(tind_sst_large),wcr_ellipse.lon(tind_sst_large), ...
                                    wcr_ellipse.lat(tind_sst_large),wcr_ellipse.a(tind_sst_large), ...
                                    wcr_ellipse.b(tind_sst_large));
    wcr_lon_min = min(rotated_ellipse(1,:));
    wcr_lon_max = max(rotated_ellipse(1,:));
    wcr_lat_min = min(rotated_ellipse(2,:));
    wcr_lat_max = max(rotated_ellipse(2,:));
    
    % Define the boundaries to cut the SST to
    x_start = find_min_val_1d(sst_leo.lon,wcr_lon_min);
    x_end   = find_min_val_1d(sst_leo.lon,wcr_lon_max);
    xbounds = x_start:1:x_end;
    y_start = find_min_val_1d(sst_leo.lat,wcr_lat_min);
    y_end   = find_min_val_1d(sst_leo.lat,wcr_lat_max);
    ybounds = y_start:1:y_end;
    
    
    % % Define the box using the shelf once fully in the RC
    % if sst_leo.lon(idxx) <= -67
    %     % box_min_add = 25;
    %     box_min_start = iso_lat_idx(idxx);
    % else
    %     box_min_start = ybounds(end)+15;
    % end
    % Define the box using the average lat of the 1000m contour north of the
    % ring
    box_min_start = find_min_val_1d(sst_leo.lat,mean(y(xbounds)));
    box_add = 20;
    
    % Find if the WCR is within 3 grid points (~15km) from the shelf
    sst_shelf = shelf_mask .* sst_leo.data(:,:,tind);
    sst_shelf([1:xbounds(1)-1 xbounds(end)+1:end],:) = NaN;
    sst_shelf(:,box_min_start+box_add:end) = NaN;
    % sst_shelf = sst_shelf(xbounds,box_min_start:box_min_start+box_add);
    
    % Get rid of anything that might be the ring
    ring_mask = floor(make_ring_mask(sst_leo.lon,sst_leo.lat,sst_leo.data,wcr_ellipse,rotated_ellipse,tind,tind_sst_large));
    sst_shelf(sst_shelf>=min(min(ring_mask))) = NaN;
    
    isotherm  = ceil(nanmean(nanmean(sst_shelf)));
    
    if ~isnan(isotherm)
        widths = []; lons   = []; lats   = [];
        idxx_max = [NaN NaN]; idxy_max = NaN;
        idxx_min = [NaN NaN]; idxy_min = NaN;
        isotherm_old = isotherm;
    
    
        box_x = [sst_leo.lon(xbounds) ; flipud(sst_leo.lon(xbounds))];
        box_y = [repmat(sst_leo.lat(box_min_start),length(sst_leo.lon(xbounds)),1) ; repmat(sst_leo.lat(box_min_start+box_add),length(sst_leo.lon(xbounds)),1)];
        box_x = [box_x ; box_x(1)];
        box_y = [box_y ; box_y(1)];
    
        % xbounds = idxx-15:idxx+55;
        % ybounds = idxy-15:idxy+40;
        % Mask to show only the slope; cut the data to be from the WCR center
        % to +25 grid spaces on both sides (x,y)
    
        % From the center of the ring to +80 lon
        xbounds_streamer = idxx:idxx+80;
        ybounds_streamer = idxy:y_end;
        m = double(isnan(mask_2500)); m(m==0) = NaN;
        
        data_cut = m .* sst_leo.data(:,:,tind);
        data_cut = data_cut(xbounds_streamer,ybounds_streamer);
    
        box_streamer_x = [sst_leo.lon(xbounds_streamer) ; flipud(sst_leo.lon(xbounds_streamer))];
        box_streamer_y = [repmat(sst_leo.lat(ybounds_streamer(1)),length(sst_leo.lon(xbounds_streamer)),1) ; repmat(sst_leo.lat(ybounds_streamer(end)),length(sst_leo.lon(xbounds_streamer)),1)];
        box_streamer_x = [box_streamer_x ; box_streamer_x(1)];
        box_streamer_y = [box_streamer_y ; box_streamer_y(1)];
    
        if sum(sum(data_cut <= isotherm)) > 20
            % xbounds_streamer = idxx:idxx+30;
            % ybounds_streamer = idxy-6:idxy+6;
            % Get the coordinates of the ellipse fit
            [~,~,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(tind_sst_large),wcr_ellipse.lon(tind_sst_large), ...
                                                 wcr_ellipse.lat(tind_sst_large),wcr_ellipse.a(tind_sst_large), ...
                                                 wcr_ellipse.b(tind_sst_large));
            % Get the max and min lons and lats of the WCR
            [~,wcr_lon_max]           = deal(min(rotated_ellipse(1,:)),max(rotated_ellipse(1,:)));
            [wcr_lat_min,wcr_lat_max] = deal(min(rotated_ellipse(2,:)),max(rotated_ellipse(2,:)));
            % add a bit to the max lat to give some allowance
            wcr_lat_max = wcr_lat_max + 0.1;
    
            % Create holders to store the widths and coordinates of each
            % streamer latitude
            widths = []; lons   = []; lats   = [];
            idxx_max = [NaN NaN]; idxy_max = NaN;
            idxx_min = [NaN NaN]; idxy_min = NaN;
    
            % Set up initial values of the max and min widths so they get
            % replaced immediately
            width_j_max = 0;   
            width_j_min = 200;
    
            % Start the iteration from the south to the north
            for j = 1:length(ybounds_streamer)
                % Set up conditions to consider looking at this latitude
                if sst_leo.lat(ybounds_streamer(j)) >= wcr_lat_min && ...     % if streamer lats within WCR min and max lats
                       sst_leo.lat(ybounds_streamer(j)) <= wcr_lat_max %&& ... %
                       % sum(isnan(data_cut(:,j))) == 0            % if no nans in the set
                    % Get the cross-section of this latitude and normalize wrt
                    % the selected isotherm, then check if it's a continuous
                    % streamer
                    xsection = data_cut(:,j);
                    xx = sst_leo.lon(xbounds_streamer);
                    xsection_norm = xsection - isotherm;          % normalize wrt 12 to make use of signs
                    sgn_xsection_norm = sign((xsection_norm));    % get the signs
                    sgn_xsection_norm(sgn_xsection_norm==0) = -1; % if there's any value that's actually 12, just set it to below 12
                    idx = find(sgn_xsection_norm == -1);          % find all indices of the values <= 12 
                    d = diff(idx) == 1;                           % see if the sequence is consecutive
                    % Try to cut off at the first 0
                    idx_0 = find(d == 0); 
                    if ~isempty(idx_0)
                        idx_0 = idx_0(1);
                        d = d(1:idx_0-1);
                        idx = idx(1:idx_0-1);
                    end
    
                    % Set up a condition that the streamer array isn't empty
                    % and that the westmost point of the streamer is within
                    % 1deg longitude from the easternmost point of the WCR
                    if ~isempty(idx) && abs(xx(idx(1))-wcr_lon_max) <= 0.5
                        % Check that the entire sequence is consecutive so that
                        % the streamer temp doesn't go above 12 multiple times
                        % and make sure that the 12 degC isotherm doesn't just
                        % continue to the east
                        if sum(d) == length(d) && sum(d) > 1 && idx(end) ~= length(xx) 
                            % Add a condition that the streamer width is at
                            % least 0.1deg longitude thick
                            width_deg = abs(xx(idx(end)) - xx(idx(1)));
                            % if width_deg >= 0.09
                            if width_deg >= 0
                                % This is when everything is passed and this is
                                % a streamer
                                lons_j  = [xx(idx(1)),xx(idx(end))];
                                lat_j   = sst_leo.lat(ybounds_streamer(j));
                                width_j = gsw_distance([lons_j(1) lons_j(end)],[lat_j lat_j]);
                                lons    = [lons ; lons_j];
                                lats    = [lats ; lat_j];
                                widths  = [widths ; width_j];
    
                                % % Check if the streamer characteristics count
                                % % as the maximum or minimum for this timestep
                                % if width_j > width_j_max
                                %     width_j_max = width_j;
                                %     wcr_streamer.idxx_max(tind,:) = [xbounds(idx(1)),xbounds(idx(end))];
                                %     wcr_streamer.idxy_max(tind)   = ybounds(j);
                                %     wcr_streamer.lon_max(tind,:)  = lons_j;
                                %     wcr_streamer.lat_max(tind)    = lat_j;
                                % end
                                % % save the min width
                                % if width_j < width_j_min
                                %     width_j_min = width_j;
                                %     wcr_streamer.idxx_min(tind,:) = [xbounds(idx(1)),xbounds(idx(end))];
                                %     wcr_streamer.idxy_min(tind)   = ybounds(j);
                                %     wcr_streamer.lon_min(tind,:)  = lons_j;
                                %     wcr_streamer.lat_min(tind)    = lat_j;
                                % end
                            end
                        end
                    end
                end
    
            end
        end
        % After iterating through all the lats, take the means and save to
        % struct IF a streamer was found
        if ~isempty(lats)
            wcr_streamer.lon_mean(tind,:)  = [mean(lons(:,1)) mean(lons(:,2))];
            wcr_streamer.lat_mean(tind)    = mean(lats);
            wcr_streamer.width_mean(tind)  = mean(widths);
            wcr_streamer.width_std(tind)   = std(widths);
    
            % Assign the mins
            idx_min = find(widths == min(widths));
            wcr_streamer.lon_min(tind,:)  = [lons(idx_min,1) lons(idx_min,2)];
            wcr_streamer.lat_min(tind)    = lats(idx_min);
            wcr_streamer.width_min(tind)  = widths(idx_min);
    
            % Assign the maxes
            idx_max = find(widths == max(widths));
            wcr_streamer.lon_max(tind,:)  = [lons(idx_max,1) lons(idx_max,2)];
            wcr_streamer.lat_max(tind)    = lats(idx_max);
            wcr_streamer.width_max(tind)  = widths(idx_max);
        end
    end

    % Plot
    clf

    % nexttile(1)
    p = pcolor(sst_leo.lon,sst_leo.lat,sst_leo.data(:,:,tind)');
    p.EdgeColor = 'none';

    for streamer_idx = 1:length(lats)
        hold on
        plot([lons(streamer_idx,1) lons(streamer_idx,2)], ...
             [lats(streamer_idx) lats(streamer_idx)], ...
             'linewidth',0.6,'color','k');
    end


    hold on
    plot(rotated_ellipse(1,:),rotated_ellipse(2,:),'color',[0.1 0.1 0.1],'linewidth',0.6);

    hold on
    plot(isobath.lon_200,isobath.lat_200,'linewidth',0.8,'color',[0.4 0.4 0.4])

    hold on
    plot(isobath.lon_1000,isobath.lat_1000,'linewidth',0.8,'color',[0.4 0.4 0.4])

    hold on
    plot(isobath.lon_2000,isobath.lat_2000,'linewidth',0.5,'color',[0.4 0.4 0.4])

    hold on
    plot(isobath.lon_3000,isobath.lat_3000,'linewidth',0.5,'color',[0.4 0.4 0.4])

    hold on
    if ~isnan(isotherm)
        plot(box_x,box_y,'linewidth',0.8,'color','k')
        hold on
        if ~isempty(widths)
            plot(box_streamer_x,box_streamer_y,'--','linewidth',0.8,'color','b')
        else
            plot(box_streamer_x,box_streamer_y,'--','linewidth',0.8,'color','k')
        end
    end

    % hold on
    % contour(sst_leo.lon,sst_leo.lat,sst_leo.data(:,:,tind)',[isotherm isotherm],'linewidth',0.6,'color','k');
    axis equal
    % xlim([sst_leo.lon(find_min_val_1d(sst_leo.lon,wcr_lon_min)-20) sst_leo.lon(find_min_val_1d(sst_leo.lon,wcr_lon_max)+30)]);
    % ylim([sst_leo.lat(find_min_val_1d(sst_leo.lat,wcr_lat_min)-20) sst_leo.lat(find_min_val_1d(sst_leo.lat,wcr_lat_max)+20)]);
    xlim([-74 -62]);
    ylim([38 42]);

    clim([5 30])
    if ~isnan(isotherm)
        cmocean('curl','pivot',isotherm)
    else
        cmocean('curl','pivot',isotherm_old)
    end
    cb = colorbar; ylabel(cb,'L3 SST [degC]');
    xlabel('\circE'); ylabel('\circN');
    set(gca,'FontSize',12)

    title(sst_leo.times_str(tind,:),'FontSize',15);
    saveas(h,strcat('/Users/ywang/Documents/research/adcp_wcr/surface/figs_streamer_tracking_delete/fig_streamer_',erase(sst_leo.times_str(tind,:),'-'),'.png'));
end

%% Plot the streamer method
h = figure(3);

isotherm_old = 12;
% Create holders to store the widths and coordinates of each
% streamer latitude
widths = []; lons   = []; lats   = [];
idxx_max = [NaN NaN]; idxy_max = NaN;
idxx_min = [NaN NaN]; idxy_min = NaN;

idx_start = find(sst_leo.time(1) == sst.time);
tind = find(sst_leo.time == datetime(2023,5,19));

% Find the coordinates of the WCR center using the SST grid
tind_sst_large = tind + 37;
idxx = find_min_val_1d(sst_leo.lon,wcr_ellipse.lon_in(tind_sst_large));
idxy = find_min_val_1d(sst_leo.lat,wcr_ellipse.lat_in(tind_sst_large));
% Find the extreme points on the WCR
[~,~,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(tind_sst_large),wcr_ellipse.lon(tind_sst_large), ...
                                wcr_ellipse.lat(tind_sst_large),wcr_ellipse.a(tind_sst_large), ...
                                wcr_ellipse.b(tind_sst_large));
wcr_lon_min = min(rotated_ellipse(1,:));
wcr_lon_max = max(rotated_ellipse(1,:));
wcr_lat_min = min(rotated_ellipse(2,:));
wcr_lat_max = max(rotated_ellipse(2,:));

% Define the boundaries to cut the SST to
x_start = find_min_val_1d(sst_leo.lon,wcr_lon_min);
x_end   = find_min_val_1d(sst_leo.lon,wcr_lon_max);
xbounds = x_start:1:x_end;
y_start = find_min_val_1d(sst_leo.lat,wcr_lat_min);
y_end   = find_min_val_1d(sst_leo.lat,wcr_lat_max);
ybounds = y_start:1:y_end;


% Define the box using the shelf once fully in the RC
if sst_leo.lon(idxx) <= -67
    % box_min_add = 25;
    box_min_start = iso_lat_idx(idxx);
else
    box_min_start = ybounds(end)+15;
end
box_add = 20;
% Find if the WCR is within 3 grid points (~15km) from the shelf
sst_shelf = shelf_mask .* sst_leo.data(:,:,tind);
sst_shelf = sst_shelf(xbounds,box_min_start:box_min_start+box_add);
% Get rid of anything that might be the ring
sst_ring = sst_leo.data(find_min_val_1d(sst_leo.lon,wcr_lon_max), ...
                    find_min_val_1d(sst_leo.lat,wcr_lat_max), ...
                    tind);
sst_shelf(sst_shelf>=sst_ring) = NaN;



isotherm  = ceil(nanmean(nanmean(sst_shelf)));
if ~isnan(isotherm)
    widths = []; lons   = []; lats   = [];
    idxx_max = [NaN NaN]; idxy_max = NaN;
    idxx_min = [NaN NaN]; idxy_min = NaN;
    isotherm_old = isotherm;


    box_x = [sst_leo.lon(xbounds) ; flipud(sst_leo.lon(xbounds))];
    box_y = [repmat(sst_leo.lat(box_min_start),length(sst_leo.lon(xbounds)),1) ; repmat(sst_leo.lat(box_min_start+box_add),length(sst_leo.lon(xbounds)),1)];
    box_x = [box_x ; box_x(1)];
    box_y = [box_y ; box_y(1)];

    % xbounds = idxx-15:idxx+55;
    % ybounds = idxy-15:idxy+40;
    % Mask to show only the slope; cut the data to be from the WCR center
    % to +25 grid spaces on both sides (x,y)

    xbounds_streamer = idxx:idxx+80;
    ybounds_streamer = y_start+10:y_end-5;
    data_cut = mask_1000 .* sst_leo.data(:,:,tind);
    data_cut = data_cut(xbounds_streamer,ybounds_streamer);

    box_streamer_x = [sst_leo.lon(xbounds_streamer) ; flipud(sst_leo.lon(xbounds_streamer))];
    box_streamer_y = [repmat(sst_leo.lat(ybounds_streamer(1)),length(sst_leo.lon(xbounds_streamer)),1) ; repmat(sst_leo.lat(ybounds_streamer(end)),length(sst_leo.lon(xbounds_streamer)),1)];
    box_streamer_x = [box_streamer_x ; box_streamer_x(1)];
    box_streamer_y = [box_streamer_y ; box_streamer_y(1)];

    if sum(sum(data_cut <= isotherm)) > 20
        % xbounds_streamer = idxx:idxx+30;
        % ybounds_streamer = idxy-6:idxy+6;
        % Get the coordinates of the ellipse fit
        [~,~,rotated_ellipse] = plot_ellipse(wcr_ellipse.phi(tind_sst_large),wcr_ellipse.lon(tind_sst_large), ...
                                             wcr_ellipse.lat(tind_sst_large),wcr_ellipse.a(tind_sst_large), ...
                                             wcr_ellipse.b(tind_sst_large));
        % Get the max and min lons and lats of the WCR
        [~,wcr_lon_max]           = deal(min(rotated_ellipse(1,:)),max(rotated_ellipse(1,:)));
        [wcr_lat_min,wcr_lat_max] = deal(min(rotated_ellipse(2,:)),max(rotated_ellipse(2,:)));
        % add a bit to the max lat to give some allowance
        wcr_lat_max = wcr_lat_max + 0.1;

        % Create holders to store the widths and coordinates of each
        % streamer latitude
        widths = []; lons   = []; lats   = [];
        idxx_max = [NaN NaN]; idxy_max = NaN;
        idxx_min = [NaN NaN]; idxy_min = NaN;

        % Set up initial values of the max and min widths so they get
        % replaced immediately
        width_j_max = 0;   
        width_j_min = 200;

        % Start the iteration from the south to the north
        for j = 1:length(ybounds_streamer)
            % Set up conditions to consider looking at this latitude
            if sst_leo.lat(ybounds_streamer(j)) >= wcr_lat_min && ...     % if streamer lats within WCR min and max lats
                   sst_leo.lat(ybounds_streamer(j)) <= wcr_lat_max && ... %
                   sum(isnan(data_cut(:,j))) == 0            % if no nans in the set
                % Get the cross-section of this latitude and normalize wrt
                % the selected isotherm, then check if it's a continuous
                % streamer
                xsection = data_cut(:,j);
                xx = sst_leo.lon(xbounds_streamer);
                xsection_norm = xsection - isotherm;          % normalize wrt 12 to make use of signs
                sgn_xsection_norm = sign((xsection_norm));    % get the signs
                sgn_xsection_norm(sgn_xsection_norm==0) = -1; % if there's any value that's actually 12, just set it to below 12
                idx = find(sgn_xsection_norm == -1);          % find all indices of the values <= 12 
                d = diff(idx) == 1;                           % see if the sequence is consecutive
                % Try to cut off at the first 0
                idx_0 = find(d == 0); 
                if ~isempty(idx_0)
                    idx_0 = idx_0(1);
                    d = d(1:idx_0-1);
                    idx = idx(1:idx_0-1);
                end

                % Set up a condition that the streamer array isn't empty
                % and that the westmost point of the streamer is within
                % 1deg longitude from the easternmost point of the WCR
                if ~isempty(idx) && abs(xx(idx(1))-wcr_lon_max) <= 0.5
                    % Check that the entire sequence is consecutive so that
                    % the streamer temp doesn't go above 12 multiple times
                    % and make sure that the 12 degC isotherm doesn't just
                    % continue to the east
                    if sum(d) == length(d) && sum(d) > 1 && idx(end) ~= length(xx) 
                        % Add a condition that the streamer width is at
                        % least 0.1deg longitude thick
                        width_deg = abs(xx(idx(end)) - xx(idx(1)));
                        if width_deg >= 0.09
                            % This is when everything is passed and this is
                            % a streamer
                            lons_j  = [xx(idx(1)),xx(idx(end))];
                            lat_j   = sst_leo.lat(ybounds_streamer(j));
                            width_j = gsw_distance([lons_j(1) lons_j(end)],[lat_j lat_j]);
                            lons    = [lons ; lons_j];
                            lats    = [lats ; lat_j];
                            widths  = [widths ; width_j];

                            % % Check if the streamer characteristics count
                            % % as the maximum or minimum for this timestep
                            % if width_j > width_j_max
                            %     width_j_max = width_j;
                            %     wcr_streamer.idxx_max(tind,:) = [xbounds(idx(1)),xbounds(idx(end))];
                            %     wcr_streamer.idxy_max(tind)   = ybounds(j);
                            %     wcr_streamer.lon_max(tind,:)  = lons_j;
                            %     wcr_streamer.lat_max(tind)    = lat_j;
                            % end
                            % % save the min width
                            % if width_j < width_j_min
                            %     width_j_min = width_j;
                            %     wcr_streamer.idxx_min(tind,:) = [xbounds(idx(1)),xbounds(idx(end))];
                            %     wcr_streamer.idxy_min(tind)   = ybounds(j);
                            %     wcr_streamer.lon_min(tind,:)  = lons_j;
                            %     wcr_streamer.lat_min(tind)    = lat_j;
                            % end
                        end
                    end
                end
            end

        end
    end
    % After iterating through all the lats, take the means and save to
    % struct IF a streamer was found
    if ~isempty(lats)
        wcr_streamer.lon_mean(tind,:)  = [mean(lons(:,1)) mean(lons(:,2))];
        wcr_streamer.lat_mean(tind)    = mean(lats);
        wcr_streamer.width_mean(tind)  = mean(widths);
        wcr_streamer.width_std(tind)   = std(widths);

        % Assign the mins
        idx_min = find(widths == min(widths));
        wcr_streamer.lon_min(tind,:)  = [lons(idx_min,1) lons(idx_min,2)];
        wcr_streamer.lat_min(tind)    = lats(idx_min);
        wcr_streamer.width_min(tind)  = widths(idx_min);

        % Assign the maxes
        idx_max = find(widths == max(widths));
        wcr_streamer.lon_max(tind,:)  = [lons(idx_max,1) lons(idx_max,2)];
        wcr_streamer.lat_max(tind)    = lats(idx_max);
        wcr_streamer.width_max(tind)  = widths(idx_max);
    end
end
% Plot
clf

% nexttile(1)
figure
p = pcolor(sst_leo.lon,sst_leo.lat,sst_leo.data(:,:,tind)');
p.EdgeColor = 'none';

for streamer_idx = 1:length(lats)
    hold on
    plot_streamer = plot([lons(streamer_idx,1) lons(streamer_idx,2)], ...
         [lats(streamer_idx) lats(streamer_idx)],'-', ...
         'linewidth',0.9,'color','r');
end


hold on
plot_wcr = plot(rotated_ellipse(1,:),rotated_ellipse(2,:),'--','color','k','linewidth',0.8);
hold on;

[cc,~] = contour(bathy_lon(idx_lon_min:idx_lon_max), ...
                 bathy_lat(idx_lat_min:idx_lat_max), ...
                 abs(bathy_depth(idx_lon_min:idx_lon_max,idx_lat_min:idx_lat_max))', ...
                 [200 200],'showtext','on','color','k','labelspacing',500);
hold on
[cc,~] = contour(bathy_lon(idx_lon_min:idx_lon_max), ...
                 bathy_lat(idx_lat_min:idx_lat_max), ...
                 abs(bathy_depth(idx_lon_min:idx_lon_max,idx_lat_min:idx_lat_max))', ...
                 [1000 1000],'showtext','on','color','k','labelspacing',600);
hold on
[cc,~] = contour(bathy_lon(idx_lon_min:idx_lon_max), ...
                 bathy_lat(idx_lat_min:idx_lat_max), ...
                 abs(bathy_depth(idx_lon_min:idx_lon_max,idx_lat_min:idx_lat_max))', ...
                 [2500 2500],'showtext','on','color','k','labelspacing',700);

hold on
if ~isnan(isotherm)
    plot_box_shelf = plot(box_x,box_y,'linewidth',0.8,'color','k');
    hold on
    if ~isempty(widths)
        plot_box_streamer = plot(box_streamer_x,box_streamer_y,'--','linewidth',0.8,'color','b');
    else
        plot_box_streamer = plot(box_streamer_x,box_streamer_y,'--','linewidth',0.8,'color','k');
    end
end

% hold on
% contour(sst_leo.lon,sst_leo.lat,sst_leo.data(:,:,tind)',[isotherm isotherm],'linewidth',0.6,'color','k');
axis equal
% xlim([sst_leo.lon(find_min_val_1d(sst_leo.lon,wcr_lon_min)-20) sst_leo.lon(find_min_val_1d(sst_leo.lon,wcr_lon_max)+30)]);
% ylim([sst_leo.lat(find_min_val_1d(sst_leo.lat,wcr_lat_min)-20) sst_leo.lat(find_min_val_1d(sst_leo.lat,wcr_lat_max)+20)]);
xlim([-70 -66]);
ylim([38.5 41]);

clim([5 25])
if ~isnan(isotherm)
    cmocean('curl','pivot',isotherm)
else
    cmocean('curl','pivot',isotherm_old)
end
cb = colorbar; ylabel(cb,'SST [\circC]','FontSize',15);
set(cb,'YTick',[5:2:25]);
xlabel('\circE'); ylabel('\circN');
xticks([-70:1:-66])
set(gca,'FontSize',13)

legend([plot_wcr plot_box_shelf plot_box_streamer plot_streamer], ...
    {'WCR from SSH','Area to calculate shelf isotherm','Area to track shelf streamer','Tracked streamers'}, ...
    'location','southoutside','NumColumns',2)
% title(sst_leo.times_str(tind,:),'FontSize',15);
saveas(h,strcat('fig_sst_streamer_methods.png'));