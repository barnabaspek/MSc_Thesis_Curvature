%%
im = imread(cfg.img_file);   % image set in the RUN_ script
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
%% Threshold selection
BW=imbinarize(immod,cfg.threshold); % threshold set in the RUN_ script
BW = BW(9:end-8, 9:end-8);

figure(3)
imshow(BW)
title('Binarized image')
hold on
%% Ray origin (image center point)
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

% Ray angles (0-360 deg)
theta = linspace(pi/2, 2*pi+pi/2, 40000) ; % angular resolution
theta = -theta;

sarokpontok=[0,0; cols,0 ; 0,rows ; cols,rows];
kozeppont=[cx, cy];
kulonbsegek=sarokpontok-kozeppont;
kulonbsegek=sqrt((kulonbsegek(:,1)).^2 + (kulonbsegek(:,2)).^2);
rmax = max(kulonbsegek); % maximum ray length

centers = []; % centerline points are collected here
tstart=-10e5;
tend=0;
for t = theta
    % Points along one ray
    x = cx + (0:rmax).*cos(t);
    y = cy + (0:rmax).*sin(t);

    % Keep points inside the image
    valid = x >= 1 & x <= cols & y >= 1 & y <= rows;
    x = x(valid);
    y = y(valid);

    % Pixel values (nearest pixel, no bilinear interpolation)
    idx = sub2ind(size(BW), round(y), round(x));
    vals = BW(idx);

    if any(vals)
        if tstart<t 
            tstart=t; 
        end
        % Positions of white pixels (distance from the origin)
        r_vals = find(vals);
        % Centroid (mean distance)
        r_mean = mean(r_vals);
        % Coordinates of the center point
        x_mean = cx + r_mean * cos(t);
        y_mean = cy + r_mean * sin(t);
        centers = [centers; x_mean, y_mean];
        tend=t;
    end
end

% Plot the result
figure(5)
plot(centers(:,1), centers(:,2), 'r.', 'MarkerSize', 8);
title('Centerline - raw (40 000 rays)')
% axis equal
daspect([1 1 1])
grid on
xlabel('x [px]')
ylabel('y [px]')
legend('Centerline')

%% Resample to 1001 points (second pass)
theta = linspace(tstart, tend, 1001); 
centers = NaN(numel(theta), 2); % centerline points (NaN where a ray finds no white pixel)
for k = 1:numel(theta)
    t = theta(k);
    % Points along one ray
    x = cx + (0:rmax).*cos(t);
    y = cy + (0:rmax).*sin(t);

    % Keep points inside the image
    valid = x >= 1 & x <= cols & y >= 1 & y <= rows;
    x = x(valid);
    y = y(valid);

    % Pixel values (nearest pixel, no bilinear interpolation)
    idx = sub2ind(size(BW), round(y), round(x));
    vals = BW(idx);

    if any(vals)
        % Positions of white pixels (distance from the origin)
        r_vals = find(vals);
        % Centroid (mean distance)
        r_mean = mean(r_vals);
        % Coordinates of the center point
        x_mean = cx + r_mean * cos(t);
        y_mean = cy + r_mean * sin(t);
        centers(k,:) = [x_mean, y_mean];
    end
end
% fill missing points by interpolating from neighbours -> always 1001 points
centers = fillmissing(centers, 'linear', 'EndValues', 'nearest');

% Plot the result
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

clearvars -except centers cfg