%% Bending moment of the wire rope for the 55 loading states
% For every state the rope geometry (x, y, arc length) and the force of the
% bending machine are loaded, the support forces F1 and F2 are computed from
% moment equilibrium, then the bending moment along the rope and its maximum.
% Result: M_max_all (maximum bending moment of every state)

% folder of this script (works with F5 and with Run Section)
here = fileparts(mfilename('fullpath'));
if ~isfile(fullfile(here, 'bending_moment_calculation.m'))
    here = fileparts(matlab.desktop.editor.getActiveFilename);
end
folder = fullfile(here, 'moment_calculation', 'data', 'rope_geometry');
load(fullfile(here, 'moment_calculation', 'data', 'force', 'F_55.mat'))   % forces of the bending machine
load(fullfile(here, 'results', 'y_intersects_all.mat'))                  % kappa_max of every state (for the last plot)

%% Parameters
g = 9.81; % [m/s^2]
m = 20 / 1000; % [kg]
p0 = m*g/200; % [N/mm]
 
% Results
numFiles =55;
M_max_all = zeros(numFiles,1);
F_55=F_55(1:numFiles,:)

% F_55(i) is the force belonging to the i-th state

for k = 1:numFiles
    % Load the geometry of this state
     fileName = fullfile(folder, sprintf('1x19_2 2 specimen_%d.mat', k));
    data = load(fileName);  % contains x_raw_ossz, y_raw_ossz, s_raw_ossz
    
    % Local variables
    x_raw_ossz = data.x_raw_ossz;
    y_raw_ossz = data.y_raw_ossz;
    s_raw_ossz = data.s_raw_ossz;
    
    F = F_55(k);  % force of this state
    
    % Bending moment - support forces F1 and F2 from moment equilibrium

    y_max_idx = find(y_raw_ossz == min(y_raw_ossz));
    y_end_idx = length(y_raw_ossz);
    M = zeros(y_end_idx,1);
    x_kozep=x_raw_ossz(y_max_idx);
    x_end=x_raw_ossz(y_end_idx);
    
    for j = 1:y_max_idx
        for i = 2:j
            M(j) = M(j) + p0*(s_raw_ossz(i)-s_raw_ossz(i-1))*(x_raw_ossz(j)-(x_raw_ossz(i)+x_raw_ossz(i-1))/2);
        end
        p_bal = M(j);
    end

    for k2 = y_end_idx:-1:(y_max_idx+1)
        for l = (y_end_idx-1):-1:k2
            M(k2) = M(k2) + p0*(s_raw_ossz(l+1)-s_raw_ossz(l))*((x_raw_ossz(l)+x_raw_ossz(l+1))/2 - x_raw_ossz(k2));
        end
        p_jobb = M(k2);
    end
    
    F1 = (F*(x_end - x_kozep) + p_jobb - p_bal) / x_end;
    F2 = F - F1;
    
M = zeros(y_end_idx,1);

    for j = 1:y_max_idx
        for i = 2:j
            M(j) = M(j) + p0*(s_raw_ossz(i)-s_raw_ossz(i-1))*(x_raw_ossz(j)-(x_raw_ossz(i)+x_raw_ossz(i-1))/2);
        end
        M(j) = M(j) + x_raw_ossz(j)*F1;
    end

    for k2 = y_end_idx:-1:(y_max_idx+1)
        for l = (y_end_idx-1):-1:k2
            M(k2) = M(k2) + p0*(s_raw_ossz(l+1)-s_raw_ossz(l))*((x_raw_ossz(l)+x_raw_ossz(l+1))/2 - x_raw_ossz(k2));
        end
        M(k2) = M(k2) + (x_raw_ossz(y_end_idx)-x_raw_ossz(k2))*F2;
    end
    % Maximum bending moment
    M_max_all(k) = max(M);
end

% Print the results
disp(M_max_all);

figure(1)
plot(x_raw_ossz, M)
        
        grid on
        xlabel('x [mm]')
        ylabel('M [Nmm]')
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
        legend('Bending moment distribution (F=0.68 N)')
        title('Bending moment along the rope (last state)')

figure(2)
plot(s_raw_ossz, M)
xlabel('s [mm]')
ylabel('M [Nmm]')
title('Bending moment along the arc length (last state)')

%% Maximum curvature vs. maximum bending moment

figure(10)
plot(y_intersects_spline, M_max_all)
hold on
plot(y_intersects_spline(1), M_max_all(1), 'r+', 'LineWidth', 1,'MarkerSize', 8)
        grid on
        xlabel('$\kappa\,[1/\mathrm{mm}]$', 'Interpreter', 'latex')
        ylabel('M_{max} [Nmm]')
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
        legend('Wire rope', 'Start')
        title('Wire rope: curvature - bending moment curve')