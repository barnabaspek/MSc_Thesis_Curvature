function [theta_spline, d_theta_spline_vals_spapi, x_spline_spapi, y_spline_spapi] = fit_theta_spline_spapi(k, L, theta_ctrl_xmid_all,step,ds)
% a bemenet a spline orderje (fok+1), egy n elmeből álló ívhosszvektor és
% egy n+1 elemből álló érintőszögvektor
% a kimenet egy ezekre illesztett (order-1)-ed fokú spline

L_reszosszeg=cumsum(L);
%s_values=[step*ds,step*ds+L_reszosszeg];
s_values=[L_reszosszeg(1),L_reszosszeg(1)+L_reszosszeg];
%s_values=s_values;
theta_ctrl_xmid_all=theta_continuous(theta_ctrl_xmid_all);
theta_values=theta_ctrl_xmid_all;

theta_spline = spapi(k,s_values,theta_values);
x_spline_spapi = linspace(min(s_values), max(s_values), (1001-2*step));
y_spline_spapi = fnval(theta_spline, x_spline_spapi);

%% Kappa belőle
d_theta_spline = fnder(theta_spline, 1);

d_theta_spline_vals_spapi = fnval(d_theta_spline, x_spline_spapi);