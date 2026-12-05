clear all
clc
close all
%% Conversion - always needed at the start

kappaCP_tomb24=kappa_CPs_tomb24;
kappaCP_tomb50=kappa_CPs_tomb50;
kappaCP_tomb74=kappa_CPs_tomb74;
% kappaCP_tomb100=kappa_CPs_tomb100;
% kappaCP_tomb124=kappa_CPs_tomb124;
% kappaCP_tomb150=kappa_CPs_tomb150;
% kappaCP_tomb174=kappa_CPs_tomb174;
% kappaCP_tomb200=kappa_CPs_tomb200;

% columns: spline2 % spline % spapi  % spline2 connected % spline connected %
% spapi connected

%% Load data when comparing different step sizes

kappa_eredeti24=kappaCP_tomb24(:, 7, 1);
kappa_eredeti50=kappaCP_tomb50(:, 7, 1);
kappa_eredeti74=kappaCP_tomb74(:, 7, 1);
% kappa_eredeti100=kappaCP_tomb100(:, 7, 1);
% kappa_eredeti124=kappaCP_tomb124(:, 7, 1);
% kappa_eredeti150=kappaCP_tomb150(:, 7, 1);
% kappa_eredeti174=kappaCP_tomb174(:, 7, 1);
% kappa_eredeti200=kappaCP_tomb200(:, 7, 1);


%% Different step sizes - raw spline
figure(10)
e8=errorbar([24:24:size(kappa_eredeti24,1)*24],mean(kappaCP_tomb24(:,2,:),3),2*std(kappaCP_tomb24(:,2,:),1,3))
hold on
e9=errorbar([50:50:size(kappa_eredeti50,1)*50],mean(kappaCP_tomb50(:,2,:),3),2*std(kappaCP_tomb50(:,2,:),1,3))
e10=errorbar([74:74:size(kappa_eredeti74,1)*74],mean(kappaCP_tomb74(:,2,:),3),2*std(kappaCP_tomb74(:,2,:),1,3))
% e11=errorbar([100:100:size(kappa_eredeti100,1)*100],mean(kappaCP_tomb100(:,2,:),3),2*std(kappaCP_tomb100(:,2,:),1,3))
% e12=errorbar([124:124:size(kappa_eredeti124,1)*124],mean(kappaCP_tomb124(:,2,:),3),2*std(kappaCP_tomb124(:,2,:),1,3))
% e13=errorbar([150:150:size(kappa_eredeti150,1)*150],mean(kappaCP_tomb150(:,2,:),3),2*std(kappaCP_tomb150(:,2,:),1,3))
% e14=errorbar([174:174:size(kappa_eredeti174,1)*174],mean(kappaCP_tomb174(:,2,:),3),2*std(kappaCP_tomb174(:,2,:),1,3))
% e15=errorbar([200:200:size(kappa_eredeti200,1)*200],mean(kappaCP_tomb200(:,2,:),3),2*std(kappaCP_tomb200(:,2,:),1,3))
e16=errorbar([24:24:size(kappa_eredeti24,1)*24],mean(kappaCP_tomb24(:,7,:),3),2*std(kappaCP_tomb24(:,7,:),1,3))
% errorbar([100:100:size(kappa_eredeti100,1)*100],mean(kappaCP_tomb100(:,7,:),3),2*std(kappaCP_tomb100(:,7,:),1,3))

legend('24','50','74','original')
%legend('24','50','74','100','124','150','174','200', 'original')
grid on
e8.LineWidth = 1;
e9.LineWidth = 1;
e10.LineWidth = 1;
% e11.LineWidth = 1;
% e12.LineWidth = 1;
% e13.LineWidth = 1;
% e14.LineWidth = 1;
% e15.LineWidth = 1;
e16.LineWidth = 1;

        xlabel('Measurement point [-]')
        ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
        title('Raw 3rd deg spline curvature for different step sizes (mean \pm 2\sigma)')
        hold off
        ax = gca;
        box off
        ax.LineWidth = 0.9; % axis line width
        ax.FontSize = 11; % larger font size
        ax.TickDir = 'out'; % ticks outside
        ax.XColor = 'k'; % x axis color
        ax.YColor = 'k'; % y axis color
        % ax.FontWeight = 'bold'; % bold axis labels
        set(findall(gca,'Type','line'),'LineWidth',1);
        % plot(kappa_eredeti)

%% Different step sizes - smoothed spapi
figure(12)
errorbar([24:24:size(kappa_eredeti24,1)*24],mean(kappaCP_tomb24(:,6,:),3),2*std(kappaCP_tomb24(:,6,:),1,3))
hold on
errorbar([50:50:size(kappa_eredeti50,1)*50],mean(kappaCP_tomb50(:,6,:),3),2*std(kappaCP_tomb50(:,6,:),1,3))
errorbar([74:74:size(kappa_eredeti74,1)*74],mean(kappaCP_tomb74(:,6,:),3),2*std(kappaCP_tomb74(:,6,:),1,3))
% errorbar([75:75:size(kappa_eredeti75,1)*75],mean(kappaCP_tomb75(:,6,:),3),2*std(kappaCP_tomb75(:,6,:),1,3))
% errorbar([25:25:size(kappa_eredeti25,1)*25],mean(kappaCP_tomb25(:,6,:),3),2*std(kappaCP_tomb25(:,6,:),1,3))
errorbar([24:24:size(kappa_eredeti24,1)*24],mean(kappaCP_tomb24(:,7,:),3),2*std(kappaCP_tomb24(:,7,:),1,3))
legend('24','25','74', 'original')
title('Smoothed spapi curvature for different step sizes (mean \pm 2\sigma)')
axis auto

   %%  Mean standard deviations   
