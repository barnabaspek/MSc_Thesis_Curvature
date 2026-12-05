%% Generated 3-point bending: comparison with the known curvature
% Validation of the curvature estimation on generated 3-point bending curves
% with known (reference) curvature (x_3P, kappa_3P).
%
% Run it AFTER main_curvature_estimation.m: it uses the results of the
% curvature estimation from the workspace.
% The reference curve is selected by cfg.position (set in RUN_analysis_3P_bending.m).

% reference curvature of the 8 positions (piecewise linear):
% kappa = 0 up to x(2), rises linearly to kappa_max at x(3),
% falls back to 0 at x(4) and stays 0 up to x(5)
x_3P_all = [0 15   65   115   120
            0 15   65   115   120
            0 15   65   115   120
            0 14.5 64.5 114.5 120
            0 14   64   114   120
            0 12.5 62.5 112.5 120
            0 10.5 60.5 110.5 120
            0 8    58   108   120];
kappa_max_3P = [0.0024 0.0048 0.0059 0.0115 0.0164 0.0205 0.0259 0.0283];

x_3P     = x_3P_all(cfg.position, :);
kappa_3P = [0 0 kappa_max_3P(cfg.position) 0 0];

figure(24)
plot( x_control_plot, k_CPatl_spline,'o','Color','r','MarkerSize',10,'LineWidth',1.5) % curvature at the CPs - spline
hold on
% plot( x_control_plot, k_CPatl_spapi, 'mo') % curvature at the CPs - spapi
plot( x_control_plot,k_CPatl_spline2,'o','Color','k','MarkerSize',10,'LineWidth',1.5) % curvature at the CPs - spline2
% plot(dx_raw, kappa_spaps_der, 'b') % curvature along the whole curve - spaps
plot(x_3P,kappa_3P,'--','Color',[0 0.4 0],'LineWidth',1.5)
legend('3rd deg',  '2nd deg')
xlabel('x [mm]');
ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
title('Curvature at the CPs vs. reference (3-point bending)')
grid on
apply_plot_style(gca);

%% 19 CPs instead of 17 (CPs instead of midpoints)

figure(25)
% plot( x_control_plot, k_CPatl_spline2,'o','Color','r','MarkerSize',10,'LineWidth',1.5) % curvature at the CPs - spline
hold on
% plot( x_control_plot, k_CPatl_spapi, 'mo') % curvature at the CPs - spapi
plot( x_control,k_CP_spline,'o','Color','k','MarkerSize',10,'LineWidth',1.5) % curvature at the CPs - spline2
% plot(dx_raw, kappa_spaps_der, 'b') % curvature along the whole curve - spaps
plot(x_3P,kappa_3P,'--','Color',[0 0.4 0],'LineWidth',1.5)
legend('2nd deg','3rd deg')
xlabel('x [mm]');
ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
title('Curvature at all 19 CPs vs. reference')
grid on
apply_plot_style(gca);

%%
figure(26)
plot( x_control_plot, k_CPatl_spline,'o','Color','r','MarkerSize',10,'LineWidth',1.5) % curvature at the CPs - spline
hold on
% plot( x_control_plot, k_CPatl_spapi, 'mo') % curvature at the CPs - spapi
plot( x_control_plot,k_CPatl_spline2,'o','Color','k','MarkerSize',10,'LineWidth',1.5) % curvature at the CPs - spline2
% plot(dx_raw, kappa_spaps_der, 'b') % curvature along the whole curve - spaps

plot(x_intersect_spline, y_intersect_spline,'x','Color','r','MarkerSize',10,'LineWidth',1.5)
% plot(x_intersect_spapi, y_intersect_spapi, "mx")
plot(x_intersect_spline2, y_intersect_spline2,'x','Color','k','MarkerSize',10,'LineWidth',1.5)
% plot(x_intersect_spaps, y_intersect_spaps, "bx")
plot(x_3P,kappa_3P,'--','Color',[0 0.4 0],'LineWidth',1.5)

xline(linearPoints1_x_control(1), '--r')
xline(linearPoints1_x_control(end), '--r')
xline(linearPoints2_x_control(1), '--r')
xline(linearPoints2_x_control(end), '--r')

xlabel('x [mm]');
ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
title('Curvature distribution with \kappa_{max} from the line fits')
grid on
apply_plot_style(gca);
legend('3rd deg',  '2nd deg','3rd deg fit','2nd deg fit', 'original','fitting limits')

%% 3-point bending: comparison with the reference - absolute and relative errors

