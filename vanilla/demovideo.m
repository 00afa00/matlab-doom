function out = demovideo(demo, out, wad, height, quality)
%DEMOVIDEO  Turn a demo into an MP4 video, one frame per game tic (35 frames a second).
%   demovideo('..\saves\run.lmp')          a demo you recorded, writes run.mp4 beside it
%   demovideo('DEMO1')                     a demo inside the WAD, writes DEMO1.mp4 here
%   demovideo(demo, 'C:\path\video.mp4', 'C:\path\DOOM.WAD', 960)
%   demovideo(demo, [], [], 480, 25)       a small file, about 0.07 MB a second of video
%   The default, height 720 and quality 50, makes about 0.5 MB a second.
%   The demo is played by the game itself, with no window and no clock, so no frame is lost
%   however slow the computer. The video has no sound. Use the WAD the demo was recorded with.
%
%   Recording a demo:  doom('-warp', '1', '1', '-record', 'run')
%   Play, and press q to stop recording. The game then closes and writes saves\run.lmp.
%   Do not name a demo after a map (e1m1): the game would find the demo instead of the map.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
addpath(here);
vd_path();

demo = char(demo);
if nargin < 3 || isempty(wad)
    wad = fullfile(here, '..', '..', 'matlab-doom-ref', 'wad', 'doom1.wad');
    if ~isfile(wad), wad = fullfile(here, '..', 'wad', 'freedoom1.wad'); end
end
wad = char(wad);
assert(isfile(wad), 'demovideo:wad', 'WAD not found: %s', wad);
if nargin < 4 || isempty(height), height = 720; end
if nargin < 5 || isempty(quality), quality = 50; end

% The game reads the demo from a .lmp file whose name is also its lump name.
work = tempname;
mkdir(work);
removeWork = onCleanup(@() rmdir(work, 's'));
if isfile(demo)
    copyfile(demo, fullfile(work, 'VIDDEMO.lmp'));
    [folder, base] = fileparts(demo);
    defaultOut = fullfile(folder, [base '.mp4']);
else
    w = G_NewState();
    W_Init(w, wad);
    assert(W_CheckNumForName(w, upper(demo)) >= 0, 'demovideo:demo', ...
        'No demo file or WAD lump called %s', demo);
    bytes = W_CacheLumpName(w, upper(demo));
    fid = fopen(fullfile(work, 'VIDDEMO.lmp'), 'wb');
    fwrite(fid, bytes, 'uint8');
    fclose(fid);
    defaultOut = fullfile(pwd, [upper(demo) '.mp4']);
end
if nargin < 2 || isempty(out), out = defaultOut; end
out = char(out);

% Doom's pixels are taller than wide: 320x200 fills a 4:3 screen.
height = 2 * round(height / 2);
width = 2 * round(height * 4 / 3 / 2);
rows = floor((0:height - 1) * 200 / height) + 1;
cols = floor((0:width - 1) * 320 / width) + 1;

v = VideoWriter(out, 'MPEG-4');
v.FrameRate = 35;
v.Quality = quality;
open(v);
closeVideo = onCleanup(@() close(v));

d = G_NewState();
d.iwadpath = wad;
d.myargv = {'doom', '-timedemo', 'VIDDEMO'};
d.myargc = numel(d.myargv);
d.fakeclock = true;
frames = 0;
started = tic;
d.i_capture = @capture;

back = cd(work);
goBack = onCleanup(@() cd(back));
evalc('D_DoomMain(d);');
clear goBack
while ~d.quitting
    D_RunFrame(d);
end
clear closeVideo
fprintf('%d frames (%.1f s of video) in %.0f s: %s\n', frames, frames / 35, toc(started), out);
if nargout == 0, clear out; end

    function capture(d)
        if isempty(d.i_palette), return; end      % before the first palette
        pal = uint8(round(d.i_palette * 255));
        idx = double(d.scr0(rows, cols)) + 1;
        writeVideo(v, reshape(pal(idx, :), height, width, 3));
        frames = frames + 1;
        if mod(frames, 700) == 0
            fprintf('  %d frames, %.0f s\n', frames, toc(started));
        end
    end
end
