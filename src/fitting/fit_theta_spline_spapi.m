function [theta_spline, d_theta_spline_vals_spapi, x_spline_spapi, y_spline_spapi] = fit_theta_spline_spapi(k, L, theta_ctrl_xmid_all,step,ds)
% Inputs: the spline order (degree+1), an arc-length vector with n elements
% and a tangent-angle vector with n+1 elements.
% Output: a spline of degree (order-1) fitted to these points.

L_reszosszeg=cumsum(L);
%s_values=[step*ds,step*ds+L_reszosszeg];
s_values=[L_reszosszeg(1),L_reszosszeg(1)+L_reszosszeg];
%s_values=s_values;
theta_ctrl_xmid_all=theta_continuous(theta_ctrl_xmid_all);
theta_values=theta_ctrl_xmid_all;

theta_spline = spapi(k,s_values,theta_values);
x_spline_spapi = linspace(min(s_values), max(s_values), (1001-2*step));
y_spline_spapi = fnval(theta_spline, x_spline_spapi);

%% Curvature (kappa) from the spline
d_theta_spline = fnder(theta_spline, 1);

d_theta_spline_vals_spapi = fnval(d_theta_spline, x_spline_spapi);