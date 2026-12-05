%% Curvature estimation - wire rope measurement
% Runs the image processing and the curvature estimation on one photo of
% the wire rope measurement (wire_rope_measurement/images).

img_nr = 25;   % image number: 1 ... 55 (IMG_001 ... IMG_055)

% settings of this measurement
cfg.img_file  = fullfile('wire_rope_measurement', 'images', sprintf('IMG_%03d.JPG', img_nr));
cfg.threshold = 0.60;        % binarization threshold
cfg.px2mm     = 250/2262;    % pixel to mm conversion

% run from this folder (works with F5 and with Run Section)
root = fileparts(mfilename('fullpath'));
if ~isfile(fullfile(root, 'image_processing.m'))
    root = fileparts(matlab.desktop.editor.getActiveFilename);
end
cd(root)

run('image_processing.m')            % -> centers
run('main_curvature_estimation.m')
