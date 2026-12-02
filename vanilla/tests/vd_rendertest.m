function result = vd_rendertest(demo, dumpDir, framesFile, maxBad, wadPath, blocks, detail)
%VD_RENDERTEST  Play a demo, render every tic and compare the 3D view with the C program's frames.
%   vd_rendertest                 demo1 with ..\matlab-doom-ref\dump\demo1 and trace\demo1.frames.txt
%   vd_rendertest('demo2', dumpDir, framesFile)   other dumps, made with the reference program
%   Every tic is rendered, because the fuzz effect's position carries over from frame to frame.
%   Frames during a wipe show the melt, so they are left out: they share their gametic.
%   Only the view rectangle is compared: the status bar and border are not the renderer's.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
root = fileparts(here);
addpath(root);
vd_path();
ref = fullfile(fileparts(root), '..', 'matlab-doom-ref');
if nargin < 1, demo = 'demo1'; end
if nargin < 2, dumpDir = fullfile(ref, 'dump', demo); end
if nargin < 3, framesFile = fullfile(ref, 'trace', [demo '.frames.txt']); end
if nargin < 4, maxBad = inf; end
if nargin < 5, wadPath = fullfile(ref, 'wad', 'doom1.wad'); end
if nargin < 6, blocks = 9; end
if nargin < 7, detail = 0; end

frames = readmatrix(framesFile, 'FileType', 'text');    % frame gametic gamestate rndindex palette pixels
% Which frame to check at which gametic.
files = dir(fullfile(dumpDir, 'f*.raw'));
check = containers.Map('KeyType', 'double', 'ValueType', 'any');
counts = accumarray(frames(:, 2) + 1, 1);
for k = 1:numel(files)
    f = sscanf(files(k).name, 'f%d.raw');
    row = find(frames(:, 1) == f, 1);
    if isempty(row), continue; end
    g = frames(row, 2);
    if counts(g + 1) > 1 || frames(row, 3) ~= 0, continue; end      % a wipe, or not in a level
    check(g) = fullfile(dumpDir, files(k).name);
end

d = G_NewState(wadPath);
V_Init(d);
R_Init(d);
R_SetViewSize(d, blocks, detail);
G_DoPlayDemo(d, upper(demo));
elapsed = 0;
slowest = 0;
rendered = 0;
compared = 0;
different = 0;
bad = 0;
fixedFrames = 0;
while ~d.demofinished
    G_Ticker(d);
    if d.demofinished, break; end
    d.gametic = d.gametic + 1;
    if d.setsizeneeded, R_ExecuteSetViewSize(d); end
    if d.gamestate == d.E.GS_LEVEL
        started = tic;
        R_RenderPlayerView(d, d.displayplayer);
        if d.fixedcolormap, fixedFrames = fixedFrames + 1; end
        t = toc(started);
        elapsed = elapsed + t;
        slowest = max(slowest, t);
        rendered = rendered + 1;
        if isKey(check, d.gametic)
            fid = fopen(check(d.gametic), 'rb');
            raw = fread(fid, inf, '*uint8');
            fclose(fid);
            theirs = reshape(raw, 320, 200)';
            % HU_Drawer writes messages over the top 8 rows of the screen.
            rows = max(d.viewwindowy, 8) + 1 : d.viewwindowy + d.viewheight;
            cols = d.viewwindowx + 1 : d.viewwindowx + d.scaledviewwidth;
            diffs = d.scr0(rows, cols) ~= theirs(rows, cols);
            n = nnz(diffs);
            compared = compared + 1;
            different = different + n;
            if n == 0
                fprintf('gametic %5d: same\n', d.gametic);
            else
                bad = bad + 1;
                [r, c] = find(diffs);
                fprintf('gametic %5d: %d pixels differ, rows %d to %d, columns %d to %d, first (%d, %d) ours %d theirs %d (%s)\n', ...
                    d.gametic, n, min(r) - 1, max(r) - 1, min(c) - 1, max(c) - 1, r(1) - 1, c(1) - 1, ...
                    d.scr0(rows(r(1)), cols(c(1))), theirs(rows(r(1)), cols(c(1))), check(d.gametic));
                if bad >= maxBad, break; end
            end
        end
    end
end
result = struct('compared', compared, 'different', different, 'rendered', rendered, ...
    'msPerFrame', 1000 * elapsed / max(rendered, 1), 'slowestMs', 1000 * slowest, 'state', d);
fprintf('fuzzpos at the end %d, frames with a fixed colormap %d\n', d.fuzzpos, fixedFrames);
fprintf('%s: %d frames compared, %d pixels different, %d frames rendered, %.1f ms per frame, slowest %.1f ms\n', ...
    demo, compared, different, rendered, result.msPerFrame, result.slowestMs);
assert(compared > 0, 'vd_rendertest:nothing', 'No frames were compared.');
assert(different == 0, 'vd_rendertest:different', 'The view does not match the C program.');
disp('rendertest OK');
end
