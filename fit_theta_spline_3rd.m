function [theta_spline, d_theta_spline_vals, x_spline, y_spline, s_values] = fit_theta_spline_3rd( L, theta_ctrl_xmid_all,step,ds)
% a bemenet a spline orderje (fok+1), egy n elmeből álló ívhosszvektor és
% egy n+1 elemből álló érintőszögvektor
% a kimenet egy ezekre illesztett (order-1)-ed fokú spline

% megkapja a CPk kozotti ivhosszakat
% ebbol kiszamolja, hogy melyik CP mekkora s értéknél van
% megkapja a CPbeli thetakat
% majd illeszt az s-theta koordiunátarendszerben egy spline-t ezekre

L_reszosszeg=cumsum(L); % az ívhosszakat cumsum összeadja
s_values=[L_reszosszeg(1),L_reszosszeg(1)+L_reszosszeg]; % az első CP-től kezdve meghatározza az L_reszosszeg segítségével az s értékeket
%s_values=s_values;
theta_ctrl_xmid_all=theta_continuous(theta_ctrl_xmid_all);
theta_values=theta_ctrl_xmid_all;

% --------- ez az illesztett spline ----------% ITT IGAZÁBÓL S és THETA
% kéne az X és Y helyett
theta_spline = spline(s_values,theta_values); 
x_spline = linspace(min(s_values), max(s_values), (1001-2*step)); % felosztja egyenletesen 1001-2*step részre a splinet és ott kiértékeli
y_spline = ppval(theta_spline, x_spline);

%% Kappa belőle
d_theta_spline = fnder(theta_spline, 1); % deriválja a spline-t
d_theta_spline_vals = fnval(d_theta_spline, x_spline); % kiértékeli az egyenletes 1001-2*step tartományon