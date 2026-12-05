function apply_plot_style(ax, lineWidth)
%APPLY_PLOT_STYLE  Common formatting for all figures.
%   apply_plot_style()          applies to the current axes (gca)
%   apply_plot_style(ax)        applies to the given axes
%   apply_plot_style(ax, lw)    lw: line width for lines whose width
%                               was not set explicitly
%
%   Replaces the formatting block that used to be repeated after every
%   figure (ax.LineWidth, ax.FontSize, ax.TickDir, box off, ...).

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

        % only lines with the default width (0.5) are thickened,
        % explicitly set widths are kept
        lines = findall(a, 'Type', 'line');
        lines = lines([lines.LineWidth] == 0.5);
        set(lines, 'LineWidth', lineWidth);
    end

    fig = ancestor(ax(1), 'figure');
    fig.Color = 'w';
end
