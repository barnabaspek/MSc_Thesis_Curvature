src - helper functions
======================

This folder contains the functions that are called by the main scripts
(main_curvature_estimation.m, monte_carlo/main_for_monte_carlo.m and the
RUN_ scripts).
They are not meant to be run on their own.

The main scripts add this folder and its subfolders to the MATLAB path
automatically (addpath(genpath(...))).


fitting/  - curvature estimation from the tangent angle theta(s) at the control points
---------------------------------------------------------------------------------------
fit_theta_spline_3rd.m         cubic spline fit on theta(s), kappa = d(theta)/ds
fit_theta_spline_3rd_mid.m     same, control points shifted by half a step
fit_theta_spline_spapi.m       spline fit with spapi (given order)
fit_theta_spline_spapi_mid.m   same, control points shifted by half a step
fit_theta_spline_2nd.m         piecewise quadratic curvature estimate
fit_theta_spline_2nd_mid.m     same, control points shifted by half a step


utils/
------
theta_continuous.m             removes the 2*pi jumps from theta
theta_smoothing.m              smooths theta(s) (spaps) and computes the arc length


plotting/
---------
apply_plot_style.m             common formatting for all figures