kappa_control_3P = interp1( ...
    x_3P, ...
    kappa_3P, ...
    x_control_plot, ...
    'linear', ...
    0);
kappa_control_3P(isnan(kappa_control_3P)) = 0;

rel_hiba1 = 100*(k_CPatl_spline  - kappa_control_3P) ./ kappa_control_3P;
rel_hiba2 = 100*(k_CPatl_spline2 - kappa_control_3P) ./ kappa_control_3P;
rel_hiba_intersect = 100*(y_intersect_spline - max(kappa_control_3P)) ./ max(kappa_control_3P);
rel_hiba_intersect2 = 100*(y_intersect_spline2 - max(kappa_control_3P)) ./ max(kappa_control_3P);

abs_hiba1 = k_CPatl_spline  - kappa_control_3P
abs_hiba2 = k_CPatl_spline2 - kappa_control_3P
abs_hiba_intersect = y_intersect_spline  - kappa_control_3P(9)
abs_hiba_intersect2 = y_intersect_spline2 - kappa_control_3P(9)

figure(27)
plot(rel_hiba1,'o','Color','r','MarkerSize',10,'LineWidth',1.5)
hold on
plot(rel_hiba2,'o','Color','k','MarkerSize',10,'LineWidth',1.5)
xlabel('control point [-]');
ylabel('relative error [%]')
title('Relative error at the CPs')
grid on
apply_plot_style(gca);
legend('3rd deg',  '2nd deg')
xlim([0 17])
yline(0,'--','Color',[0 0.4 0],'LineWidth',1.5)

figure(28)
plot(rel_hiba1,'o','Color','r','MarkerSize',10,'LineWidth',1.5)
hold on
plot(rel_hiba2,'o','Color','k','MarkerSize',10,'LineWidth',1.5)
plot(9, rel_hiba_intersect,'x','Color','r','MarkerSize',10,'LineWidth',1.5)
plot(9, rel_hiba_intersect2,'x','Color','k','MarkerSize',10,'LineWidth',1.5)
yline(0,'--','Color',[0 0.4 0],'LineWidth',1.5)
xlabel('control point [-]');
ylabel('relative error [%]')
title('Relative error at the CPs incl. \kappa_{max}')
grid on
apply_plot_style(gca);
legend('3rd deg',  '2nd deg')
xlim([0 20])
ylim([-20 50])

figure(29)
plot(abs_hiba1,'o','Color','r','MarkerSize',10,'LineWidth',1.5)
hold on
plot(abs_hiba2,'o','Color','k','MarkerSize',10,'LineWidth',1.5)
yline(0,'--','Color',[0 0.4 0],'LineWidth',1.5)
xlabel('control point [-]');
ylabel('absolute error [1/mm]')
title('Absolute error at the CPs')
grid on
apply_plot_style(gca);
legend('3rd deg',  '2nd deg', '')
xlim([0 17])
ylim([-3e-3 3e-3])

figure(30)
plot(abs_hiba1,'o','Color','r','MarkerSize',10,'LineWidth',1.5)
hold on
plot(abs_hiba2,'o','Color','k','MarkerSize',10,'LineWidth',1.5)
plot(9, abs_hiba_intersect,'x','Color','r','MarkerSize',10,'LineWidth',1.5)
plot(9, abs_hiba_intersect2,'x','Color','k','MarkerSize',10,'LineWidth',1.5)
yline(0,'--','Color',[0 0.4 0],'LineWidth',1.5)
xlabel('control point [-]');
ylabel('absolute error [1/mm]')
title('Absolute error at the CPs incl. \kappa_{max}')
grid on
apply_plot_style(gca);
legend('3rd deg',  '2nd deg', '')
xlim([0 20])
ylim([-2e-3 5e-3])

%% 3-point bending: comparison with the reference at 19 CPs - absolute and relative errors
kappa_control_3P_19 = interp1( ...
    x_3P, ...
    kappa_3P, ...
    x_control, ...
    'linear', ...
    0);
kappa_control_3P_19(isnan(kappa_control_3P_19)) = 0;

rel_hiba_19 = 100*(k_CP_spline  - kappa_control_3P_19) ./ kappa_control_3P_19;
abs_hiba_19 = k_CP_spline  - kappa_control_3P_19

rel_hiba_int = 100*(y_intersect_spline  - kappa_control_3P_19(10)) ./ kappa_control_3P_19(10);
abs_hiba_int = y_intersect_spline  - kappa_control_3P_19(10)
