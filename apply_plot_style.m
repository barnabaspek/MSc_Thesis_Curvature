function apply_plot_style(ax, lineWidth)
%APPLY_PLOT_STYLE  Egységes formázás minden ábrához.
%   apply_plot_style()          az aktuális tengelyre (gca)
%   apply_plot_style(ax)        a megadott tengely(ek)re
%   apply_plot_style(ax, lw)    lw: vonalvastagság azokra a vonalakra,
%                               amelyeknél nem adtunk meg külön értéket
%
%   A korábban minden ábra után megismételt blokkot váltja ki
%   (ax.LineWidth, ax.FontSize, ax.TickDir, box off, ...).

    if nargin < 1 || isempty(ax), ax = gca; end
    if nargin < 2, lineWidth = 1.5; end

    for a = reshape(ax, 1, [])
        box(a, 'off');
        grid(a, 'on');
        a.LineWidth  = 0.9;
        a.FontSize   = 11;
        a.TickDir    = 'out';
        a.XColor     = 'k';
        a.YColor     = 'k';
        a.GridAlpha  = 0.15;
        a.Layer      = 'top';

        % csak az alapértelmezett (0.5) vastagságú vonalakat vastagítjuk,
        % a külön beállítottakat nem írjuk felül
        lines = findall(a, 'Type', 'line');
        lines = lines([lines.LineWidth] == 0.5);
        set(lines, 'LineWidth', lineWidth);
    end

    fig = ancestor(ax(1), 'figure');
    fig.Color = 'w';
end
