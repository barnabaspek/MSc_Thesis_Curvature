% add the function folders to the path (works with F5 and with Run Section)
root = fileparts(mfilename('fullpath'));
if ~isfolder(fullfile(root, 'src'))
    root = fileparts(matlab.desktop.editor.getActiveFilename);
end
addpath(genpath(root))
format long
%% Read centers

centers=centers(1:1001,:);
px2mm=cfg.px2mm; % pixel to mm conversion, set in the RUN_ script
s = linspace(0, 10, 1001);
xx=transpose(centers(1:1:end,1)); % x coordinates from the image processing result
yy=transpose(centers(1:1:end,2)); % y coordinates from the image processing result

% conversion and smoothing
xx=(xx-xx(1))*px2mm; % x coordinates converted to mm
yy=(-yy+yy(1))*px2mm; % y coordinates converted to mm
xx=xx-min(xx);
yy=yy-min(yy);
xx=smoothdata(xx,'sgolay',20);
yy=smoothdata(yy,'sgolay',20);

figure(8) % plot of the measured data
plot(xx,yy)
grid on
daspect([1 1 1])
xlabel('x [mm]');
ylabel('y [mm]')
apply_plot_style(gca);
legend('measured data')
title('Measured centerline')

%% Generate control points (CPs)

% Generate CPs 
step = 50; % step size between CPs
window = 6; % each CP is averaged over a window of 2*window+1 points
control_idx = step:step:length(xx)-step; % indices of the measured points around which we average
control_idx_mid = step*3/2:step:length(xx)-3*step/2;
% theta_idx=step/2:1:length(xx)-(step/2)-1;
x_control = zeros(size(control_idx));
y_control = zeros(size(control_idx));

for k = 1:length(control_idx) % for each CP: take the points in the window around it and average them
    idx = control_idx(k)-window : control_idx(k)+window;
    x_control(k) = mean(xx(idx));
    y_control(k) = mean(yy(idx)); % store them
end

for k = 1:length(control_idx_mid) % for each CP: take the points in the window around it and average them
    idx_mid = control_idx_mid(k)-window : control_idx_mid(k)+window;
    x_control_mid(k) = mean(xx(idx_mid));
    y_control_mid(k) = mean(yy(idx_mid)); % store them
end

CP_avg=[x_control; y_control]; % CP coordinates
CP_avg_mid=[x_control_mid; y_control_mid]; 

ds = s(2) - s(1);

figure(9)
plot(xx,yy)
hold on
plot(x_control,y_control, 'ro', ...
    'MarkerSize', 8, ...
    'LineWidth', 1.5)
plot(x_control_mid, y_control_mid, 'rx')

grid on
title('Measured data and control points (CPs)')
daspect([1 1 1])

theta_idx=step/2:1:length(xx)-(step/2)-1;

%% Tangent angle (theta) along the curve 

theta_xmid=[];
CP_xmid=[];

