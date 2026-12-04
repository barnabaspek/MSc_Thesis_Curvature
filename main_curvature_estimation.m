format long
%% Centers beolvasása

centers=centers(1:1001,:);
px2mm=250/2262 % 3_drotkotel
s = linspace(0, 10, 1001);
xx=transpose(centers(1:1:end,1)); % képfeldolgozás eredményéből kiszedni az x-koordinátákat
yy=transpose(centers(1:1:end,2)); % képfeldolgozás eredményéből kiszedni az y-koordinátákat

%ezek kellenek
xx=(xx-xx(1))*px2mm; % x-koordináták mm-be való konverziója
yy=(-yy+yy(1))*px2mm; % y-koordináták mm-be való konverziója
xx=xx-min(xx);
yy=yy-min(yy);
xx=smoothdata(xx,'sgolay',20);
yy=smoothdata(yy,'sgolay',20);

figure(1) % mért adatsor ábrázolása
plot(xx,yy)
grid on
daspect([1 1 1])
xlabel('x [mm]');
ylabel('y [mm]')
apply_plot_style(gca);
legend('mért adatsor')

%% CP-k generálása

% CP-k generálása 
step = 50; % lépésköz definiálása
window = 6; % CPk-hez 2x ekkora ablakból veszünk adatot
control_idx = step:step:length(xx)-step; % a mért adatok hanyadik elemei körül átlagoluk
control_idx_mid = step*3/2:step:length(xx)-3*step/2;
% theta_idx=step/2:1:length(xx)-(step/2)-1;
x_control = zeros(size(control_idx));
y_control = zeros(size(control_idx));

for k = 1:length(control_idx) % for ciklus, ami kiválaszt az adott sorszámú kontrollpont körül window db elemet és átlagot számol belőle
    idx = control_idx(k)-window : control_idx(k)+window;
    x_control(k) = mean(xx(idx));
    y_control(k) = mean(yy(idx)); %beteszi a nullvektorba őket
end

for k = 1:length(control_idx_mid) % for ciklus, ami kiválaszt az adott sorszámú kontrollpont körül window db elemet és átlagot számol belőle
    idx_mid = control_idx_mid(k)-window : control_idx_mid(k)+window;
    x_control_mid(k) = mean(xx(idx_mid));
    y_control_mid(k) = mean(yy(idx_mid)); %beteszi a nullvektorba őket
end

CP_avg=[x_control; y_control]; % a CP-k koordinátái
CP_avg_mid=[x_control_mid; y_control_mid]; 

ds = s(2) - s(1);
% dx_ds = gradient(xx, ds);
% dy_ds = gradient(yy, ds);
% theta_der = atan2(dy_ds, dx_ds);

% for j=1:length(x_control)
%    thetas_controll(j) = theta_der(j*step);
% end

% theta_avg=theta_continuous(theta_der);

figure()
plot(xx,yy)
hold on
plot(x_control,y_control, 'ro', ...
    'MarkerSize', 8, ...
    'LineWidth', 1.5)
plot(x_control_mid, y_control_mid, 'rx')

grid on
title('Mért adatsor és a CPk')
daspect([1 1 1])

theta_idx=step/2:1:length(xx)-(step/2)-1;

%% CP-ok meghatározása 
% mindegyik 50 hosszu szakasz beforgatva vizszintesbe majd xmid-del theta es CP meghatarozasa a kozepere
% így lesz 50-es step eseten 951 adat, ezekbol kivenni a CP-beli ertekeket (theta_xmid_19, CP_xmid_19)
% igy pontosabb ertekekkel megyunk tovabb

% ----- Itt lesz először theta becslésünk ----- %

theta_xmid=[];
CP_xmid=[];

