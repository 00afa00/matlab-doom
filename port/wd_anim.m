function L = wd_anim(cmd, L, arg)
%WD_ANIM  What changes by itself: animated pictures, sector lights, scrolling walls.
%   L = wd_anim('init', L)            sets up the lights, called by wd_loadwad
%   L = wd_anim('tick', L, tics)      advances everything by this many game tics
%   L = wd_anim('strobe', L, sectors) makes these sectors start blinking slowly
%
%   Pictures do not change in the level tables. L.texFrame and L.flatFrame say which
%   picture is showing in place of each one, and the renderer looks through them.
%   Lights use their own random numbers, so they cannot change how the game plays.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

switch cmd
    case 'init'
        L = setUp(L);
    case 'tick'
        L = advance(L, arg);
    case 'strobe'
        for s = arg(:)'
            L = addLight(L, s, 2, 35, false);
        end
    otherwise
        error('wd_anim:cmd', 'Unknown command %s.', cmd);
end
end

%% ======================= setting up =======================
function L = setUp(L)
L.animTic = 0;
L.lights = struct('sec', zeros(0, 1), 'kind', zeros(0, 1), 'low', zeros(0, 1), ...
    'high', zeros(0, 1), 'dark', zeros(0, 1), 'count', zeros(0, 1), 'dir', zeros(0, 1), ...
    'seed', 12345);
table = L.info.sectorLights;
for s = find(ismember(L.secSpecial, table(:, 1)))'
    row = table(table(:, 1) == L.secSpecial(s), :);
    L = addLight(L, s, row(2), row(3), row(4) == 1);
end
end

function L = addLight(L, s, kind, dark, inSync)
A = L.lights;
now = L.secLight(s);
low = min([now; neighbourLights(L, s)]);
high = now;
count = 1;
dir = 0;
switch kind
    case 1                                  % random blink
        [count, A] = randomTime(A, 64);
    case 2                                  % strobe
        if low == high, low = 0; end
        if ~inSync, [count, A] = randomTime(A, 7); end
    case 3                                  % glow
        dir = -1;
    case 4                                  % fire flicker
        low = low + 16;
        count = 4;
end
A.sec(end + 1, 1) = s;
A.kind(end + 1, 1) = kind;
A.low(end + 1, 1) = low;
A.high(end + 1, 1) = high;
A.dark(end + 1, 1) = dark;
A.count(end + 1, 1) = count;
A.dir(end + 1, 1) = dir;
L.lights = A;
end

function v = neighbourLights(L, s)
others = unique([L.lnSecB(L.lnSecA == s); L.lnSecA(L.lnSecB == s)]);
others(others == 0 | others == s) = [];
v = L.secLight(others);
end

%% ======================= every tic =======================
function L = advance(L, tics)
if tics <= 0, return; end
before = floor(L.animTic / L.info.animTics);
L.animTic = L.animTic + tics;
step = floor(L.animTic / L.info.animTics);
if step ~= before
    for k = 1:numel(L.texAnim)
        L.texFrame = showFrame(L.texFrame, L.texAnim{k}, step);
    end
    for k = 1:numel(L.flatAnim)
        L.flatFrame = showFrame(L.flatFrame, L.flatAnim{k}, step);
    end
end
L.sgU0(L.scrollSegs) = L.sgU0(L.scrollSegs) + tics;
if ~isempty(L.lights.sec)
    for t = 1:tics
        L = stepLights(L);
    end
end
end

function frame = showFrame(frame, seq, step)
n = numel(seq);
frame(seq) = seq(mod(step + (0:n - 1), n) + 1);
end

function L = stepLights(L)
A = L.lights;

% Glows move every tic and turn around at either end.
g = find(A.kind == 3);
if ~isempty(g)
    v = L.secLight(A.sec(g)) + 8 * A.dir(g);
    turnUp = A.dir(g) < 0 & v <= A.low(g);
    turnDown = A.dir(g) > 0 & v >= A.high(g);
    v(turnUp) = v(turnUp) + 8;
    v(turnDown) = v(turnDown) - 8;
    A.dir(g(turnUp)) = 1;
    A.dir(g(turnDown)) = -1;
    L.secLight(A.sec(g)) = v;
end

% The others wait, then change.
timed = A.kind ~= 3;
A.count(timed) = A.count(timed) - 1;
for k = find(timed & A.count <= 0)'
    s = A.sec(k);
    switch A.kind(k)
        case 1
            if L.secLight(s) == A.high(k)
                L.secLight(s) = A.low(k);
                [wait, A] = randomTime(A, 7);
                A.count(k) = wait;
            else
                L.secLight(s) = A.high(k);
                [wait, A] = randomTime(A, 64);
                A.count(k) = wait;
            end
        case 2
            if L.secLight(s) == A.low(k)
                L.secLight(s) = A.high(k);
                A.count(k) = 5;
            else
                L.secLight(s) = A.low(k);
                A.count(k) = A.dark(k);
            end
        case 4
            [r, A] = nextRandom(A);
            L.secLight(s) = max(A.low(k), A.high(k) - bitand(r, 3) * 16);
            A.count(k) = 4;
    end
end
L.lights = A;
end

function [count, A] = randomTime(A, mask)
[r, A] = nextRandom(A);
count = bitand(r, mask) + 1;
end

function [r, A] = nextRandom(A)
A.seed = mod(A.seed * 16807, 2147483647);
r = mod(floor(A.seed / 256), 256);
end
