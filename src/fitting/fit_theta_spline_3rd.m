function [theta_spline, d_theta_spline_vals, x_spline, y_spline, s_values] = fit_theta_spline_3rd( L, theta_ctrl_xmid_all,step,ds)
% Inputs: the spline order (degree+1), an arc-length vector with n elements
% and a tangent-angle vector with n+1 elements.
% Output: a spline of degree (order-1) fitted to these points.

% Takes the arc lengths between the control points (CPs),
% computes the arc-length position s of each CP,
% takes the tangent angles (theta) at the CPs,
% then fits a spline to them in the s-theta coordinate system.

L_reszosszeg=cumsum(L); % cumulative sum of the arc lengths
s_values=[L_reszosszeg(1),L_reszosszeg(1)+L_reszosszeg]; % s values of the CPs, starting from the first CP
%s_values=s_values;
theta_ctrl_xmid_all=theta_continuous(theta_ctrl_xmid_all);
theta_values=theta_ctrl_xmid_all;

% --------- fitted spline ----------% here x means s and y means theta
theta_spline = spline(s_values,theta_values); 
x_spline = linspace(min(s_values), max(s_values), (1001-2*step)); % evaluates the spline at 1001-2*step evenly spaced points
y_spline = ppval(theta_spline, x_spline);

%% Curvature (kappa) from the spline
d_theta_spline = fnder(theta_spline, 1); % derivative of the spline
d_theta_spline_vals = fnval(d_theta_spline, x_spline); % evaluated on the same 1001-2*step points