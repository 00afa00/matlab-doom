function vd_hudtest(demoDump)
%VD_HUDTEST  Compare the status bar, the messages and the automap with the C source's frames.
%   vd_hudtest            all parts, with the dumps of demo 1 in the reference folder
%   vd_hudtest(demoDump)  another folder of dumps of demo 1, such as one with REFDUMPEVERY=1
%
%   Demo 1, drawing only the status bar: rows 168 to 199 of every dumped frame, without the 3D
%   view, and rndindex and the palette of every frame.
%   Key scripts, in -warp games from D_DoomMain: vd_framecompare compares every whole frame, with
%   the automap's keys, the cheats and their messages, death with the automap open, and a level
%   change. The reference's frames are made if they are missing. See hudKeys and deathKeys.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
root = fileparts(here);
addpath(root);
vd_path();
ref = vd_refrun();
if nargin < 1, demoDump = fullfile(ref, 'dump', 'demo1'); end

bad = playDemo(fullfile(ref, 'wad', 'doom1.wad'), demoDump, fullfile(ref, 'trace', 'demo1.frames.txt'));
bad = bad + playKeys(ref, 'hudkeys', {'-warp', '1', '3', '-skill', '4'}, hudKeys(), 340);
bad = bad + playKeys(ref, 'deathkeys', {'-warp', '1', '3', '-skill', '5'}, deathKeys(), 1500);
assert(bad == 0, 'vd_hudtest:differs', 'The display differs from the C source: %d differences.', bad);
disp('hudtest OK');
end

function bad = playDemo(wad, dumpDir, framesFile)
d = G_NewState(wad);
V_Init(d);
HU_Init(d);
ST_Init(d);
S_Init(d, 8, 8);    % the default volumes: how far a sound is audible decides if it draws M_Random
frames = readmatrix(framesFile, 'FileType', 'text');
G_DoPlayDemo(d, 'DEMO1');
bad = 0;
checked = 0;
started = tic;
while ~d.demofinished
    G_Ticker(d);
    if d.demofinished, break; end

    % The tickers, in G_Ticker's order. G_Ticker leaves them to a game with a D_DoomMain.
    ST_Ticker(d);
    AM_Ticker(d);
    HU_Ticker(d);
    d.gametic = d.gametic + 1;

    rows = frames(frames(:, 2) == d.gametic, :);
    if isempty(rows), break; end
    row = rows(end, :);
    wipe = size(rows, 1) > 1;
    if wipe
        % wipe_initMelt in the first D_Display of a wipe
        d.rndindex = mod(d.rndindex + 320, 256);
    end
    if d.rndindex ~= row(4)
        fprintf('tic %d: rndindex %d, C has %d\n', d.gametic, d.rndindex, row(4));
        bad = bad + 1;
    end

    ST_Drawer(d, false, wipe);

    if d.paletteSum ~= row(5)
        fprintf('tic %d: palette %d, C has its hash %d\n', d.gametic, d.st_palette, row(5));
        bad = bad + 1;
    end
    file = fullfile(dumpDir, sprintf('f%06d.raw', row(1)));
    if isfile(file)
        fid = fopen(file, 'rb');
        theirs = fread(fid, [320 200], '*uint8')';
        fclose(fid);
        checked = checked + 1;
        differs = d.scr0(169:200, :) ~= theirs(169:200, :);
        if any(differs(:))
            [ys, xs] = find(differs);
            fprintf('tic %d, frame %d: %d pixels differ, x %d..%d, y %d..%d\n', d.gametic, row(1), ...
                nnz(differs), min(xs) - 1, max(xs) - 1, min(ys) + 167, max(ys) + 167);
            bad = bad + 1;
        end
    end
    if bad > 20, break; end
end
fprintf('demo1: %d frames compared in rows 168-199, %d tics, %d differences, %.1f s\n', ...
    checked, d.gametic, bad, toc(started));
end

function bad = playKeys(ref, name, args, keys, quitTic)
keyFile = fullfile(ref, 'trace', [name '.txt']);
framesFile = fullfile(ref, 'trace', [name '.frames.txt']);
% Always made anew, so that changing a scenario cannot compare with an old file.
writeKeys(keyFile, keys);
vd_refrun(args, keyFile, framesFile, quitTic);
r = vd_framecompare(args, keyFile, framesFile, quitTic);
fprintf('%s: %d frames compared whole, of %d\n', name, r.frames, r.expected);
bad = ~r.ok;
end

function writeKeys(file, keys)
fid = fopen(file, 'w');
for row = keys'
    tic = row{1};
    text = row{2};
    if isnumeric(text)
        fprintf(fid, '%d %c %d\n', tic, row{3}, text);
    else
        for c = double(text)
            fprintf(fid, '%d d %d\n%d u %d\n', tic, c, tic, c);
        end
    end
end
fclose(fid);
end

function k = hudKeys()
% Rows of tic, then text to type or a key code with 'd' or 'u'. The automap's keys, then cheats.
TAB = 9;
k = {5, TAB, 'd'; 6, TAB, 'u'; 20, 'g', ''; 30, 'iddt', ''; 40, 'iddt', ''; 50, 'iddt', ''
    60, 'm', ''; 62, 'm', ''; 70, 'f', ''; 72, 174, 'd'; 80, 174, 'u'; 82, 173, 'd'; 85, 173, 'u'
    90, '0', ''; 95, '0', ''; 100, 45, 'd'; 115, 45, 'u'; 120, 61, 'd'; 160, 61, 'u'
    165, 'c', ''; 170, 'f', ''; 175, 'g', ''
    180, 'idkfa', ''; 190, 'iddqd', ''; 200, 'idbehold', ''; 205, 'idbeholds', ''
    210, 'idbeholdv', ''; 215, 'idbeholdr', ''; 220, 'idbeholda', ''; 225, 'idbeholdl', ''
    230, 'idchoppers', ''; 235, 'idspispopd', ''; 240, 'idclip', ''; 250, 'idmus12', ''
    255, 'idmypos', ''; 260, TAB, 'd'; 261, TAB, 'u'; 270, 'idfa', ''; 280, 'iddqd', ''
    300, TAB, 'd'; 301, TAB, 'u'; 320, TAB, 'd'; 321, TAB, 'u'};
end

function k = deathKeys()
% Nightmare, standing still with the automap open until killed at about tic 1226, which closes it.
% Then reborn, the automap again, and the level cheat, valid and not.
TAB = 9;
SPACE = 32;
k = {5, TAB, 'd'; 6, TAB, 'u'; 15, 'iddt', ''; 25, 'iddt', ''
    1300, SPACE, 'd'; 1302, SPACE, 'u'; 1320, TAB, 'd'; 1321, TAB, 'u'; 1340, TAB, 'd'; 1341, TAB, 'u'
    1400, 'idclev13', ''; 1420, TAB, 'd'; 1421, TAB, 'u'; 1440, TAB, 'd'; 1441, TAB, 'u'
    1460, 'idclev99', ''};
end
