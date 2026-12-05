%% Generate a test curve with noise

s = linspace(0, 10, 1001);
    % kappa =0.01*s.^2+sin(s*3*pi/max(s))*0.2;
    kappa = sin(s*3*pi/max(s))*0.2;
    % kappa= 0.02*s; % curvature profile
    theta = cumtrapz(s, kappa); % tangent angles
    
    x = cumtrapz(s, cos(theta)); % points of the curve
    y = cumtrapz(s, sin(theta));
    
    xhiba= randn(size(x))*0.01/2; % measurement accuracy is +-0.01 (with 0.01/2)
    yhiba= randn(size(x))*0.01/2;
    xx=x+xhiba;
    yy=y+yhiba;

    % Generate control points (CPs) 
    step = step_valtozo;
    window = 6;
    control_idx = step:step:length(xx)-step;
    control_idx_mid = step/2:step:length(xx)-step/2;
    theta_idx=step/2:1:length(xx)-(step/2)-1;
    x_control = zeros(size(control_idx));
    y_control = zeros(size(control_idx));

    kappaCP_eredeti=kappa(control_idx);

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

CP_avg=[x_control; y_control];
CP_avg_mid=[x_control_mid; y_control_mid];

ds = s(2) - s(1);
dx_ds = gradient(xx, ds);
dy_ds = gradient(yy, ds);
theta_der = atan2(dy_ds, dx_ds);

for j=1:length(x_control)
   thetas_controll(j) = theta_der(j*step);
end

theta_avg=theta_continuous(theta_der);

%             figure(1)
%             plot(xx,yy)
%             grid on
%             title('Curve with noise')
    
    %% Tangent angle (theta) and CPs 
% each segment of length step is rotated to horizontal, then theta and the CP are determined at its middle (xmid)
% with step=50 this gives 951 values; the values at the CPs are taken from these (theta_xmid_19, CP_xmid_19)
% this gives more accurate values for the next steps

theta_xmid=[];
CP_xmid=[];
%(length(s)-(step))
for i=1:(length(s)-(step))
 xx_thetahoz=xx((i):(i+step));
 yy_thetahoz=yy((i):(i+step));
 xx_eltolt_thetahoz=xx_thetahoz-xx(i); % shift the segment to the origin
 yy_eltolt_thetahoz=yy_thetahoz-yy(i);
 
 eltolt_pontok_thetahoz=[xx_eltolt_thetahoz; yy_eltolt_thetahoz];
 dx_thetahoz = xx_eltolt_thetahoz(end); % for rotating to horizontal
 dy_thetahoz = yy_eltolt_thetahoz(end);
 thetahoz_forgatni = atan2(dy_thetahoz, dx_thetahoz);

 R_thetahoz = [cos(thetahoz_forgatni) sin(thetahoz_forgatni); -sin(thetahoz_forgatni) cos(thetahoz_forgatni)];      
 P_thetahoz=R_thetahoz*eltolt_pontok_thetahoz;       
 p_thetahoz = polyfit(P_thetahoz(1,:), P_thetahoz(2,:), 3);
 x_range_thetahoz = linspace(min(P_thetahoz(1, :)), max(P_thetahoz(1, :)), 5001); % 5001 evaluation points for the fitted polynomial
 y_fit_thetahoz=polyval(p_thetahoz,x_range_thetahoz);
 polinom_pontjai_thetahoz=[x_range_thetahoz;y_fit_thetahoz];       
 R_vissza_thetahoz = [cos(thetahoz_forgatni) -sin(thetahoz_forgatni); sin(thetahoz_forgatni) cos(thetahoz_forgatni)];
 polinom_pontjai_vissza_forg_th=R_vissza_thetahoz* polinom_pontjai_thetahoz;

 dp_thetahoz=polyder(p_thetahoz);
 y_fit_dp_thetahoz=polyval(dp_thetahoz,x_range_thetahoz);
 polinom_pontjai_dp_thetahoz=[x_range_thetahoz;y_fit_dp_thetahoz];

% Theta_x_mid 
    x_mid = x_range_thetahoz(round(length(x_range_thetahoz)/2+1/2));% same as mean(x_range_thetahoz)
    x_mid_meredekseg = polyval(dp_thetahoz, x_mid);
    theta_ctrl_xmid = atan(x_mid_meredekseg)+thetahoz_forgatni;
    theta_xmid = [theta_xmid, theta_ctrl_xmid];

%CP_xmid
    kontroll_pontok_xmid = [x_range_thetahoz(round(length(x_range_thetahoz)/2+1/2));y_fit_thetahoz(round(length(x_range_thetahoz)/2+1/2))];
    p_rotated_xmid = R_vissza_thetahoz  * kontroll_pontok_xmid;
    kontroll_pontok_helyes_xmid=[p_rotated_xmid(1)+xx(i);p_rotated_xmid(2)+yy(i)];
    CP_xmid=[CP_xmid, kontroll_pontok_helyes_xmid];

end

% smooth theta 
theta_xmid=theta_continuous(theta_xmid);
[s_raw,theta_xmid_smooth,kappa_spaps_der]=theta_smoothing(xx,yy,theta_xmid,step,ds);%smoothdata(theta_xmid,'sgolay',151);

% take every step-th value (_19: with step=50 there are 19 CPs)
theta_xmid_19=theta_xmid_smooth(control_idx-step/2);
CP_xmid_19=CP_xmid(:,(step/2:step:end));
theta_xmid_19_mid=theta_xmid_smooth(1:step:end);  

%% Curvature from spaps

k_CP_spaps = interp1(s_raw, kappa_spaps_der, control_idx/100, 'linear', 'extrap'); % spaps spline values at the CPs