for i=1:(length(s)-(step))
    xx_thetahoz=xx((i):(i+step)); % kiveszek 50db egymás utáni adatot
    yy_thetahoz=yy((i):(i+step));

    xx_eltolt_thetahoz=xx_thetahoz-xx(i); % 0-ba tolom a szakaszokat
    yy_eltolt_thetahoz=yy_thetahoz-yy(i);
    eltolt_pontok_thetahoz=[xx_eltolt_thetahoz; yy_eltolt_thetahoz];

    dx_thetahoz = xx_eltolt_thetahoz(end); % vízszintbe forgatáshoz
    dy_thetahoz = yy_eltolt_thetahoz(end); % vízszintbe forgatáshoz
    thetahoz_forgatni = atan2(dy_thetahoz, dx_thetahoz); % mezzel kell forgatni

    R_thetahoz = [cos(thetahoz_forgatni) sin(thetahoz_forgatni); -sin(thetahoz_forgatni) cos(thetahoz_forgatni)]; % forgato mátrix a vízszintesbe      
    P_thetahoz=R_thetahoz*eltolt_pontok_thetahoz; % ez az elforgatott szakasz koordinátái      
    p_thetahoz = polyfit(P_thetahoz(1,:), P_thetahoz(2,:), 3); % az elforgatottra illesztünk polinomot
    x_range_thetahoz = linspace(min(P_thetahoz(1, :)), max(P_thetahoz(1, :)), 5001); % dupla pontokat az 51 részre osztott polinom okozta % itt létrehozunk egy 5001 elemű felosztást, amelyik pontokban kiértékeljük a rá illesztett polinomot
    y_fit_thetahoz=polyval(p_thetahoz,x_range_thetahoz); % polinom kiértékelése
    polinom_pontjai_thetahoz=[x_range_thetahoz;y_fit_thetahoz]; % vektrorban az illesztett polinom pontjai

    R_vissza_thetahoz = [cos(thetahoz_forgatni) -sin(thetahoz_forgatni); sin(thetahoz_forgatni) cos(thetahoz_forgatni)]; % visszaforgatjuk az eredeti szögbe
    polinom_pontjai_vissza_forg_th=R_vissza_thetahoz* polinom_pontjai_thetahoz; % visszaforgatjuk az eredeti szögbe

    dp_thetahoz=polyder(p_thetahoz); % a vízszintben levő polinomnak vesszük a deriváltját
    y_fit_dp_thetahoz=polyval(dp_thetahoz,x_range_thetahoz); % polinom deriváltjának kiértékelése ugyanabban az 5001 pontban 
    polinom_pontjai_dp_thetahoz=[x_range_thetahoz;y_fit_dp_thetahoz]; % vektorba tesszük

    % Theta_x_mid 
    x_mid = x_range_thetahoz(round(length(x_range_thetahoz)/2+1/2));% azonos a mean(x_range_thetahoz)-zal. Meghatározzuk a középső elemét az 5001 elemű dolognak
    x_mid_meredekseg = polyval(dp_thetahoz, x_mid); % a derivált függvényből kivesszük az xmid helyen levő értéket
    theta_ctrl_xmid = atan(x_mid_meredekseg)+thetahoz_forgatni; % ebből kiszámítjuk, hogy ott mennyi az eredeti fgv-nek a meredeksége azzal, hogy hozzáadjuk azt, amivel eredetileg leforgattuk
    theta_xmid = [theta_xmid, theta_ctrl_xmid]; % vektrobarendezzük az egymás utáni értékeket, ez a söpört theta-kat tartalmazó vektor

    %CP_xmid
    kontroll_pontok_xmid = [x_range_thetahoz(round(length(x_range_thetahoz)/2+1/2));y_fit_thetahoz(round(length(x_range_thetahoz)/2+1/2))]; % kivesszük a leforgatott 5001 elemű polinomból a középső pontot
    p_rotated_xmid = R_vissza_thetahoz  * kontroll_pontok_xmid; % visszaforgatjuk az eredeti helyére
    kontroll_pontok_helyes_xmid=[p_rotated_xmid(1)+xx(i);p_rotated_xmid(2)+yy(i)]; % visszatoljuk az eredeti helyére
    CP_xmid=[CP_xmid, kontroll_pontok_helyes_xmid]; % belerakjuk egy vektorba, ez a söpört CP-ket tartalmazó vektor
end

% theta simítása 
theta_xmid=theta_continuous(theta_xmid); % ne legyen 2pi ugrás

% ------ itt 2 opció van ------ %
% vagy a spaps-os, vagy a smoothdata-s simítás lehetsége

[s_raw,theta_xmid_smooth,kappa_spaps_der,dx_raw, dy_raw,s_raw_ossz,x_raw_ossz, y_raw_ossz]=theta_smoothing(xx,yy,theta_xmid,step,ds);%smoothdata(theta_xmid,'sgolay',151);
%  theta_xmid_smooth=smoothdata(theta_xmid,'sgolay',151);

