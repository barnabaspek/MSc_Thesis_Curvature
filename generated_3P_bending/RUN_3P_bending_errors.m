%% Generated 3-point bending: error of the curvature estimation
% Relative and absolute error of the estimated curvature at the control
% points (CPs) for the 8 bending positions and 3 printed line widths
% (2, 5 and 8 mm), scanned at 400 dpi. The x markers show the error of
% kappa_max obtained from the line intersection (at CP 10).
%
% Input: error_data/errors_<line width>mm_pos<position>.mat
%   rel_hiba_19   relative error at the CPs [%]
%   abs_hiba_19   absolute error at the CPs [1/mm]
%   rel_hiba_int  relative error of kappa_max [%]
%   abs_hiba_int  absolute error of kappa_max [1/mm]

% folder of this script (works with F5 and with Run Section)
here = fileparts(mfilename('fullpath'));
if ~isfile(fullfile(here, 'RUN_3P_bending_errors.m'))
    here = fileparts(matlab.desktop.editor.getActiveFilename);
end
addpath(genpath(fullfile(here, '..', 'src')))   % apply_plot_style
folder = fullfile(here, 'error_data');

line_widths = [2 5 8];   % [mm]
colors = {[0.2 0.6 1.0], [1.0 0.5 0.0], [0.2 0.7 0.3]};   % blue, orange, green
CPs = 3:17;              % control points shown

%% Relative error
plot_errors(folder, line_widths, colors, CPs, 'rel_hiba_19', 'rel_hiba_int', ...
    'rel. error [%]', [-100 100], 'Relative error of the curvature at the CPs');

%% Absolute error
plot_errors(folder, line_widths, colors, CPs, 'abs_hiba_19', 'abs_hiba_int', ...
    'abs. error [1/mm]', [-5e-3 5e-3], 'Absolute error of the curvature at the CPs');


%% ------------------------------------------------------------------------
function plot_errors(folder, line_widths, colors, CPs, field_cp, field_int, ...
                     y_label, y_limits, fig_title)
% 2x4 subplots: one per bending position, one line per printed line width

    figure
    h = gobjects(numel(line_widths), 1);   % legend handles

    for pos = 1:8
        subplot(2, 4, pos)
        hold on

        for m = 1:numel(line_widths)
            S = load(fullfile(folder, sprintf('errors_%dmm_pos%d.mat', line_widths(m), pos)));
            h(m) = plot(CPs, S.(field_cp)(CPs), 'Color', colors{m}, 'LineWidth', 1.5);
            plot(10, S.(field_int), 'x', 'Color', colors{m}, 'MarkerSize', 10, 'LineWidth', 2)
        end

        if pos == 1                 % legend only once
            legend(h, compose('%d mm', line_widths), ...
                'Location', 'northoutside', 'Orientation', 'horizontal');
        end
        if mod(pos-1, 4) == 0       % y label only in the left column
            ylabel(y_label)
        end
        if pos > 4                  % x label only in the bottom row
            xlabel('CP')
        end

        title(sprintf('Position %d', pos))
        xlim([0 20])
        ylim(y_limits)
        pbaspect([1 1 1])
        apply_plot_style(gca);
        hold off
    end

    sgtitle(fig_title)
end
