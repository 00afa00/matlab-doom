function vd_soundtrace(logDir, demos)
%VD_SOUNDTRACE  Every I_StartSound of a demo, with M_Random's position, against the C source.
%   logDir holds demoN.log, from tools/reftrace/build_soundtrace.sh's program, run as
%   SOUNDLOG=demoN.log soundtrace.exe -timedemo demoN. It has every argument of every sound
%   and the random position after it. Only sound's calls to M_Random are left in that program,
%   so this needs no status bar or wipe. The shim folder replaces I_StartSound with one that
%   records its arguments, in the same way.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

root = fileparts(fileparts(mfilename('fullpath')));
addpath(root);
vd_path();
shim = fullfile(tempname);
mkdir(shim);
cleanup = onCleanup(@() cleanupShim(shim));
fid = fopen(fullfile(shim, 'I_StartSound.m'), 'w');
fprintf(fid, 'function h = I_StartSound(d, id, vol, sep, pitch, priority)\n');
fprintf(fid, 'global VD_LOG VD_N\nVD_N = VD_N + 1;\nif VD_N > size(VD_LOG, 1), VD_LOG(2 * VD_N, 7) = 0; end\n');
fprintf(fid, 'VD_LOG(VD_N, :) = [d.gametic id vol sep pitch priority d.rndindex];\nh = 0;\nend\n');
fclose(fid);
addpath(shim);
if nargin < 2, demos = {'demo1', 'demo2', 'demo3'}; end
wad = fullfile(fileparts(fileparts(root)), 'matlab-doom-ref', 'wad', 'doom1.wad');
global VD_LOG VD_N %#ok<GVMIS>
for k = 1:numel(demos)
    want = readmatrix(fullfile(logDir, [demos{k} '.log']), 'FileType', 'text', 'Delimiter', ' ');
    VD_LOG = zeros(4096, 7);
    VD_N = 0;
    d = G_NewState(wad);
    d.fakeclock = true;
    S_Init(d, 8, 8);
    G_DoPlayDemo(d, upper(demos{k}));
    while ~d.demofinished
        G_Ticker(d);
        if d.demofinished, break; end
        d.gametic = d.gametic + 1;
        S_UpdateSounds(d, d.pl_mo(d.consoleplayer));
    end
    got = VD_LOG(1:VD_N, :);
    n = min(size(got, 1), size(want, 1));
    bad = find(any(got(1:n, :) ~= want(1:n, :), 2), 1);
    if ~isempty(bad)
        error('vd_soundtrace:diff', '%s sound %d: ours %s, C %s', demos{k}, bad, mat2str(got(bad, :)), mat2str(want(bad, :)));
    end
    assert(size(got, 1) == size(want, 1), 'vd_soundtrace:count', '%s: %d sounds, C has %d.', demos{k}, size(got, 1), size(want, 1));
    fprintf('%s: all %d sounds identical, final rndindex %d, %d tics\n', demos{k}, n, d.rndindex, d.gametic);
end
disp('soundtrace OK');
end

function cleanupShim(shim)
rmpath(shim);
rmdir(shim, 's');
end