figure()
plot(theta_idx, theta_xmid_smooth)
title('Theha xmid(s) - simított')
xlabel('idx');
ylabel('theta xmid');
%             
%             figure()
%             plot(CP_xmid(1,:),CP_xmid(2,:), 'o')
%             hold on
%             plot(xx,yy)
%             title('Pontonkénti xmid CP-k')
%             xlabel('x');
%             ylabel('y');

% kivenni minden step-ediket-et (_19 a név végén azért, mert step=50 esetén ennyi CP van)
theta_xmid_19=theta_xmid_smooth(control_idx-step/2); % mínusz step/2, mert amúgy step/2-ből indul az eredeti fgv
CP_xmid_19=CP_xmid(:,(step/2:step:end));

figure()
plot(CP_xmid_19(1,:),CP_xmid_19(2,:), 'bx')
hold on
plot(x_control,y_control, 'rx')
title('CP xmid 19')
xlabel('x');
ylabel('y');
hold off

%% spaps-szal kapott kappa kivétele
% 2025.10.31. utáni konzi utánról

% k_CP_spaps = interp1(dx_raw, kappa_spaps_der, x_control, 'linear', 'extrap'); % spaps-os spline CP-okbeli pontjai

%             figure()
% 
%             plot(control_idx/100, k_CP_spaps, 'rx')
%             title('spapsos módszerből a kappák CPk-ben')

%% L (ívhossz - polinomokból)
for i=1:length(x_control)-1 % eggyel kevesebb szakasz van, mint amennyi CP
    x_forgatni=xx(i*step:(i+1)*step); % CPk közötti pontok
    y_forgatni=yy(i*step:(i+1)*step); 
    x_eltolt=x_forgatni-xx(i*step); % 0-ba toljuk
    y_eltolt=y_forgatni-yy(i*step);
    eltolt_pontok=[x_eltolt; y_eltolt]; % vektorba rendezzuk

    R = [cos(theta_xmid_19(i)) sin(theta_xmid_19(i)); -sin(theta_xmid_19(i)) cos(theta_xmid_19(i))]; % xmid-es modszerrel megallapitott szoggel elforg.
    P=R*eltolt_pontok; % elforgatott pontok
    p = polyfit(P(1,:), P(2,:), 3); % harmadfokú polinom illesztése
    x_range = linspace(min(P(1, :)), max(P(1, :)), 5001); % felosztás 5001 részre
    y_fit=polyval(p,x_range); % kiértékelés
    polinom_pontjai=[x_range;y_fit]; % vektorba rendezés
    dp=polyder(p); % polinom deriváltja

    dx_polinom=diff(polinom_pontjai(1, :)); % x-koord valtozasa
    dy_polinom=diff(polinom_pontjai(2, :)); % y-koord valtozasa
    ivhossz=sqrt(dx_polinom.^2 + dy_polinom.^2); % 5000 db kicsike kis szakasz 
    ivhossz_ossz=[0, cumsum(ivhossz)]; % 5001 db kicsike kis szakasz cumsum összege
    total_ivhossz = ivhossz_ossz(end); % ennek a vége, azaz a polinom hossza
    L(i)=total_ivhossz; % adott ívhossz

    R_vissza = [cos(theta_xmid_19(i)) -sin(theta_xmid_19(i)); sin(theta_xmid_19(i)) cos(theta_xmid_19(i))];
    polinom_pontjai_vissza_forg=R_vissza* polinom_pontjai; % visszaforg.
    %      
    %              figure(6) % ábrázolás
    %              hold on
    %              plot( polinom_pontjai_vissza_forg(1,:)+xx(round((i)*step)), polinom_pontjai_vissza_forg(2,:)+yy(round((i)*step)),'r')
    %              title('Ívhossz számoláshoz polinomok CPk között')
    %              xlabel('x');
    %              ylabel('y');
end

% for i=1:19
% L(i)=0.05
% end
%% I. Spline - spline(...)

[theta_spline, d_theta_spline_vals, x_spline, y_spline, s_values] = fit_theta_spline_3rd(L, theta_xmid_19,step,ds);

s_values_plot=s_values(2:end-1);

k_CP_spline = interp1(x_spline, d_theta_spline_vals, s_values, 'linear', 'extrap'); % az eredeti spline CP-okbeli pontjai
s_values_mid=(s_values(1:end-1)+s_values(2:end))/2; 
k_CPM_spline = interp1(x_spline, d_theta_spline_vals, s_values_mid, 'linear', 'extrap'); % az eredeti spline CP-okbeli pontjai
k_CPatl_spline=(k_CPM_spline(1:end-1)+k_CPM_spline(2:end))/2;