%% L (arc length between CPs, from polynomials)
for i=1:length(x_control)-1

 x_forgatni=xx(i*step:(i+1)*step);
 y_forgatni=yy(i*step:(i+1)*step);
 x_eltolt=x_forgatni-xx(i*step);
 y_eltolt=y_forgatni-yy(i*step);
 eltolt_pontok=[x_eltolt; y_eltolt];

 R = [cos(theta_xmid_19(i)) sin(theta_xmid_19(i)); -sin(theta_xmid_19(i)) cos(theta_xmid_19(i))];
 P=R*eltolt_pontok;
 p = polyfit(P(1,:), P(2,:), 3);
 x_range = linspace(min(P(1, :)), max(P(1, :)), 5001);
 y_fit=polyval(p,x_range);
 polinom_pontjai=[x_range;y_fit];
 dp=polyder(p);

 dx_polinom=diff(polinom_pontjai(1, :));
 dy_polinom=diff(polinom_pontjai(2, :));
 ivhossz=sqrt(dx_polinom.^2 + dy_polinom.^2);
 ivhossz_ossz=[0, cumsum(ivhossz)];
 total_ivhossz = ivhossz_ossz(end);
 L(i)=total_ivhossz;

 R_vissza = [cos(theta_xmid_19(i)) -sin(theta_xmid_19(i)); sin(theta_xmid_19(i)) cos(theta_xmid_19(i))];
 polinom_pontjai_vissza_forg=R_vissza* polinom_pontjai;
end

%% L (arc length between CPs, from polynomials) - MID
for i=1:length(x_control_mid)-1

 x_forgatni=xx(i*step-step/2:(i+1)*step-step/2); % rotate the segments between the mid CPs
 y_forgatni=yy(i*step-step/2:(i+1)*step-step/2);
 x_eltolt=x_forgatni-xx(i*step-step/2);
 y_eltolt=y_forgatni-yy(i*step-step/2);
 eltolt_pontok=[x_eltolt; y_eltolt];

 R = [cos(theta_xmid_19_mid(i)) sin(theta_xmid_19_mid(i)); -sin(theta_xmid_19_mid(i)) cos(theta_xmid_19_mid(i))];
 P=R*eltolt_pontok;
 p = polyfit(P(1,:), P(2,:), 3);
 x_range = linspace(min(P(1, :)), max(P(1, :)), 5001);
 y_fit=polyval(p,x_range);
 polinom_pontjai=[x_range;y_fit];
 dp=polyder(p);

 dx_polinom=diff(polinom_pontjai(1, :));
 dy_polinom=diff(polinom_pontjai(2, :));
 ivhossz=sqrt(dx_polinom.^2 + dy_polinom.^2);
 ivhossz_ossz=[0, cumsum(ivhossz)];
 total_ivhossz = ivhossz_ossz(end);
 L_mid(i)=total_ivhossz;

 R_vissza = [cos(theta_xmid_19(i)) -sin(theta_xmid_19(i)); sin(theta_xmid_19(i)) cos(theta_xmid_19(i))];
 polinom_pontjai_vissza_forg=R_vissza* polinom_pontjai;
end

%% I. Spline - spline(...)

[theta_spline, d_theta_spline_vals, x_spline, y_spline, s_values] = fit_theta_spline_3rd(L, theta_xmid_19,step,ds);
[theta_spline_mid, d_theta_spline_vals_mid, x_spline_mid, y_spline_mid, s_values_mid] = fit_theta_spline_3rd_mid(L_mid, theta_xmid_19_mid,step,ds);

k_CP_spline = interp1(x_spline, d_theta_spline_vals, control_idx/100, 'linear', 'extrap'); % spline values at the CPs
k_CP_spline_mid = interp1(x_spline_mid, d_theta_spline_vals_mid, control_idx_mid/100, 'linear', 'extrap'); % shifted spline values at the mid CPs (CPM)
k_CPM_spline = interp1(control_idx_mid/100, k_CP_spline_mid, control_idx/100, 'linear', 'extrap'); % midpoints of the segments through the shifted spline values at the CPMs

%% II. Spline - spapi(...)
[theta_spline, d_theta_spline_vals_spapi, x_spline_spapi, y_spline_spapi] = fit_theta_spline_spapi(4, L, theta_xmid_19,step,ds);
[theta_spline_mid, d_theta_spline_vals_spapi_mid, x_spline_spapi_mid, y_spline_spapi_mid] = fit_theta_spline_spapi_mid(3, L_mid, theta_xmid_19_mid,step,ds);

k_CP_spapi = interp1(x_spline_spapi, d_theta_spline_vals_spapi, control_idx/100, 'linear', 'extrap'); % spline (spapi) values at the CPs
k_CP_spapi_mid = interp1(x_spline_spapi_mid, d_theta_spline_vals_spapi_mid, control_idx_mid/100, 'linear', 'extrap'); % shifted spline (spapi_mid) values at the CPMs
k_CPM_spapi = interp1(control_idx_mid/100, k_CP_spapi_mid, control_idx/100, 'linear', 'extrap'); % midpoints of the segments through the shifted spline (spapi_mid) values at the CPMs (values at the CPs)

%% III. Spline - fit_theta_spline_2nd(...)

kappaCP=fit_theta_spline_2nd(L,theta_xmid_19,0.05,step,ds);
kappaCP_mid=fit_theta_spline_2nd_mid(L_mid,theta_xmid_19_mid,0.05,step,ds);

L_reszosszeg=cumsum(L);
L_reszosszeg_mid=cumsum(L_mid);
s_values=[step*ds,step*ds+L_reszosszeg];
s_valuesM=[step/2*ds,step/2*ds+L_reszosszeg_mid];

k_CPM_spline2=(kappaCP_mid(2:end)+kappaCP_mid(1:end-1))/2;
