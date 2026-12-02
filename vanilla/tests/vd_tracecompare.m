function result = vd_tracecompare(wadPath, demoName, traceFile, maxTics)
%VD_TRACECOMPARE  Play a demo and compare every tic with the trace of the C source.
%   Stops at the first difference and says which tic and which value. See
%   tools/reftrace/build.sh for how the trace is made.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if nargin < 4, maxTics = inf; end
d = G_NewState(wadPath);
ref = readTrace(traceFile);
names = {'gametic', 'gamestate', 'leveltime', 'prndindex', 'x', 'y', 'z', 'angle', 'momx', 'momy', ...
    'health', 'armor', 'weapon', 'ammo1', 'ammo2', 'ammo3', 'ammo4', 'thinkers', 'things', 'sum'};
G_DoPlayDemo(d, demoName);
started = tic;
n = 0;
result = struct('ok', true, 'tics', 0, 'firstBadTic', -1, 'field', '', 'ours', [], 'theirs', [], 'seconds', 0);
while ~d.demofinished && n < min(numel(ref), maxTics)
    G_Ticker(d);
    if d.demofinished, break; end
    n = n + 1;
    theirs = ref{n};
    ours = stateLine(d);
    if numel(ours) ~= numel(theirs) || any(ours ~= theirs)
        result.ok = false;
        result.firstBadTic = n - 1;
        k = find(ours(1:min(end, numel(theirs))) ~= theirs(1:min(numel(ours), end)), 1);
        if isempty(k), k = min(numel(ours), numel(theirs)) + 1; end
        result.field = names{min(k, numel(names))};
        result.ours = ours;
        result.theirs = theirs;
        break;
    end
    d.gametic = d.gametic + 1;
end
result.tics = n;
result.seconds = toc(started);
if result.ok && d.demofinished && n ~= numel(ref)
    result.ok = false;
    result.field = 'length';
    result.ours = n;
    result.theirs = numel(ref);
end
result.state = d;
end

function ref = readTrace(file)
text = fileread(file);
lines = strsplit(strtrim(text), newline);
ref = cell(numel(lines), 1);
for k = 1:numel(lines)
    ref{k} = sscanf(lines{k}, '%f')';
end
end

function v = stateLine(d)
if d.gamestate ~= d.E.GS_LEVEL || d.pl_mo(1) == 0
    v = [d.gametic, d.gamestate, d.leveltime, d.prndindex];
    return;
end
p = 1;
mo = d.pl_mo(p);
thinkers = 0;
things = 0;
sum32 = 0;
t = d.th_next(1);
while t ~= 1
    thinkers = thinkers + 1;
    if d.th_func(t) == 1
        things = things + 1;
        sum32 = hash(sum32, d.mo_x(t));
        sum32 = hash(sum32, d.mo_y(t));
        sum32 = hash(sum32, d.mo_z(t));
        sum32 = hash(sum32, d.mo_state(t));
        sum32 = hash(sum32, d.mo_tics(t));
        sum32 = hash(sum32, d.mo_health(t));
    end
    t = d.th_next(t);
end
v = [d.gametic, d.gamestate, d.leveltime, d.prndindex, d.mo_x(mo), d.mo_y(mo), d.mo_z(mo), ...
    d.mo_angle(mo), d.mo_momx(mo), d.mo_momy(mo), d.pl_health(p), d.pl_armorpoints(p), ...
    d.pl_readyweapon(p), d.pl_ammo(p, :), thinkers, things, sum32];
end

function s = hash(s, v)
s = mod(s * 31 + mod(v, 4294967296), 4294967296);
end
