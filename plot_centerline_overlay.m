function fig = plot_centerline_overlay(im, centers, origin)
%PLOT_CENTERLINE_OVERLAY  A kinyert középvonal a fényképre rajzolva.
%   fig = plot_centerline_overlay(im, centers)
%   fig = plot_centerline_overlay(im, centers, [cx cy])
%
%   im      - kép (szürkeárnyalatos vagy RGB)
%   centers - N×2 pixelkoordináták [x y] (image_processing kimenete)
%   origin  - opcionális, a sugarak kiindulópontja [cx cy] pixelben

    c = plot_colors();

    fig = figure('Color', 'w');
    ax  = axes(fig);
    imshow(im, 'Parent', ax);
    hold(ax, 'on');

    h = plot(ax, centers(:,1), centers(:,2), '-', ...
        'Color', c(2,:), 'LineWidth', 2.5);
    hS = plot(ax, centers(1,1), centers(1,2), 'o', 'MarkerSize', 8, ...
        'MarkerFaceColor', c(2,:), 'MarkerEdgeColor', 'w', 'LineWidth', 1.5);
    plot(ax, centers(end,1), centers(end,2), 'o', 'MarkerSize', 8, ...
        'MarkerFaceColor', c(2,:), 'MarkerEdgeColor', 'w', 'LineWidth', 1.5);

    handles = [h hS];
    labels  = {'kinyert középvonal', 'végpontok'};

    if nargin > 2 && ~isempty(origin)
        hO = plot(ax, origin(1), origin(2), '+', 'MarkerSize', 16, ...
            'Color', c(1,:), 'LineWidth', 2.5);
        handles(end+1) = hO;
        labels{end+1}  = 'sugarak kiindulópontja';
    end

    lgd = legend(ax, handles, labels, 'Location', 'southoutside', ...
        'Orientation', 'horizontal');
    lgd.Box = 'off';
    lgd.FontSize = 11;
    hold(ax, 'off');
end
