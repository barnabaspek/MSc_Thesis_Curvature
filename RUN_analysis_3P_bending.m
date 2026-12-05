%% Curvature estimation - generated 3-point bending (validation)
% Runs the image processing and the curvature estimation on one scanned
% 3-point bending curve, then compares the result with the known curvature
% (generated_3P_bending/generated_3P_bending.m).

line_width = 2;   % printed line width [mm]: 2, 5 or 8
position   = 6;   % bending position: 1 ... 8

% settings of this measurement
cfg.position  = position;
cfg.img_file  = fullfile('generated_3P_bending', 'scans', sprintf('scan_%dmm_pos%d.png', line_width, position));
cfg.threshold = 0.20;        % binarization threshold
cfg.px2mm     = 100/1510;    % pixel to mm conversion (400 dpi scan)

% run from this folder (works with F5 and with Run Section)
root = fileparts(mfilename('fullpath'));
if ~isfile(fullfile(root, 'image_processing.m'))
    root = fileparts(matlab.desktop.editor.getActiveFilename);
end
cd(root)

run('image_processing.m')            % -> centers
run('main_curvature_estimation.m')
run(fullfile('generated_3P_bending', 'generated_3P_bending.m'))   % comparison with the known curvature
