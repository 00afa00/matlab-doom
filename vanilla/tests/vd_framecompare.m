function result = vd_framecompare(args, keysFile, framesFile, quitTic, opts)
%VD_FRAMECOMPARE  Run the game from D_DoomMain and compare every frame with the reference's.
%   vd_framecompare(args, keysFile, framesFile, quitTic) runs D_RunFrame until the end of the
%   run, with the keys of keysFile ('' for none) and quitting at gametic quitTic (inf for never),
%   as the reference's i_stub.c does with REFKEYS and REFQUIT. Each frame is compared with its
%   line in framesFile, the reference's REFFRAMES: gametic, gamestate, rndindex, paletteSum,
%   pixelSum. It stops at the first difference and reports it. Then it runs the reference again
%   to dump that frame, and saves ours and theirs as PNGs in tests/framediff. See vd_refrun.
%   The one thing it lets pass: pixels that in C come from memory it never set, a sprite
%   column's first row reading 127 bytes on, past the end of its lump, into zone memory, and
%   the clip arrays in low detail. They are counted, and only those exact pixels may differ.
%   Fields of opts, all optional: maxFrames, wad (the WAD file), saves (a folder that stays,
%   instead of an empty one, as vd_refrun's reference runs start in one), work (vd_refrun's).

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
root = fileparts(here);
addpath(root);
vd_path();
if nargin < 2, keysFile = ''; end
if nargin < 4, quitTic = inf; end
if nargin < 5, opts = struct(); end
maxFrames = inf;
if isfield(opts, 'maxFrames'), maxFrames = opts.maxFrames; end
ref = vd_refrun();
wad = fullfile(ref, 'wad', 'doom1.wad');
refopts = struct();
if isfield(opts, 'wad')
    wad = opts.wad;
    refopts.wad = fileparts(wad);
end
if isfield(opts, 'work'), refopts.work = opts.work; end

want = readFrames(framesFile);
d = G_NewState();
d.iwadpath = wad;
if isfield(opts, 'saves')
    d.savedir = opts.saves;
else
    saves = tempname;
    mkdir(saves);
    d.savedir = saves;
    cleanup = onCleanup(@() rmdir(saves, 's'));
end
d.singletics = true;
d.fakeclock = true;
if ~isempty(keysFile)
    d.i_keyscript = readKeys(keysFile);
end
d.i_quittic = quitTic;

d.track_ub = true;
state = struct('n', 0, 'bad', false, 'ubFrames', 0, 'ubPixels', 0, 'tic', -1, 'kept', 0);
dumpDir = '';
    function check(s)
        if state.bad, return; end
        state.n = state.n + 1;
        n = state.n;
        ours = [s.gametic, s.gamestate, s.rndindex, s.paletteSum, s.pixelSum];
        if s.gametic ~= state.tic
            s.ub_ind(1:state.kept) = [];
            state.tic = s.gametic;
        end
        state.kept = numel(s.ub_ind);
        if n <= size(want, 1) && all(ours(1:4) == want(n, 2:5)) && ours(5) ~= want(n, 6) && ~isempty(s.ub_ind)
            % Fixes the bytes C read from memory it never set, if those are the only difference.
            if isempty(dumpDir)
                dumpDir = tempname;
                mkdir(dumpDir);
                o = refopts;
                o.dump = dumpDir;
                o.every = 1;
                vd_refrun(args, keysFile, tempname, quitTic, o);
            end
            theirs = readRaw(fullfile(dumpDir, sprintf('f%06d.raw', n - 1)));
            where = find(theirs ~= s.scr0);
            if ~isempty(where) && all(ismember(where, s.ub_ind))
                s.scr0(where) = theirs(where);
                state.ubFrames = state.ubFrames + 1;
                state.ubPixels = state.ubPixels + numel(where);
                if n >= maxFrames, s.quitting = true; end
                return;
            end
        end
        if n > size(want, 1) || any(ours ~= want(n, 2:6))
            state.bad = true;
            state.ours = ours;
            if n <= size(want, 1)
                state.theirs = want(n, 2:6);
            else
                state.theirs = [];
            end
            state.screen = s.scr0;
            s.quitting = true;
        elseif n >= maxFrames
            s.quitting = true;
        end
    end