for i=1:(length(s)-(step))
    xx_thetahoz=xx((i):(i+step)); % take step+1 consecutive points
    yy_thetahoz=yy((i):(i+step));

    xx_eltolt_thetahoz=xx_thetahoz-xx(i); % shift the segment to the origin
    yy_eltolt_thetahoz=yy_thetahoz-yy(i);
    eltolt_pontok_thetahoz=[xx_eltolt_thetahoz; yy_eltolt_thetahoz];

    dx_thetahoz = xx_eltolt_thetahoz(end); % for rotating to horizontal
    dy_thetahoz = yy_eltolt_thetahoz(end); % for rotating to horizontal
    thetahoz_forgatni = atan2(dy_thetahoz, dx_thetahoz); % rotation angle

    R_thetahoz = [cos(thetahoz_forgatni) sin(thetahoz_forgatni); -sin(thetahoz_forgatni) cos(thetahoz_forgatni)]; % rotation matrix to horizontal      
    P_thetahoz=R_thetahoz*eltolt_pontok_thetahoz; % coordinates of the rotated segment      
    p_thetahoz = polyfit(P_thetahoz(1,:), P_thetahoz(2,:), 3); % fit a polynomial to the rotated segment
    x_range_thetahoz = linspace(min(P_thetahoz(1, :)), max(P_thetahoz(1, :)), 5001); % 5001 evaluation points for the fitted polynomial
    y_fit_thetahoz=polyval(p_thetahoz,x_range_thetahoz); % evaluate the polynomial
    polinom_pontjai_thetahoz=[x_range_thetahoz;y_fit_thetahoz]; % points of the fitted polynomial

    R_vissza_thetahoz = [cos(thetahoz_forgatni) -sin(thetahoz_forgatni); sin(thetahoz_forgatni) cos(thetahoz_forgatni)]; % rotate back to the original angle
    polinom_pontjai_vissza_forg_th=R_vissza_thetahoz* polinom_pontjai_thetahoz; % rotate back to the original angle

    dp_thetahoz=polyder(p_thetahoz); % derivative of the horizontal polynomial
    y_fit_dp_thetahoz=polyval(dp_thetahoz,x_range_thetahoz); % evaluate the derivative at the same 5001 points 
    polinom_pontjai_dp_thetahoz=[x_range_thetahoz;y_fit_dp_thetahoz]; % store as a vector

    % Theta_x_mid 
    x_mid = x_range_thetahoz(round(length(x_range_thetahoz)/2+1/2));% same as mean(x_range_thetahoz): the middle of the 5001 points
    x_mid_meredekseg = polyval(dp_thetahoz, x_mid); % slope at x_mid
    theta_ctrl_xmid = atan(x_mid_meredekseg)+thetahoz_forgatni; % tangent angle of the original curve: slope angle plus the rotation angle
    theta_xmid = [theta_xmid, theta_ctrl_xmid]; % collect the values: theta along the curve (sliding window)

    %CP_xmid
    kontroll_pontok_xmid = [x_range_thetahoz(round(length(x_range_thetahoz)/2+1/2));y_fit_thetahoz(round(length(x_range_thetahoz)/2+1/2))]; % middle point of the rotated polynomial
    p_rotated_xmid = R_vissza_thetahoz  * kontroll_pontok_xmid; % rotate back
    kontroll_pontok_helyes_xmid=[p_rotated_xmid(1)+xx(i);p_rotated_xmid(2)+yy(i)]; % shift back to the original position
    CP_xmid=[CP_xmid, kontroll_pontok_helyes_xmid]; % collect the points along the curve (sliding window)
end

% smooth theta 
theta_xmid=theta_continuous(theta_xmid); % remove 2*pi jumps

[s_raw,theta_xmid_smooth,kappa_spaps_der,dx_raw, dy_raw,s_raw_ossz,x_raw_ossz, y_raw_ossz]=theta_smoothing(xx,yy,theta_xmid,step,ds);%smoothdata(theta_xmid,'sgolay',151);

figure(10)
plot(theta_idx, theta_xmid_smooth)
title('Theta xmid(s) - smoothed')
xlabel('idx');
ylabel('theta xmid');

% take every step-th value (_19: with step=50 there are 19 CPs)
theta_xmid_19=theta_xmid_smooth(control_idx-step/2); % minus step/2 because theta starts at index step/2
CP_xmid_19=CP_xmid(:,(step/2:step:end));

figure(11)
plot(CP_xmid_19(1,:),CP_xmid_19(2,:), 'bx')
hold on
plot(x_control,y_control, 'rx')
title('Control points: xmid method (x) vs. window average (x)')
xlabel('x');
ylabel('y');
hold off