figure() % tesztelni, hogy mikre illeszt splinet
plot(s_values, theta_xmid_19, 'x')
hold on
legend('theta_CP','theta_CPM')
title('Spílineok ezekre illesztődnek - 3rd deg')

figure() % Theta - 3rd deg spline
plot(x_spline, y_spline, 'Color', [0.0 0.5 0.0]);
hold on
plot(s_values, theta_xmid_19, 'k+');
grid on
xlabel('s [mm]')
ylabel('theta [rad]')
legend('3rd deg','illesztési pontok')
title('Theta - 3rd deg spline')
hold off
apply_plot_style(gca);

figure() % Kappa - 3rd deg spline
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

figure(201) % Kappa - 3rd deg spline
%         plot(s, kappa, 'Color', [0.4 0.8 1])
hold on
plot(x_spline, d_theta_spline_vals, 'Color', [0 0.4470 0.7410])
legend('eredeti','3rd deg')
xlabel('s [mm]');
ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
grid on
apply_plot_style(gca);

figure(202) % Kappa - 3rd deg spline
%         plot(s, kappa, 'Color', [0.4 0.8 1])
hold on
plot(x_spline, d_theta_spline_vals, 'Color', [0 0.4470 0.7410])
plot(s_values(2:end-1), k_CPatl_spline, 'r+','MarkerSize', 8)
plot(s_values(2:end-1), k_CPatl_spline, 'r-')
legend('3rd deg','simított')
xlabel('s [mm]');
ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
grid on
apply_plot_style(gca);

%% II. Spline - spapi(...)
[theta_spline, d_theta_spline_vals_spapi, x_spline_spapi, y_spline_spapi] = fit_theta_spline_spapi(3, L, theta_xmid_19,step,ds);

k_CP_spapi = interp1(x_spline, d_theta_spline_vals_spapi, s_values, 'linear', 'extrap'); % az eredeti spline CP-okbeli pontjai
s_values_mid=(s_values(1:end-1)+s_values(2:end))/2; 
k_CPM_spapi = interp1(x_spline, d_theta_spline_vals_spapi, s_values_mid, 'linear', 'extrap'); % az eredeti spline CP-okbeli pontjai
k_CPatl_spapi=(k_CPM_spapi(1:end-1)+k_CPM_spapi(2:end))/2;

figure() % Theta - Spapi
plot(x_spline_spapi, y_spline_spapi);
hold on
plot(s_values, theta_xmid_19, 'ro');
grid on
xlabel('s')
ylabel('theta')
legend('spapi','betáplált CP-k')
title('Theta - Spapi')
hold off

figure() % Kappa - Spapi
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

%% III. Spline - fit_theta_spline_2nd(...) - órán írt

[kappaCP, s_values]=fit_theta_spline_2nd(L,theta_xmid_19,0.05,step,ds);

L_reszosszeg=cumsum(L);
s_values=[L_reszosszeg(1),L_reszosszeg(1)+L_reszosszeg];
s_values_mid=(s_values(1:end-1)+s_values(2:end))/2; 

k_CPM_spline2=(kappaCP(2:end)+kappaCP(1:end-1))/2;
k_CPatl_spline2=(k_CPM_spline2(2:end)+k_CPM_spline2(1:end-1))/2;

figure();
plot(s_values,kappaCP) % fit_theta_spline_2nd-bol kapott ertekek
hold on
plot(s_values_mid, k_CPM_spline2, 'bo')
plot(s_values(2:end-1),k_CPatl_spline2, 'ro')
legend('2nd deg','2nd deg mid')
title('Kappa - 2nd deg spline');
xlabel('s');
ylabel('kappa');

figure(101);
%     plot(s, kappa, 'Color', [0.4 0.8 1])
hold on
plot(s_values,kappaCP, 'Color', [0 0.4470 0.7410]) % fit_theta_spline_2nd-bol kapott ertekek
legend('eredeti','2nd deg')
xlabel('s [mm]');
ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
grid on
apply_plot_style(gca);

