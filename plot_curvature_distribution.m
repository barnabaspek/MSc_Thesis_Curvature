function fig = plot_curvature_distribution(x, kappa, opts)
%PLOT_CURVATURE_DISTRIBUTION  Görbületeloszlás egy vagy több módszerrel,
%   opcionálisan a két egyenes metszéspontjából kapott kappa_max-szal.
%
%   fig = plot_curvature_distribution(x, kappa)
%   fig = plot_curvature_distribution(x, kappa, Name, Value, ...)
%
%   x, kappa - egy módszer esetén vektorok; több módszer esetén
%              cell tömbök ({k1, k2, ...}), vagy kappa lehet mátrix,
%              amelynek minden sora egy módszer (közös x-szel).
%              100-nál több pontú adatsort folytonos vonalként rajzol,
%              a kevesebbet (kontrollpontok) markerekkel.
%
%   Name-Value opciók:
%     'Names'         - cell, a módszerek neve a jelmagyarázatban
%     'Intersections' - M×2 [x kappa_max] módszerenként
%     'FitLines'      - M×4 [m1 b1 m2 b2], a két illesztett egyenes
%     'FitBounds'     - 1×4, a két illesztési tartomány határai
%     'Reference'     - K×2 [x kappa], elméleti / referencia görbe
%     'XLabel'        - x tengely felirata (alap: 'x [mm]')
%     'Title'         - cím (alap: nincs)
%
%   Példa:
%     plot_curvature_distribution(x_control_plot, ...
%         {k_CPatl_spline, k_CPatl_spline2}, ...
%         'Names', {'3rd deg spline', '2nd deg spline'}, ...
%         'Intersections', [x_int1 y_int1; x_int2 y_int2], ...
%         'FitLines', [linP1_spline linP2_spline; linP1_spline2 linP2_spline2], ...
%         'FitBounds', x_locs);

    arguments
        x
        kappa
        opts.Names cell = {}
        opts.Intersections double = []
        opts.FitLines double = []
        opts.FitBounds double = []
        opts.Reference double = []
        opts.XLabel char = 'x [mm]'
        opts.Title char = ''
    end

    [xs, ks] = to_series(x, kappa);
    n = numel(ks);
    if isempty(opts.Names)
        opts.Names = cellstr(compose('módszer %d', 1:n));
    end
    colors = plot_colors();

    fig = figure('Color', 'w');
    ax  = axes(fig);
    hold(ax, 'on');

    handles = gobjects(0);
    labels  = {};

    for i = 1:n
        c = colors(mod(i-1, size(colors,1)) + 1, :);

        % görbületeloszlás
        if numel(ks{i}) > 100
            h = plot(ax, xs{i}, ks{i}, '-', 'Color', c, 'LineWidth', 1.5);
        else
            h = plot(ax, xs{i}, ks{i}, '-o', 'Color', c, 'LineWidth', 1.2, ...
                'MarkerSize', 6, 'MarkerFaceColor', 'w');
        end
        handles(end+1) = h; %#ok<AGROW>
        labels{end+1}  = opts.Names{i}; %#ok<AGROW>

        % a két illesztett egyenes a metszéspontig
        if size(opts.FitLines,1) >= i && size(opts.Intersections,1) >= i
            p  = opts.FitLines(i,:);
            xi = opts.Intersections(i,1);
            if numel(opts.FitBounds) == 4
                xa = [opts.FitBounds(1) xi];
                xb = [xi opts.FitBounds(4)];
            else
                xa = [min(xs{i}) xi];
                xb = [xi max(xs{i})];
            end
            plot(ax, xa, p(1)*xa + p(2), ':', 'Color', c, 'LineWidth', 1.2, ...
                'HandleVisibility', 'off');
            plot(ax, xb, p(3)*xb + p(4), ':', 'Color', c, 'LineWidth', 1.2, ...
                'HandleVisibility', 'off');
        end

        % kappa_max (metszéspont)
        if size(opts.Intersections,1) >= i
            plot(ax, opts.Intersections(i,1), opts.Intersections(i,2), 'p', ...
                'MarkerSize', 14, 'MarkerFaceColor', c, 'MarkerEdgeColor', 'k', ...
                'LineWidth', 0.8, 'HandleVisibility', 'off');
        end
    end

    % referencia görbe
    if ~isempty(opts.Reference)
        h = plot(ax, opts.Reference(:,1), opts.Reference(:,2), '--', ...
            'Color', [0.25 0.25 0.25], 'LineWidth', 1.5);
        handles(end+1) = h;
        labels{end+1}  = 'referencia';
    end

    % jelmagyarázat-bejegyzés a metszéspontokhoz
    if ~isempty(opts.Intersections)
        h = plot(ax, NaN, NaN, 'p', 'MarkerSize', 14, ...
            'MarkerFaceColor', [0.7 0.7 0.7], 'MarkerEdgeColor', 'k');
        handles(end+1) = h;
        labels{end+1}  = '\kappa_{max} (egyenesek metszéspontja)';
    end

    xlabel(ax, opts.XLabel);
    ylabel(ax, '$\kappa$ [1/mm]', 'Interpreter', 'latex');
    if ~isempty(opts.Title), title(ax, opts.Title); end
    apply_plot_style(ax);

    % illesztési tartományok halvány sávként a háttérben
    if numel(opts.FitBounds) == 4
        yl = ylim(ax);
        for r = [1 3]
            pt = patch(ax, opts.FitBounds([r r+1 r+1 r]), yl([1 1 2 2]), ...
                [0.5 0.5 0.5], 'FaceAlpha', 0.10, 'EdgeColor', 'none', ...
                'HandleVisibility', 'off');
            uistack(pt, 'bottom');
        end
        ylim(ax, yl);
        h = patch(ax, NaN, NaN, [0.5 0.5 0.5], 'FaceAlpha', 0.10, ...
            'EdgeColor', 'none');
        handles(end+1) = h;
        labels{end+1}  = 'illesztési tartomány';
    end

    lgd = legend(ax, handles, labels, 'Location', 'best');
    lgd.Box = 'off';
    hold(ax, 'off');
end


function [xs, ks] = to_series(x, kappa)
% egységes formára hozza a bemenetet: cell tömbök, soronként egy módszer
    if iscell(kappa)
        ks = kappa;
    elseif isvector(kappa)
        ks = {kappa};
    else
        ks = num2cell(kappa, 2);
    end
    if iscell(x)
        xs = x;
    else
        xs = repmat({x}, size(ks));
    end
    ks = cellfun(@(v) v(:).', ks, 'UniformOutput', false);
    xs = cellfun(@(v) v(:).', xs, 'UniformOutput', false);
end