%% L (arc length between CPs, from polynomials)
for i=1:length(x_control)-1 % one segment fewer than CPs
    x_forgatni=xx(i*step:(i+1)*step); % points between two CPs
    y_forgatni=yy(i*step:(i+1)*step); 
    x_eltolt=x_forgatni-xx(i*step); % shift to the origin
    y_eltolt=y_forgatni-yy(i*step);
    eltolt_pontok=[x_eltolt; y_eltolt]; % store as a vector

    R = [cos(theta_xmid_19(i)) sin(theta_xmid_19(i)); -sin(theta_xmid_19(i)) cos(theta_xmid_19(i))]; % rotate by the tangent angle at the CP
    P=R*eltolt_pontok; % rotated points
    p = polyfit(P(1,:), P(2,:), 3); % fit a cubic polynomial
    x_range = linspace(min(P(1, :)), max(P(1, :)), 5001); % 5001 evaluation points
    y_fit=polyval(p,x_range); % evaluate
    polinom_pontjai=[x_range;y_fit]; % store as a vector
    dp=polyder(p); % derivative of the polynomial

    dx_polinom=diff(polinom_pontjai(1, :)); % change in x
    dy_polinom=diff(polinom_pontjai(2, :)); % change in y
    ivhossz=sqrt(dx_polinom.^2 + dy_polinom.^2); % 5000 small segment lengths 
    ivhossz_ossz=[0, cumsum(ivhossz)]; % cumulative arc length
    total_ivhossz = ivhossz_ossz(end); % total length of the polynomial
    L(i)=total_ivhossz; % arc length of this segment

    R_vissza = [cos(theta_xmid_19(i)) -sin(theta_xmid_19(i)); sin(theta_xmid_19(i)) cos(theta_xmid_19(i))];
    polinom_pontjai_vissza_forg=R_vissza* polinom_pontjai; % rotate back
end
%% I. Spline - spline(...)

[theta_spline, d_theta_spline_vals, x_spline, y_spline, s_values] = fit_theta_spline_3rd(L, theta_xmid_19,step,ds);

s_values_plot=s_values(2:end-1);

k_CP_spline = interp1(x_spline, d_theta_spline_vals, s_values, 'linear', 'extrap'); % spline values at the CPs
s_values_mid=(s_values(1:end-1)+s_values(2:end))/2; 
k_CPM_spline = interp1(x_spline, d_theta_spline_vals, s_values_mid, 'linear', 'extrap'); % spline values at the CPs
k_CPatl_spline=(k_CPM_spline(1:end-1)+k_CPM_spline(2:end))/2;

figure(12) % check which points the spline is fitted to
plot(s_values, theta_xmid_19, 'x')
hold on
legend('theta_CP','theta_CPM')
title('Points the splines are fitted to - 3rd deg')

figure(13) % Theta - 3rd deg spline
plot(x_spline, y_spline, 'Color', [0.0 0.5 0.0]);
hold on
plot(s_values, theta_xmid_19, 'k+');
grid on
xlabel('s [mm]')
ylabel('theta [rad]')
legend('3rd deg','fitting points')
title('Theta - 3rd deg spline')
hold off
apply_plot_style(gca);

figure(14) % Kappa - 3rd deg spline
plot(x_spline, d_theta_spline_vals)
hold on
plot(s_values,k_CP_spline, 'ro')
plot(s_values_mid, k_CPM_spline, 'bo')
plot(s_values(2:end-1), k_CPatl_spline, 'rx')
grid on
xlabel('s');
ylabel('kappa');
legend('3rd deg spline')
title('Kappa - 3rd deg spline');
hold off

figure(15) % Kappa - 3rd deg spline
%         plot(s, kappa, 'Color', [0.4 0.8 1])
hold on
plot(x_spline, d_theta_spline_vals, 'Color', [0 0.4470 0.7410])
legend('original','3rd deg')
xlabel('s [mm]');
ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
title('Curvature - 3rd deg spline')
grid on
apply_plot_style(gca);

figure(16) % Kappa - 3rd deg spline
%         plot(s, kappa, 'Color', [0.4 0.8 1])
hold on
plot(x_spline, d_theta_spline_vals, 'Color', [0 0.4470 0.7410])
plot(s_values(2:end-1), k_CPatl_spline, 'r+','MarkerSize', 8)
plot(s_values(2:end-1), k_CPatl_spline, 'r-')
legend('3rd deg','smoothed')
xlabel('s [mm]');
ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
title('Curvature - 3rd deg spline with smoothed values at the CPs')
grid on
apply_plot_style(gca);

%% II. Spline - spapi(...)
[theta_spline, d_theta_spline_vals_spapi, x_spline_spapi, y_spline_spapi] = fit_theta_spline_spapi(3, L, theta_xmid_19,step,ds);

