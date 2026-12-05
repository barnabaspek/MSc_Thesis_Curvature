function [theta_spline_mid, d_theta_spline_vals_spapi_mid, x_spline_spapi_mid, y_spline_spapi_mid] = fit_theta_spline_spapi_mid(k, L, theta_ctrl_xmid_all,step,ds)
% Inputs: the spline order (degree+1), an arc-length vector with n elements
% and a tangent-angle vector with n+1 elements.
% Output: a spline of degree (order-1) fitted to these points.

L_reszosszeg=cumsum(L);
s_values_mid=[step/2*ds,step/2*ds+L_reszosszeg];
%s_values=s_values;
theta_ctrl_xmid_all=theta_continuous(theta_ctrl_xmid_all);
theta_values=theta_ctrl_xmid_all;

theta_spline_mid = spapi(k,s_values_mid,theta_values);
x_spline_spapi_mid = linspace(min(s_values_mid), max(s_values_mid), (1001-2*step));
y_spline_spapi_mid = fnval(theta_spline_mid, x_spline_spapi_mid);




%% Curvature (kappa) from the spline
d_theta_spline = fnder(theta_spline_mid, 1);

d_theta_spline_vals_spapi_mid = fnval(d_theta_spline, x_spline_spapi_mid);