figure(102);
%     plot(s, kappa, 'Color', [0.4 0.8 1])
hold on
plot(s_values(end)-s_values,kappaCP, 'Color', [0 0.4470 0.7410]) % fit_theta_spline_2nd-bol kapott ertekek
plot(s_values(end)-s_values(2:end-1),k_CPatl_spline2, 'r+','MarkerSize', 8)
plot(s_values(end)-s_values(2:end-1),k_CPatl_spline2, 'r-')
legend('2nd deg','simított')
xlabel('s [mm]');
ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
grid on
apply_plot_style(gca);

%%

p_3rd_deg = polyfit(x_control(2:end-1), k_CPatl_spline, 1);
p_spapi = polyfit(x_control(2:end-1), k_CPatl_spapi, 1);
p_2nd_deg = polyfit(x_control(2:end-1), k_CPatl_spline2, 1);
p_spaps= polyfit(dx_raw, kappa_spaps_der, 1);

cd('D:\MSc_diplomamunka\3P_hajlitas_szimulacio_eredmenyek\3P_hajlitas_01_02mm_400dpi_eredmenyek\spaps_simitas_thetan')

x_control_plot=x_control(2:end-1);

%         figure()
%         plot( x_control_plot, k_CPatl_spline, 'rx')
%         hold on
%         plot( x_control_plot, k_CPatl_spapi, 'bx')
%         plot( x_control_plot,k_CPatl_spline2, 'ro')
%         plot(dx_raw, kappa_spaps_der)
%         grid on
%         hold off
% %         legend(['3rd deg (y = ' num2str(p_3rd_deg(1), '%.7f') 'x + ' num2str(p_3rd_deg(2), '%.5f') ')'], ...
% %             ['Spapi  (y = ' num2str(p_spapi(1),   '%.7f') 'x + ' num2str(p_spapi(2),   '%.5f') ')'], ...
% %             ['2nd deg (y = ' num2str(p_2nd_deg(1), '%.7f') 'x + ' num2str(p_2nd_deg(2), '%.5f') ')'], ...
% %             ['spaps (y = ' num2str(p_spaps(1), '%.7f') 'x + ' num2str(p_spaps(2), '%.5f') ')'])
% 
% %                 legend(['3rd deg (y = ' num2str(p_3rd_deg(1), '%.7f') 'x + ' num2str(p_3rd_deg(2), '%.5f') ')'], ...
% %             ['Spapi  (y = ' num2str(p_spapi(1),   '%.7f') 'x + ' num2str(p_spapi(2),   '%.5f') ')'], ...
% %             ['2nd deg (y = ' num2str(p_2nd_deg(1), '%.7f') 'x + ' num2str(p_2nd_deg(2), '%.5f') ')'])
% 
% legend('3rd deg', 'Spapi', '2nd deg', 'spaps')
%         xlabel('x');
%         ylabel('kappa');
%         title('Görbületeloszlás az x-koordináta függvényében - 1. pozíció (0.8mm, 400dpi)');
%% s-fgv-eben kiértékelni orig vs hajl
% s_osszehas=linspace(0,10,1001-1*step);

figure()
plot(s_raw,kappa_spaps_der)
xlabel('s')
ylabel('kappa_{hajl}')
grid on
title('Görbületeloszlás az ívhosz függvényében - hajl.')

%% Lineáris függvények illesztése a görbületeloszlás két oldalsó egyenes ágára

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

% ----- kappa ertekek kivalasztasa a range-en beluli CP-knel ------- %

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

% figure()
% plot(x_control_plot,k_CPatl_spline)
% hold on
% plot(linearPoints1_x_control,linearPoints1_spline, "mx")
% plot(linearPoints2_x_control,linearPoints2_spline, "bx")
% 
% plot(x_intersect_spline, y_intersect_spline, "rx")
% plot(x_intersect_spapi, y_intersect_spapi, "bx")
% plot(x_intersect_spline2, y_intersect_spline2, "ro")
% grid on
% hold off
% 
% figure(12)
% hold on
% plot(linearPoints1_dx_raw,linearPoints1_spaps)
% hold on
% plot(linearPoints2_dx_raw,linearPoints2_spaps)
% plot(x_intersect_spaps, y_intersect_spaps, "bx")
% grid on

%% Tisztázott ábra rajta van: spaps kappák, 3 másik kappa cp-kben, 4 módszer által a kappa max a lineáris görbe illesztéssel
figure()
plot( x_control_plot, k_CPatl_spline, 'ro') % Kappák CPk-ben - spline
hold on
plot( x_control_plot, k_CPatl_spapi, 'mo') % Kappák CPk-ben - spapi
plot( x_control_plot,k_CPatl_spline2, 'ko') % Kappák CPk-ben - spline2
plot(dx_raw, kappa_spaps_der, 'b') % Kappák végiog - spaps