k_CP_spapi = interp1(x_spline, d_theta_spline_vals_spapi, s_values, 'linear', 'extrap'); % spline values at the CPs
s_values_mid=(s_values(1:end-1)+s_values(2:end))/2; 
k_CPM_spapi = interp1(x_spline, d_theta_spline_vals_spapi, s_values_mid, 'linear', 'extrap'); % spline values at the CPs
k_CPatl_spapi=(k_CPM_spapi(1:end-1)+k_CPM_spapi(2:end))/2;

figure(17) % Theta - Spapi
plot(x_spline_spapi, y_spline_spapi);
hold on
plot(s_values, theta_xmid_19, 'ro');
grid on
xlabel('s')
ylabel('theta')
legend('spapi','input CPs')
title('Theta - Spapi')
hold off

figure(18) % Kappa - Spapi
plot(x_spline_spapi, d_theta_spline_vals_spapi)
hold on
plot(s_values,k_CP_spapi, 'ro')
plot(s_values_mid, k_CPM_spapi, 'bo')
plot(s_values(2:end-1), k_CPatl_spapi, 'rx')
grid on
xlabel('s');
ylabel('kappa');
legend('spapi')
title('Kappa - Spapi');

%% III. Spline - fit_theta_spline_2nd(...)

[kappaCP, s_values]=fit_theta_spline_2nd(L,theta_xmid_19,0.05,step,ds);

L_reszosszeg=cumsum(L);
s_values=[L_reszosszeg(1),L_reszosszeg(1)+L_reszosszeg];
s_values_mid=(s_values(1:end-1)+s_values(2:end))/2; 

k_CPM_spline2=(kappaCP(2:end)+kappaCP(1:end-1))/2;
k_CPatl_spline2=(k_CPM_spline2(2:end)+k_CPM_spline2(1:end-1))/2;

figure(19);
plot(s_values,kappaCP) % values from fit_theta_spline_2nd
hold on
plot(s_values_mid, k_CPM_spline2, 'bo')
plot(s_values(2:end-1),k_CPatl_spline2, 'ro')
legend('2nd deg','2nd deg mid')
title('Kappa - 2nd deg spline');
xlabel('s');
ylabel('kappa');

figure(20);
%     plot(s, kappa, 'Color', [0.4 0.8 1])
hold on
plot(s_values,kappaCP, 'Color', [0 0.4470 0.7410]) % values from fit_theta_spline_2nd
legend('original','2nd deg')
xlabel('s [mm]');
ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
title('Curvature - 2nd deg spline')
grid on
apply_plot_style(gca);

figure(21);
%     plot(s, kappa, 'Color', [0.4 0.8 1])
hold on
plot(s_values(end)-s_values,kappaCP, 'Color', [0 0.4470 0.7410]) % values from fit_theta_spline_2nd
plot(s_values(end)-s_values(2:end-1),k_CPatl_spline2, 'r+','MarkerSize', 8)
plot(s_values(end)-s_values(2:end-1),k_CPatl_spline2, 'r-')
legend('2nd deg','smoothed')
xlabel('s [mm]');
ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
title('Curvature - 2nd deg spline with smoothed values at the CPs')
grid on
apply_plot_style(gca);

%%
x_control_plot=x_control(2:end-1);

%% Fit lines to the two straight branches of the curvature distribution

range=[0.05, 0.45, 0.55, 0.95];
x_min=min( x_control_plot);
x_max=max( x_control_plot);
x_diff=x_max-x_min;
x_locs=x_diff.*range+x_min;
linP1_idx=( x_control_plot >= x_locs(1)) & ( x_control_plot <= x_locs(2));
linP2_idx=( x_control_plot >= x_locs(3)) & ( x_control_plot <= x_locs(4));
linP1_idx_spaps=( dx_raw >= x_locs(1)) & ( dx_raw <= x_locs(2));
linP2_idx_spaps=( dx_raw >= x_locs(3)) & ( dx_raw <= x_locs(4));

linearPoints1_x_control= x_control_plot(linP1_idx);
linearPoints2_x_control= x_control_plot(linP2_idx);

linearPoints1_dx_raw= dx_raw(linP1_idx_spaps);
linearPoints2_dx_raw= dx_raw(linP2_idx_spaps);

% ----- kappa values at the CPs inside the fitting ranges ------- %

linearPoints1_spline=k_CPatl_spline(linP1_idx);
linearPoints2_spline=k_CPatl_spline(linP2_idx);