d.frame_hook = @check;

evalc('D_DoomMain(d, args);');
started = tic;
if ~d.quitting && d.demorecording, G_BeginRecording(d); end
while ~d.quitting
    D_RunFrame(d);
end
if ~isempty(dumpDir), rmdir(dumpDir, 's'); end
result = struct('ok', ~state.bad, 'frames', state.n, 'expected', size(want, 1), 'firstBadFrame', -1, ...
    'ours', [], 'theirs', [], 'seconds', toc(started), 'state', d, 'ubFrames', state.ubFrames, 'ubPixels', state.ubPixels);
names = {'gametic', 'gamestate', 'rndindex', 'paletteSum', 'pixelSum'};
if state.bad
    result.firstBadFrame = state.n - 1;
    result.ours = state.ours;
    result.theirs = state.theirs;
    fprintf('frame %d differs\n', state.n - 1);
    for k = 1:5
        if isempty(state.theirs)
            fprintf('  %-10s ours %.0f, the reference has no such frame\n', names{k}, state.ours(k));
        else
            fprintf('  %-10s ours %.0f, theirs %.0f\n', names{k}, state.ours(k), state.theirs(k));
        end
    end
    if ~isempty(state.theirs) && state.ours(5) ~= state.theirs(5)
        saveDifference(d, state, args, keysFile, quitTic, here, refopts);
    end
elseif isfinite(maxFrames) && state.n >= maxFrames
    fprintf('all %d frames asked for identical\n', state.n);
elseif state.n ~= size(want, 1)
    result.ok = false;
    fprintf('only %d frames, the reference has %d\n', state.n, size(want, 1));
else
    fprintf('all %d frames identical, %.1f frames per second\n', state.n, state.n / result.seconds);
    if state.ubFrames > 0
        fprintf('  except %d pixels in %d frames, all where C reads memory it never set\n', ...
            state.ubPixels, state.ubFrames);
    end
end
end

function a = readRaw(file)
fid = fopen(file, 'rb');
a = reshape(fread(fid, 64000, '*uint8'), 320, 200)';
fclose(fid);
end

function want = readFrames(file)
fid = fopen(file, 'r');
assert(fid > 0, 'vd_framecompare:file', 'Cannot read %s', file);
want = fscanf(fid, '%f', [6 inf])';
fclose(fid);
end

function k = readKeys(file)
fid = fopen(file, 'r');
assert(fid > 0, 'vd_framecompare:file', 'Cannot read %s', file);
c = textscan(fid, '%f %c %f');
fclose(fid);
k = [c{1}, double(c{2} == 'd'), c{3}];
end

function saveDifference(d, state, args, keysFile, quitTic, here, refopts)
% Dump the frame from the reference: frame numbers divisible by it are written.
frame = state.n - 1;
out = fullfile(here, 'framediff');
if ~isfolder(out), mkdir(out); end
dump = tempname;
mkdir(dump);
refopts.dump = dump;
refopts.every = max(frame, 1);
vd_refrun(args, keysFile, tempname, quitTic, refopts);
raw = fullfile(dump, sprintf('f%06d.raw', frame));
pal = W_CacheLumpName(d, 'PLAYPAL');
map = reshape(double(pal(1:768)), 3, 256)' / 255;
imwrite(state.screen, map, fullfile(out, sprintf('f%06d_ours.png', frame)));
if isfile(raw)
    theirs = readRaw(raw);
    imwrite(theirs, map, fullfile(out, sprintf('f%06d_ref.png', frame)));
    [r, c] = find(theirs ~= state.screen);
    fprintf('  %d pixels differ, rows %d to %d, columns %d to %d (from 0). PNGs in %s\n', ...
        numel(r), min(r) - 1, max(r) - 1, min(c) - 1, max(c) - 1, out);
end
rmdir(dump, 's');
end