plot(x_intersect_spline, y_intersect_spline, "rx")
plot(x_intersect_spapi, y_intersect_spapi, "mx")
plot(x_intersect_spline2, y_intersect_spline2, "kx")
plot(x_intersect_spaps, y_intersect_spaps, "bx")

xline(linearPoints1_x_control(1), '--r')
xline(linearPoints1_x_control(end), '--r')
xline(linearPoints2_x_control(1), '--r')
xline(linearPoints2_x_control(end), '--r')

legend('3rd deg', 'spapi', '2nd deg','spaps','','','','','illeszt. határok')
xlabel('x');
ylabel('kappa');
grid on
title('Görbületeloszlás az x-koordináta függvényében');

y_intersect_spline
y_intersect_spapi
y_intersect_spline2
y_intersect_spaps

cd('D:\MSc_diplomamunka\labor_meres_2\matlab\data')

%% SPAPS és SPAPI nélül, illesztés NÉLKÜL
% x_3P = [0 15 65 115 120];
% kappa_3P = [0 0 0.0024 0 0 ];

% x_3P = [0 15 65 115 120];
% kappa_3P = [0 0 0.0048 0 0 ];

x_3P = [0 15 65 115 120];
kappa_3P = [0 0 0.0059 0 0 ];

% x_3P = [0 14.5 64.5 114.5 120];
% kappa_3P = [0 0 0.0115 0 0 ];

% x_3P = [0 14 64 114 120];
% kappa_3P = [0 0 0.0164 0 0 ];
%  
% x_3P = [0 12.5 62.5 112.5 120];
% kappa_3P = [0 0 0.0205 0 0 ];

% x_3P = [0 10.5 60.5 110.5 120];
% kappa_3P = [0 0 0.0259 0 0 ];

% x_3P = [0 8 58 108 120];
% kappa_3P = [0 0 0.0283 0 0 ];

figure(301)
plot( x_control_plot, k_CPatl_spline,'o','Color','r','MarkerSize',10,'LineWidth',1.5) % Kappák CPk-ben - spline
hold on
% plot( x_control_plot, k_CPatl_spapi, 'mo') % Kappák CPk-ben - spapi
plot( x_control_plot,k_CPatl_spline2,'o','Color','k','MarkerSize',10,'LineWidth',1.5) % Kappák CPk-ben - spline2
% plot(dx_raw, kappa_spaps_der, 'b') % Kappák végiog - spaps
plot(x_3P,kappa_3P,'--','Color',[0 0.4 0],'LineWidth',1.5)
legend('3rd deg',  '2nd deg')
xlabel('x [mm]');
ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
grid on
apply_plot_style(gca);
%% SPAPS és SPAPI nélül, illesztéssel

% kappa eloszlás + kappa_max a két egyenes metszéspontjából + elméleti 3P
fig_kappa = plot_curvature_distribution( ...
    x_control_plot, {k_CPatl_spline, k_CPatl_spline2}, ...
    'Names',         {'3rd deg spline', '2nd deg spline'}, ...
    'Intersections', [x_intersect_spline  y_intersect_spline; ...
                      x_intersect_spline2 y_intersect_spline2], ...
    'FitLines',      [linP1_spline  linP2_spline; ...
                      linP1_spline2 linP2_spline2], ...
    'FitBounds',     x_locs, ...
    'Reference',     [x_3P(:) kappa_3P(:)]);
% save_figure(fig_kappa, 'curvature_distribution');

%% 19 CP, nem 17 CP (mid helyett sima)

figure(303)
% plot( x_control_plot, k_CPatl_spline2,'o','Color','r','MarkerSize',10,'LineWidth',1.5) % Kappák CPk-ben - spline
hold on
% plot( x_control_plot, k_CPatl_spapi, 'mo') % Kappák CPk-ben - spapi
plot( x_control,k_CP_spline,'o','Color','k','MarkerSize',10,'LineWidth',1.5) % Kappák CPk-ben - spline2
% plot(dx_raw, kappa_spaps_der, 'b') % Kappák végiog - spaps
plot(x_3P,kappa_3P,'--','Color',[0 0.4 0],'LineWidth',1.5)
legend('2nd deg','3rd deg')
xlabel('x [mm]');
ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
grid on
apply_plot_style(gca);
%% SPAPS és SPAPI nélül, illesztéssel