linearPoints1_spapi=k_CPatl_spapi(linP1_idx);
linearPoints2_spapi=k_CPatl_spapi(linP2_idx);

linearPoints1_spline2=k_CPatl_spline2(linP1_idx);
linearPoints2_spline2=k_CPatl_spline2(linP2_idx);

linearPoints1_spaps=kappa_spaps_der(linP1_idx_spaps);
linearPoints2_spaps=kappa_spaps_der(linP2_idx_spaps);

linP1_spline = polyfit(linearPoints1_x_control, linearPoints1_spline, 1);
linP2_spline = polyfit(linearPoints2_x_control, linearPoints2_spline, 1);

linP1_spapi = polyfit(linearPoints1_x_control, linearPoints1_spapi, 1);
linP2_spapi = polyfit(linearPoints2_x_control, linearPoints2_spapi, 1);

linP1_spline2 = polyfit(linearPoints1_x_control, linearPoints1_spline2, 1);
linP2_spline2 = polyfit(linearPoints2_x_control, linearPoints2_spline2, 1);

linP1_spaps = polyfit(linearPoints1_dx_raw, linearPoints1_spaps, 1);
linP2_spaps = polyfit(linearPoints2_dx_raw, linearPoints2_spaps, 1);

m1_spline = linP1_spline(1);  b1_spline = linP1_spline(2);
m2_spline = linP2_spline(1);  b2_spline = linP2_spline(2);

m1_spapi = linP1_spapi(1);  b1_spapi = linP1_spapi(2);
m2_spapi = linP2_spapi(1);  b2_spapi = linP2_spapi(2);

m1_spline2 = linP1_spline2(1);  b1_spline2 = linP1_spline2(2);
m2_spline2 = linP2_spline2(1);  b2_spline2 = linP2_spline2(2);

m1_spaps = linP1_spaps(1);  b1_spaps = linP1_spaps(2);
m2_spaps = linP2_spaps(1);  b2_spaps = linP2_spaps(2);

% x_intersect = (b2 - b1) / (m1 - m2);
% y_intersect = m1 * x_intersect + b1;
% m1 = linP1(1);  b1 = linP1(2);
% m2 = linP2(1);  b2 = linP2(2);

x_intersect_spline = (b2_spline - b1_spline) / (m1_spline - m2_spline);
y_intersect_spline = m1_spline * x_intersect_spline + b1_spline;

x_intersect_spapi = (b2_spapi - b1_spapi) / (m1_spapi - m2_spapi);
y_intersect_spapi = m1_spapi * x_intersect_spapi + b1_spapi;

x_intersect_spline2 = (b2_spline2 - b1_spline2) / (m1_spline2 - m2_spline2);
y_intersect_spline2 = m1_spline2 * x_intersect_spline2 + b1_spline2;

x_intersect_spaps = (b2_spaps - b1_spaps) / (m1_spaps - m2_spaps);
y_intersect_spaps = m1_spaps * x_intersect_spaps + b1_spaps;

%% Summary figure: spaps curvature, the other 3 methods at the CPs, and kappa_max of the 4 methods from the line fits
figure(23)
plot( x_control_plot, k_CPatl_spline, 'ro') % curvature at the CPs - spline
hold on
plot( x_control_plot, k_CPatl_spapi, 'mo') % curvature at the CPs - spapi
plot( x_control_plot,k_CPatl_spline2, 'ko') % curvature at the CPs - spline2
plot(dx_raw, kappa_spaps_der, 'b') % curvature along the whole curve - spaps

plot(x_intersect_spline, y_intersect_spline, "rx")
plot(x_intersect_spapi, y_intersect_spapi, "mx")
plot(x_intersect_spline2, y_intersect_spline2, "kx")
plot(x_intersect_spaps, y_intersect_spaps, "bx")

xline(linearPoints1_x_control(1), '--r')
xline(linearPoints1_x_control(end), '--r')
xline(linearPoints2_x_control(1), '--r')
xline(linearPoints2_x_control(end), '--r')

legend('3rd deg', 'spapi', '2nd deg','spaps','','','','','fitting limits')
xlabel('x');
ylabel('kappa');
grid on
title('Curvature distribution along x');
