function save_figure(fig, name, folder)
%SAVE_FIGURE  Ábra mentése PNG-be (300 dpi), pl. a README-hez.
%   save_figure(fig, 'hysteresis')            -> figures/hysteresis.png
%   save_figure(fig, 'hysteresis', 'kimenet') -> kimenet/hysteresis.png

    if nargin < 3, folder = 'figures'; end
    if ~exist(folder, 'dir'), mkdir(folder); end
    exportgraphics(fig, fullfile(folder, [name '.png']), ...
        'Resolution', 300, 'BackgroundColor', 'white');
end
