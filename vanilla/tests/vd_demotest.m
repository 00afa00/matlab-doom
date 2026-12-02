function results = vd_demotest(demos, wadPath, traceDir)
%VD_DEMOTEST  Play Doom's demos and compare every tic with the C source's trace.
%   vd_demotest                      all three demos of the shareware WAD
%   vd_demotest({'demo1'}, wad, dir) chosen demos, a WAD and a folder of traces
%   See tools/reftrace/build.sh for how the traces are made.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
root = fileparts(here);
addpath(root);
vd_path();
ref = fullfile(fileparts(root), '..', 'matlab-doom-ref');
if nargin < 1, demos = {'demo1', 'demo2', 'demo3'}; end
if nargin < 2, wadPath = fullfile(ref, 'wad', 'doom1.wad'); end
if nargin < 3, traceDir = fullfile(ref, 'trace'); end

allOk = true;
results = cell(size(demos));
for k = 1:numel(demos)
    r = vd_tracecompare(wadPath, upper(demos{k}), fullfile(traceDir, [demos{k} '.txt']));
    results{k} = r;
    if r.ok
        fprintf('%s: all %d tics identical, %.1f tics per second\n', demos{k}, r.tics, r.tics / r.seconds);
    else
        allOk = false;
        fprintf('%s: first difference at tic %d, in %s\n', demos{k}, r.firstBadTic, r.field);
        fprintf('  ours   %s\n', mat2str(r.ours));
        fprintf('  theirs %s\n', mat2str(r.theirs));
    end
end
assert(allOk, 'vd_demotest:desync', 'A demo did not play the same as the C source.');
disp('demotest OK');
end