%%

figure(304)
plot( x_control_plot, k_CPatl_spline,'o','Color','r','MarkerSize',10,'LineWidth',1.5) % Kappák CPk-ben - spline
hold on
% plot( x_control_plot, k_CPatl_spapi, 'mo') % Kappák CPk-ben - spapi
plot( x_control_plot,k_CPatl_spline2,'o','Color','k','MarkerSize',10,'LineWidth',1.5) % Kappák CPk-ben - spline2
% plot(dx_raw, kappa_spaps_der, 'b') % Kappák végiog - spaps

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
grid on
apply_plot_style(gca);
legend('3rd deg',  '2nd deg','3rd deg illeszt.','2nd deg illeszt.', 'eredeti','illeszt. hat.')

%% 3P hajl osszevet. az eredetivel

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

figure(401)
plot(rel_hiba1,'o','Color','r','MarkerSize',10,'LineWidth',1.5)
hold on
plot(rel_hiba2,'o','Color','k','MarkerSize',10,'LineWidth',1.5)
xlabel('kontrollpont [-]');
ylabel('realtív hiba [%]')
grid on
apply_plot_style(gca);
legend('3rd deg',  '2nd deg')
xlim([0 17])
yline(0,'--','Color',[0 0.4 0],'LineWidth',1.5)

figure(402)
plot(rel_hiba1,'o','Color','r','MarkerSize',10,'LineWidth',1.5)
hold on
plot(rel_hiba2,'o','Color','k','MarkerSize',10,'LineWidth',1.5)
plot(9, rel_hiba_intersect,'x','Color','r','MarkerSize',10,'LineWidth',1.5)
plot(9, rel_hiba_intersect2,'x','Color','k','MarkerSize',10,'LineWidth',1.5)
yline(0,'--','Color',[0 0.4 0],'LineWidth',1.5)
xlabel('kontrollpont [-]');
ylabel('realtív hiba [%]')
grid on
apply_plot_style(gca);
legend('3rd deg',  '2nd deg')
xlim([0 20])
ylim([-20 50])

figure(501)
plot(abs_hiba1,'o','Color','r','MarkerSize',10,'LineWidth',1.5)
hold on
plot(abs_hiba2,'o','Color','k','MarkerSize',10,'LineWidth',1.5)
yline(0,'--','Color',[0 0.4 0],'LineWidth',1.5)
xlabel('kontrollpont [-]');
ylabel('abszolút hiba [1/mm]')
grid on
apply_plot_style(gca);
legend('3rd deg',  '2nd deg', '')
xlim([0 17])
ylim([-3e-3 3e-3])

figure(502)
plot(abs_hiba1,'o','Color','r','MarkerSize',10,'LineWidth',1.5)
hold on
plot(abs_hiba2,'o','Color','k','MarkerSize',10,'LineWidth',1.5)
plot(9, abs_hiba_intersect,'x','Color','r','MarkerSize',10,'LineWidth',1.5)
plot(9, abs_hiba_intersect2,'x','Color','k','MarkerSize',10,'LineWidth',1.5)
yline(0,'--','Color',[0 0.4 0],'LineWidth',1.5)
xlabel('kontrollpont [-]');
ylabel('abszolút hiba [1/mm]')
grid on
apply_plot_style(gca);
legend('3rd deg',  '2nd deg', '')
xlim([0 20])
ylim([-2e-3 5e-3])

