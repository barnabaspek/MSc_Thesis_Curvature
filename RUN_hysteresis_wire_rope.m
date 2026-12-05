%% Wire rope: curvature - bending moment (hysteresis) curve
% Plots the maximum bending moment against the maximum curvature for the
% 55 loading states, for each curvature estimation method.
%
% Inputs (wire_rope_measurement/results folder):
%   y_intersects_all.mat   kappa_max of every state, for each method
%   M_max_all.mat          maximum bending moment of every state

% folder of this script (works with F5 and with Run Section)
here = fileparts(mfilename('fullpath'));
if ~isfile(fullfile(here, 'RUN_hysteresis_wire_rope.m'))
    here = fileparts(matlab.desktop.editor.getActiveFilename);
end
addpath(genpath(fullfile(here, 'src')))   % apply_plot_style

load(fullfile(here, 'wire_rope_measurement', 'results', 'y_intersects_all.mat'))
load(fullfile(here, 'wire_rope_measurement', 'results', 'M_max_all.mat'))

%% Plot
figure()
plot(y_intersects_spline,  M_max_all, '-o', 'MarkerSize', 4)
hold on
plot(y_intersects_spapi,   M_max_all, '-s', 'MarkerSize', 4)
plot(y_intersects_spline2, M_max_all, '-^', 'MarkerSize', 4)
plot(y_intersects_spaps,   M_max_all, '-d', 'MarkerSize', 4)
plot(y_intersects_spline(1), M_max_all(1), 'kx', 'MarkerSize', 12, 'LineWidth', 2)
hold off

xlabel('$\kappa_{max}$ [1/mm]', 'Interpreter', 'latex')
ylabel('$M_{max}$ [Nmm]', 'Interpreter', 'latex')
legend('3rd deg spline', 'spapi', '2nd deg spline', 'spaps', 'start', ...
    'Location', 'northwest')
title('Wire rope: curvature - bending moment curve (loading and unloading)')
apply_plot_style(gca);
