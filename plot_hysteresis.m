function fig = plot_hysteresis(kappa_max, M_max, opts)
%PLOT_HYSTERESIS  Görbület–nyomaték (kappa_max – M_max) hiszterézisgörbe,
%   a fel- és leterhelés külön színnel, irányt jelző nyilakkal.
%
%   fig = plot_hysteresis(kappa_max, M_max)
%   fig = plot_hysteresis(kappa_max, M_max, Name, Value, ...)
%
%   kappa_max - mérésenkénti maximális görbület [1/mm]
%   M_max     - mérésenkénti maximális nyomaték [Nmm]
%
%   Name-Value opciók:
%     'PeakIndex'  - a fordulópont (legnagyobb terhelés) sorszáma;
%                    alapértelmezés: ahol kappa_max a legnagyobb
%     'ShowArrows' - irányjelző nyilak (alap: true)
%     'Title'      - cím (alap: nincs)
%
%   Példa (drótkötél mérés, 55 lépés):
%     load('y_intersects_all.mat');  load('M_max_all.mat');
%     plot_hysteresis(y_intersects_spline, M_max_all);

    arguments
        kappa_max (:,1) double
        M_max     (:,1) double
        opts.PeakIndex double = []
        opts.ShowArrows logical = true
        opts.Title char = ''
    end

    n = numel(kappa_max);
    if isempty(opts.PeakIndex)
        [~, opts.PeakIndex] = max(kappa_max);
    end
    ip = opts.PeakIndex;

    colors  = plot_colors();
    cLoad   = colors(1,:);
    cUnload = colors(2,:);

    fig = figure('Color', 'w');
    ax  = axes(fig);
    hold(ax, 'on');

    hL = plot(ax, kappa_max(1:ip), M_max(1:ip), '-o', 'Color', cLoad, ...
        'LineWidth', 1.5, 'MarkerSize', 5, 'MarkerFaceColor', cLoad);
    hU = plot(ax, kappa_max(ip:n), M_max(ip:n), '-o', 'Color', cUnload, ...
        'LineWidth', 1.5, 'MarkerSize', 5, 'MarkerFaceColor', 'w');
    hS = plot(ax, kappa_max(1), M_max(1), 'o', 'MarkerSize', 10, ...
        'MarkerFaceColor', 'k', 'MarkerEdgeColor', 'k');
    hP = plot(ax, kappa_max(ip), M_max(ip), 'p', 'MarkerSize', 16, ...
        'MarkerFaceColor', colors(5,:), 'MarkerEdgeColor', 'k', 'LineWidth', 0.8);

    xlabel(ax, '$\kappa_{\max}$ [1/mm]', 'Interpreter', 'latex');
    ylabel(ax, '$M_{\max}$ [Nmm]',      'Interpreter', 'latex');
    if ~isempty(opts.Title), title(ax, opts.Title); end

    lgd = legend(ax, [hL hU hS hP], ...
        {'felterhelés', 'leterhelés', 'kezdőpont', 'legnagyobb terhelés'}, ...
        'Location', 'northwest');
    lgd.Box = 'off';

    apply_plot_style(ax);

    % kis ráhagyás a tengelyhatárokon
    pad = 0.05;
    xr = [min(kappa_max) max(kappa_max)];  yr = [min(M_max) max(M_max)];
    xlim(ax, xr + [-1 1]*pad*diff(xr));
    ylim(ax, yr + [-1 1]*pad*diff(yr));

    if opts.ShowArrows && n > 2
        drawnow;
        add_arrow(ax, kappa_max, M_max, max(1, round(ip/2)),     cLoad);
        add_arrow(ax, kappa_max, M_max, min(n-1, round((ip+n)/2)), cUnload);
    end
    hold(ax, 'off');
end


function add_arrow(ax, x, y, i, c)
% nyíl az i. és i+1. pont között, a szakasz közepén, a menet irányába
    p0 = [x(i)   y(i)];
    p1 = [x(i+1) y(i+1)];
    if all(p0 == p1), return; end

    ax.Units = 'normalized';
    pos = ax.Position;
    xl  = ax.XLim;  yl = ax.YLim;
    toFig = @(p) [pos(1) + (p(1)-xl(1))/diff(xl)*pos(3), ...
                  pos(2) + (p(2)-yl(1))/diff(yl)*pos(4)];

    a = toFig(p0);  b = toFig(p1);
    mid = (a + b)/2;
    d   = (b - a)/norm(b - a) * 0.035;   % nyíl hossza az ábra 3.5%-a

    annotation(ancestor(ax, 'figure'), 'arrow', ...
        [mid(1)-d(1) mid(1)+d(1)], [mid(2)-d(2) mid(2)+d(2)], ...
        'Color', c, 'LineWidth', 1.8, 'HeadWidth', 11, 'HeadLength', 11);
end
