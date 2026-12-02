function vd_rendercover(maps, tics)
%VD_RENDERCOVER  Scenes the demos do not show, compared with the C program frame by frame.
%   With cheats: god mode, no clipping through walls, invisibility (fuzz on the weapon),
%   invulnerability (the inverse colormap) and light goggles (fixed
%   colormap 1), walking and turning and firing through whole maps of the shareware game.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if nargin < 1, maps = [1 2 3 4 5 6 7 8 9]; end
if nargin < 2, tics = 1200; end
here = fileparts(mfilename('fullpath'));
addpath(fileparts(here));
vd_path();
work = tempname;
mkdir(work);
cleanup = onCleanup(@() rmdir(work, 's'));
allOk = true;
for map = maps
    keys = zeros(0, 3);
    t = 10;
    % Type the cheats, one key per two tics.
    for word = {'iddqd', 'idkfa', 'idspispopd', 'idbeholdi'}
        for c = word{1}
            keys(end + 1, :) = [t 1 double(c)]; %#ok<AGROW>
            keys(end + 1, :) = [t + 1 0 double(c)]; %#ok<AGROW>
            t = t + 2;
        end
    end
    % Walk on, turning now and then, and fire. Each map gets other turns.
    keys(end + 1, :) = [t 1 173];               % forward
    keys(end + 1, :) = [t + 5 1 157];           % fire
    k = 0;
    while t < tics
        k = k + 1;
        t = t + 40 + mod(k * 37 * map, 70);
        key = 172 + 2 * mod(k * map, 2);        % left or right
        keys(end + 1, :) = [t 1 key]; %#ok<AGROW>
        keys(end + 1, :) = [t + 8 + mod(k * 13, 30) 0 key]; %#ok<AGROW>
        if mod(k, 6) == 2
            % Another power, on top of the others.
            word = 'vl';
            for c = ['idbehold' word(mod(floor(k / 6), 2) + 1)]
                t = t + 2;
                keys(end + 1, :) = [t 1 double(c)]; %#ok<AGROW>
                keys(end + 1, :) = [t + 1 0 double(c)]; %#ok<AGROW>
            end
        end
    end
    [~, order] = sort(keys(:, 1));
    keys = keys(order, :);
    keysFile = fullfile(work, sprintf('keys%d.txt', map));
    fid = fopen(keysFile, 'w');
    letters = 'ud';
    for r = 1:size(keys, 1)
        fprintf(fid, '%d %c %d\n', keys(r, 1), letters(keys(r, 2) + 1), keys(r, 3));
    end
    fclose(fid);
    framesFile = fullfile(work, sprintf('frames%d.txt', map));
    args = {'-warp', '1', sprintf('%d', map), '-skill', '3'};
    vd_refrun(args, keysFile, framesFile, tics);
    r = vd_framecompare(args, keysFile, framesFile, tics);
    d = r.state;
    fprintf('E1M%d: %d frames, fuzzpos %d, %s\n', map, r.frames, d.fuzzpos, mat2str(r.ok));
    allOk = allOk && r.ok;
end
assert(allOk, 'vd_rendercover:different', 'A frame does not match the C program.');
disp('rendercover OK');
end
