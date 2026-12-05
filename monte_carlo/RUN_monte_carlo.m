clear all
clc
close all

%%
u = 15000;

%%
% the monte_carlo folder (works with F5 and with Run Section)
mc_dir = fileparts(mfilename('fullpath'));
if ~isfile(fullfile(mc_dir, 'main_for_monte_carlo.m'))
    mc_dir = fileparts(matlab.desktop.editor.getActiveFilename);
end
cd(mc_dir)
addpath(genpath(fullfile(mc_dir, '..'))) % the shared functions are in the parent folder
step_ertekek = [24, 50, 74];
futas_index=1;
for b = 1:length(step_ertekek)
    step_valtozo = step_ertekek(b);  % the step size is varied with this
   for k = 1:u
    
       clearvars -except step_ertekek b step_valtozo k u futas_index kappa_CPs_tomb

        run('main_for_monte_carlo.m');
      
  
        kappa_CPs = [
            transpose(kappaCP), ...
            transpose(k_CP_spline), ...
            transpose(k_CP_spapi), ...
            transpose(k_CPM_spline2), ...
            transpose(k_CPM_spline), ...
            transpose(k_CPM_spapi), ...
            transpose(kappaCP_eredeti), ...
            transpose(k_CP_spaps)
        ];

nTarget = 40;
nCols = size(kappa_CPs,2);
nCurrent = size(kappa_CPs,1);

if nCurrent < nTarget
    kappa_CPs(nCurrent+1:nTarget, :) = NaN;   % pad with NaN
end

        % kappa_CPs_cell{futas_index} = kappa_CPs;
        kappa_CPs_tomb(:,:,futas_index)=kappa_CPs;
        % columns saved from one run:
        % 2nd deg, 3rd deg, spapi, 2nd deg connected, 3rd deg connected,
        % spapi connected, true kappa, spaps
   
        futas_index=futas_index+1
        
   end
end
%%
    save('kappa_CPs_tomb', 'kappa_CPs_tomb');