std24mean=mean(std(kappaCP_tomb24(:,2,:),1,3))
std50mean=mean(std(kappaCP_tomb50(:,2,:),1,3))
std74mean=mean(std(kappaCP_tomb74(:,2,:),1,3))
% std100mean=mean(std(kappaCP_tomb100(:,2,:),1,3))
% std124mean=mean(std(kappaCP_tomb124(:,2,:),1,3))
% std150mean=mean(std(kappaCP_tomb150(:,2,:),1,3))
% std174mean=mean(std(kappaCP_tomb174(:,2,:),1,3))
% std200mean=mean(std(kappaCP_tomb200(:,2,:),1,3))

%% Load data when evaluating a single run

kappaCP_tomb=kappa_CPs_tomb74;
kappa_eredeti=kappa_CPs_tomb74(:, 7, 1);

%% Single run - Average curvature at CPs and "Smoothed" curvature at CP's
nCP=size(kappa_eredeti,1);

        figure()

        hold on
        e1=errorbar([1:nCP],mean(kappaCP_tomb(:,1,:),3),2*std(kappaCP_tomb(:,1,:),1,3))
        e2=errorbar([1:nCP],mean(kappaCP_tomb(:,2,:),3),2*std(kappaCP_tomb(:,2,:),1,3))
        hold on
        plot(kappa_eredeti)
        
        grid on
        xlabel('Control point [-]')
        ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex') 
        hold off
        ax = gca;
        box off
        ax.LineWidth = 0.9; % axis line width
        ax.FontSize = 11; % larger font size
        ax.TickDir = 'out'; % ticks outside
        ax.XColor = 'k'; % x axis color
        ax.YColor = 'k'; % y axis color
        % ax.FontWeight = 'bold'; % bold axis labels
        set(findall(gca,'Type','line'),'LineWidth',1);
        title("Raw result at the CPs")
        legend('2nd deg','3rd deg','original')
        e1.LineWidth = 1;
        e2.LineWidth = 1;

        figure()
        e3=errorbar([1:nCP],mean(kappaCP_tomb(:,4,:),3),2*std(kappaCP_tomb(:,4,:),1,3))
        hold on
        e4=errorbar([1:nCP],mean(kappaCP_tomb(:,5,:),3),2*std(kappaCP_tomb(:,5,:),1,3))
        plot(kappa_eredeti)

        grid on
        xlabel('Control point [-]')
        ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
        hold off
        ax = gca;
        box off
        ax.LineWidth = 0.9; % axis line width
        ax.FontSize = 11; % larger font size
        ax.TickDir = 'out'; % ticks outside
        ax.XColor = 'k'; % x axis color
        ax.YColor = 'k'; % y axis color
        % ax.FontWeight = 'bold'; % bold axis labels
        set(findall(gca,'Type','line'),'LineWidth',1);
        title("Averaged (smoothed) result at the CPs")
        legend('2nd deg','3rd deg','original')
        e3.LineWidth = 1;
        e4.LineWidth = 1;

figure()
e2=errorbar([1:nCP],mean(kappaCP_tomb(:,2,:),3),2*std(kappaCP_tomb(:,2,:),1,3))
hold on
e4=errorbar([1:nCP],mean(kappaCP_tomb(:,5,:),3),2*std(kappaCP_tomb(:,5,:),1,3))
plot(kappa_eredeti)
grid on
e2.LineWidth = 1;
        e4.LineWidth = 1;
        xlabel('Control point [-]')
        ylabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
        hold off
        ax = gca;
        box off
        ax.LineWidth = 0.9; % axis line width
        ax.FontSize = 11; % larger font size
        ax.TickDir = 'out'; % ticks outside
        ax.XColor = 'k'; % x axis color
        ax.YColor = 'k'; % y axis color
        % ax.FontWeight = 'bold'; % bold axis labels
        set(findall(gca,'Type','line'),'LineWidth',1);
        title("Best raw vs. best averaged")
        legend('3rd deg raw','3rd deg smoothed','original')

%% Single run - Histograms with normal distribution fit
kappaCP_tomb=kappa_CPs_tomb74;
kappa_eredeti=kappa_CPs_tomb74(:, 7, 1);
nCP=size(kappa_eredeti,1);

%24
% nTotal = 40;
% nCols = 4;
% nRows = 10;

%50
% nTotal = 19;
% nCols = 4;
% nRows = 5;

%74 
nTotal = 12;
nCols = 4;
nRows = 3;

figure(4)
t = tiledlayout(nRows, nCols);
title(t, 'Histograms of the curvature at the CPs (3rd deg spline) with normal fit')

plotIdx = 0;

for i = 1:nCP   % nCP = 40
    plotIdx = plotIdx + 1;

    nexttile(plotIdx)

    data = squeeze(kappaCP_tomb(i,2,:));

    h = histogram(data);
    hold on

    binw = h.BinWidth;

    mu = mean(data);
    sigma = std(data);

    x = linspace(min(data), max(data), 200);
    y = (1/(sigma*sqrt(2*pi))) * exp(-0.5*((x-mu)/sigma).^2);
    y = y * numel(data) * binw;

    plot(x, y, 'r', 'LineWidth', 1.5)
pbaspect([1 0.5 1])
    grid on
    hold off

    % tile position
    row = ceil(plotIdx / nCols);
    col = mod(plotIdx-1, nCols) + 1;

    % left column only
    if col == 1
        ylabel('count [-]', 'FontSize', 11)
    end

    % bottom row only (based on the grid, not on the last 40 tiles)
    if row == nRows
        xlabel('\kappa [1/mm]', 'FontSize', 11)
    end

end