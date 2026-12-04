clear all
clc
close all
%%
im = imread('D:\MSc_diplomamunka\3P_hajlitas_szimulacio\scanned_szeletelt\3Phajlitas_01_t05mm_400dpi\3Phajlitas_01_t05mm_400dpi_06_of_08.png');
im = rgb2gray(im);

figure(1)
imshow(im)
title('Input image (grayscale)')
%% LoG operator
im = im2gray(im);
h = fspecial("log",16,5);
immod=conv2(h,im);

figure(2)
imshow(immod)
title('Laplacian of Gaussian filtered image')
%% Kuszobertek valasztas
BW=imbinarize(immod,0.80); % 3_drotkotel
BW = BW(9:end-8, 9:end-8);

figure(3)
imshow(BW)
title('Binarized image')
hold on
%% Kép középpont
[rows, cols] = size(BW);
% 
cx = 50*cols/100;
cy = 80*rows/100;
cy = rows-cy;

figure(4)
imshow(im)
hold on
plot(cx,cy,'rx')
title('Ray origin')

% Szögek (0–360°)
theta = linspace(pi/2, 2*pi+pi/2, 40000) ; % 0.5° felbontás
theta = -theta;

sarokpontok=[0,0; cols,0 ; 0,rows ; cols,rows];
kozeppont=[cx, cy];
kulonbsegek=sarokpontok-kozeppont;
kulonbsegek=sqrt((kulonbsegek(:,1)).^2 + (kulonbsegek(:,2)).^2);
rmax = max(kulonbsegek); % maximális sugár

centers = []; % ide gyűjtjük a középvonal pontjait
tstart=-10e5;
tend=0;
for t = theta
    % Egy sugár mentén pontok
    x = cx + (0:rmax).*cos(t);
    y = cy + (0:rmax).*sin(t);

    % Maradjon a kép határain belül
    valid = x >= 1 & x <= cols & y >= 1 & y <= rows;
    x = x(valid);
    y = y(valid);

    % Pixelértékek (bilinear nélkül, csak integer)
    idx = sub2ind(size(BW), round(y), round(x));
    vals = BW(idx);

    if any(vals)
        if tstart<t 
            tstart=t; 
        end
        % Fehér pixelek helyei (távolság az origótól)
        r_vals = find(vals);
        % Súlypont (átlag távolság)
        r_mean = mean(r_vals);
        % Középpont koordinátája
        x_mean = cx + r_mean * cos(t);
        y_mean = cy + r_mean * sin(t);
        centers = [centers; x_mean, y_mean];
        tend=t;
    end
end

% Eredmény kirajzolása
figure(5)
plot(centers(:,1), centers(:,2), 'r.', 'MarkerSize', 8);
title('Centerline - raw (40 000 rays)')
% axis equal
daspect([1 1 1])
grid on
xlabel('x [px]')
ylabel('y [px]')
legend('Centerline')

%% 1001 elemre bontás, újra futtatás
theta = linspace(tstart, tend, 1001); 
centers = []; % ide gyűjtjük a középvonal pontjait
for t = theta
    % Egy sugár mentén pontok
    x = cx + (0:rmax).*cos(t);
    y = cy + (0:rmax).*sin(t);

    % Maradjon a kép határain belül
    valid = x >= 1 & x <= cols & y >= 1 & y <= rows;
    x = x(valid);
    y = y(valid);

    % Pixelértékek (bilinear nélkül, csak integer)
    idx = sub2ind(size(BW), round(y), round(x));
    vals = BW(idx);

    if any(vals)
        % Fehér pixelek helyei (távolság az origótól)
        r_vals = find(vals);
        % Súlypont (átlag távolság)
        r_mean = mean(r_vals);
        % Középpont koordinátája
        x_mean = cx + r_mean * cos(t);
        y_mean = cy + r_mean * sin(t);
        centers = [centers; x_mean, y_mean];
    end
end

% Eredmény kirajzolása
figure(6)
plot(centers(:,1), centers(:,2), 'r.', 'MarkerSize', 8);
% axis equal
title('Centerline - resampled (1001 points)');

%%
figure(7)
imshow(im)
hold on
plot(centers(:,1),centers(:,2), LineWidth=2)
line([cx cx],[cy-30 cy+30],'Color','r','LineWidth',2)
line([cx-30 cx+30],[cy cy],'Color','r','LineWidth',2)
title('Centerline overlay')

clearvars -except centers