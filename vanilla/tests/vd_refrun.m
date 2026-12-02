function ref = vd_refrun(args, keysFile, framesFile, quitTic, opts)
%VD_REFRUN  Run the reference program, writing a REFFRAMES file, or give its folder.
%   ref = vd_refrun() is the reference's folder.
%   vd_refrun(args, keysFile, framesFile, quitTic, opts): keysFile may be '', quitTic inf. Fields
%   of opts, all optional: dump and every (REFDUMP, REFDUMPEVERY), wad (the DOOMWADDIR), work
%   (the folder to start in, where its save games go). Without work it starts in an empty
%   folder, so that no run sees the save games of another.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
ref = fullfile(fileparts(here), '..', '..', 'matlab-doom-ref');
if ~isfolder(ref), ref = 'C:\Users\afaru\matlab-doom-ref'; end
if nargin == 0, return; end
if nargin < 5, opts = struct(); end

if isfield(opts, 'work')
    work = opts.work;
else
    work = tempname;
    mkdir(work);
    cleanup = onCleanup(@() rmdir(work, 's'));
end
wad = fullfile(ref, 'wad');
if isfield(opts, 'wad'), wad = opts.wad; end
env = sprintf('set "DOOMWADDIR=%s" && set "HOME=%s" && set "REFFRAMES=%s"', wad, ref, absolute(framesFile));
if ~isempty(keysFile)
    env = sprintf('%s && set "REFKEYS=%s"', env, absolute(keysFile));
end
if isfinite(quitTic)
    env = sprintf('%s && set "REFQUIT=%d"', env, quitTic);
end
if isfield(opts, 'dump')
    env = sprintf('%s && set "REFDUMP=%s" && set "REFDUMPEVERY=%d"', env, opts.dump, opts.every);
end
exe = fullfile(ref, 'build2', 'reftrace.exe');
cmd = sprintf('cd /d "%s" && %s && "%s" %s', work, env, exe, strjoin(args, ' '));
[~, ~] = system(cmd);
assert(isfile(absolute(framesFile)), 'vd_refrun:frames', 'The reference wrote no frames: %s', cmd);
end

function p = absolute(p)
if ~contains(p, ':')
    p = fullfile(pwd, p);
end
end