%% 3P hajl osszevet az eredetivel 19 CP-ben (mid helyett)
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
%% Ellenőrzéshez: A pontok, amelyekre illeszt
% figure()
% 
%         plot( linearPoints1_x_control, linearPoints1_spline, 'ro') 
%         hold on
%         plot( linearPoints1_x_control, linearPoints1_spapi, 'mo')
%         plot( linearPoints1_x_control,linearPoints1_spline2, 'ko') 
% %         plot(linearPoints1_dx_raw, linearPoints1_spaps, 'b') 
% 
%         plot( linearPoints2_x_control, linearPoints2_spline, 'ro')
%         plot( linearPoints2_x_control, linearPoints2_spapi, 'mo')
%         plot( linearPoints2_x_control,linearPoints2_spline2, 'ko') 
% %         plot(linearPoints2_dx_raw, linearPoints2_spaps, 'b')
%         
% 
%     plot(dx_raw, kappa_spaps_der, 'b') % Kappák végiog - spaps
%         
%         plot(x_intersect_spline, y_intersect_spline, "rx")
%         plot(x_intersect_spapi, y_intersect_spapi, "mx")
%         plot(x_intersect_spline2, y_intersect_spline2, "kx")
%         plot(x_intersect_spaps, y_intersect_spaps, "bx")
%        
%         legend('3rd deg', 'spapi', '2nd deg','','','','spaps','')
%         xlabel('x');
%         ylabel('kappa');
%         grid on
%         title('A pontok, amelyekre 2 lin. görbét illeszt');
%% Adatok atnevezese es mentese orig vs hajl-hoz
% s_raw_hajl=s_raw
% dx_raw_hajl=dx_raw
% dy_raw_hajl=dy_raw
% kappa_spaps_der_hajl=kappa_spaps_der
% clearvars -except s_raw_hajl kappa_spaps_der_hajl dx_raw_hajl dy_raw_hajl

% s_raw_orig=s_raw
% dx_raw_orig=dx_raw
% dy_raw_orig=dy_raw
% kappa_spaps_der_orig=kappa_spaps_der
% clearvars -except s_raw_orig kappa_spaps_der_orig dx_raw_orig dy_raw_orig

%% Adatok mentese 1. labor meres-hez (szilikon, kopozit, drotkotel)
% clearvars -except s_raw kappa_spaps_der dx_raw dy_raw k_CPatl_spline k_CPatl_spapi k_CPatl_spline2 x_control_plot s_values_plot centers s_raw_ossz x_raw_ossz y_raw_ossz y_intersect_spapi y_intersect_spline y_intersect_spapi y_intersect_spline2 y_intersect_spaps

% intersect nelkul
% clearvars -except s_raw kappa_spaps_der dx_raw dy_raw k_CPatl_spline k_CPatl_spapi k_CPatl_spline2 x_control_plot s_values_plot centers s_raw_ossz x_raw_ossz y_raw_ossz d_theta_spline_vals y_intersect_spline2 y_intersect_spline

%% 

figure()
plot(s_values_plot, k_CPatl_spline)
hold on
plot(s_values_plot, k_CPatl_spapi)
plot(s_values_plot, k_CPatl_spline2)
% plot(s_raw, kappa_spaps_der)
grid on

legend('3rd deg', 'spapi', '2nd deg', 'spaps')
xlabel('s [mm]')
ylabel('kappa [1/mm]')
title('Görbület eloszlása s-mentén')

%%
% Alap fájlnév
% baseName = '1x19_2 2 specimen';
% folder = pwd; % vagy ide írhatod a kívánt mappát
% 
% % Kezdő sorszám
% num = 1;
% 
% % Készítsük el a teljes fájlnevet
% fileName = fullfile(folder, sprintf('%s_%d.mat', baseName, num));
% 
% % Ellenőrizzük, hogy létezik-e a fájl, ha igen növeljük a számot
% while exist(fileName, 'file')
%     num = num + 1;
%     fileName = fullfile(folder, sprintf('%s_%d.mat', baseName, num));
% end
% 
% % Mentés
% save(fileName);
% disp(['Mentve: ' fileName]);

%% kirajzolas a plotra

% x_sin = linspace(0, 350, 1001);
% y_sin = 5.5755e-3 * sin(pi * x_sin / 350);
% figure(14)
% hold on
% plot(x_sin, y_sin, 'b', 'LineWidth', 1)
% grid on
% legend('3rd deg', '2nd deg', 'szinusz')

% clearvars -except centers x_control_plot k_CPatl_spline k_CPatl_spline2 s_values
% cd('D:\MSc_diplomamunka\labor_meres_3\1_kompozit_foto\matlab\data')
cd('D:\MSc_diplomamunka\labor_meres_3\1_kompozit_foto\matlab\addicios meresek\adatok_kivonashoz')
% cd('D:\MSc_diplomamunka\3P_hajlitas_szimulacio\relativ hibak 400 dpi eseten - t=2, 5, 8, - összes poz\intersecttel\8mm')
% clearvars -except rel_hiba_19 abs_hiba_19 rel_hiba_int abs_hiba_int
% clearvars -except s_values x_control y_control k_CP_spline
% clearvars -except x_spline s_raw_ossz d_theta_spline_vals
y_intersect_spline2
y_intersect_spline