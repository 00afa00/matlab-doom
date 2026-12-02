function wd_doortest(outDir)
%WD_DOORTEST  Behaviour tests for doors, lifts, keys, switches and walk lines.
%   Writes before/after PNG frames to OUTDIR and prints a map feature report.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if nargin < 1, outDir = pwd; end
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
wad = fullfile(here, '..', '..', 'wad', 'freedoom1.wad');
maps = allMaps();

%% --- Door: blocked, opens, passable, closes again ---
L = wd_loadwad(wad, 'E1M1');
W = wd_newworld();
[ln, p] = closedDoor(L, 1, [L.startX L.startY]);
assert(~isempty(ln), 'no closed door found on E1M1');
sec = L.lnSecB(ln);
closedCeil = L.secCeil(sec);
imwrite(wd_render(L, p, 320, 200), L.palette, fullfile(outDir, 'door_closed.png'));

q = walk(L, p, 30);
assert(sideOf(L, ln, q) > 0, 'walked through a closed door');
fprintf('door: line %d, sector %d: closed door blocked the player\n', ln, sec);

[L, W] = wd_specials('use', L, W, p);
assert(numel(W.movers) == 1 && W.movers(1).sec == sec, 'use did not start the door');
top = W.movers(1).steps(1, 1);
n = 0;
while L.secCeil(sec) < top && n < 700
    [L, W] = wd_specials('tick', L, W, p, 1/35); n = n + 1;
end
assert(L.secCeil(sec) == top, 'door did not reach the top');
fprintf('door: opened to %g in %.2f s\n', top, n / 35);
imwrite(wd_render(L, p, 320, 200), L.palette, fullfile(outDir, 'door_open.png'));

% Walk through while it is open.
q = p; passed = false;
for i = 1:45
    old = [q.x q.y];
    q = wd_move(L, q, struct('fwd', 1, 'strafe', 0, 'turn', 0, 'run', 0), 1/30);
    [L, W] = wd_specials('cross', L, W, q, old);
    [L, W] = wd_specials('tick', L, W, q, 1/30);
    passed = passed || sideOf(L, ln, q) < 0;
end
assert(passed, 'could not walk through the open door');
inDoor = wd_sector(L, q.x, q.y) == sec;
disp('door: walked through it');

% Wait for it to shut, standing clear of the doorway.
if inDoor, q = walk(L, q, 30); end
for i = 1:ceil(12 * 35)
    [L, W] = wd_specials('tick', L, W, q, 1/35);
end
assert(isempty(W.movers), 'door mover never finished');
assert(L.secCeil(sec) == closedCeil, 'door did not close (ceil %g)', L.secCeil(sec));
disp('door: closed itself behind the player');

%% --- Pressing a door that waits open shuts it straight away ---
L = wd_loadwad(wad, 'E1M1');
W = wd_newworld();
[ln, p] = closedDoor(L, 1, [L.startX L.startY]);
sec = L.lnSecB(ln);
[L, W] = wd_specials('use', L, W, p);
top = W.movers(1).steps(1, 1);
while L.secCeil(sec) < top
    [L, W] = wd_specials('tick', L, W, p, 1/35);
end
[L, W] = wd_specials('tick', L, W, p, 1/35);        % now in its pause
assert(W.movers(1).timer > 0, 'door is not pausing');
p2 = p; p2.x = p.x + cos(p.ang + pi) * 60; p2.y = p.y + sin(p.ang + pi) * 60;   % clear of it
[L, W] = wd_specials('use', L, W, p);
for k = 1:35
    [L, W] = wd_specials('tick', L, W, p2, 1/35);
end
assert(L.secCeil(sec) < top, 'pressing during the pause did not close the door');
disp('door: pressing it during the pause closes it');

%% --- Monsters: open plain doors, never close them, ignore locked ones ---
L = wd_loadwad(wad, 'E1M1');
W = wd_newworld();
[ln, p] = closedDoor(L, 1, [L.startX L.startY]);
sec = L.lnSecB(ln);
[L, W] = wd_specials('monsteruse', L, W, [], ln);
assert(numel(W.movers) == 1, 'monster did not open the door');
for k = 1:10
    [L, W] = wd_specials('tick', L, W, p, 1/35);
    [L, W] = wd_specials('monsteruse', L, W, [], ln);   % keeps pushing while it rises
end
top = W.movers(1).plan(1, 1);
while L.secCeil(sec) < top
    [L, W] = wd_specials('tick', L, W, p, 1/35);
    [L, W] = wd_specials('monsteruse', L, W, [], ln);
    assert(~isempty(W.movers), 'door stopped before it opened');
end
disp('monster: pushing a rising door does not close it');

opened = false;
for m = 1:numel(maps)
    M = wd_loadwad(wad, maps{m});
    locked = find(ismember(M.lnSpecial, [26 27 28 32 33 34]), 1);
    if isempty(locked), continue; end
    sp = M.lnSpecial(locked);
    W = wd_newworld();
    [M, W] = wd_specials('monsteruse', M, W, [], locked);
    assert(isempty(W.movers) && M.lnSpecial(locked) == sp, 'monster opened a locked door');
    opened = true;
    break;
end
assert(opened, 'no locked door to test');
disp('monster: cannot open a locked door');

%% --- A one-shot switch is not used up when it could do nothing ---
done = false;
for m = 1:numel(maps)
    M = wd_loadwad(wad, maps{m});
    c = find(ismember(M.lnSpecial, [23 102 18]) & M.lnTag > 0, 1);
    if isempty(c) || ~any(M.secTag == M.lnTag(c)), continue; end
    sp = M.lnSpecial(c);
    W = wd_newworld();
    away = struct('x', M.startX, 'y', M.startY, 'ang', 0, 'z', 0);
    [M, W] = wd_specials('activate', M, W, away, c);    % sector now busy
    assert(M.lnSpecial(c) == 0, 'switch should be used up after working');
    M.lnSpecial(c) = sp;
    [M, W] = wd_specials('activate', M, W, away, c);    % pressed again while busy
    assert(M.lnSpecial(c) == sp, 'switch was used up without doing anything');
    done = true;
    break;
end
assert(done, 'no one-shot switch to test');
disp('switch: a press that does nothing leaves it usable');

%% --- Door must reopen rather than crush a player standing under it ---
L = wd_loadwad(wad, 'E1M1');
W = wd_newworld();
[ln, p] = closedDoor(L, 1, [L.startX L.startY]);
sec = L.lnSecB(ln);
floorH = L.secFloor(sec);
[L, W] = wd_specials('use', L, W, p);
under = insideSector(L, sec, p);
doorTop = W.movers(1).steps(1, 1);
while L.secCeil(sec) < doorTop
    [L, W] = wd_specials('tick', L, W, under, 1/35);
end
minGap = inf; closingSeen = false;
for i = 1:ceil(15 * 35)
    [L, W] = wd_specials('tick', L, W, under, 1/35);
    minGap = min(minGap, L.secCeil(sec) - floorH);
    closingSeen = closingSeen || L.secCeil(sec) < doorTop;
end
fprintf('door: player underneath, tried to close %d, smallest gap %.1f\n', closingSeen, minGap);
assert(closingSeen, 'door never tried to close, so the test proved nothing');
assert(minGap >= 56, 'door crushed the player (gap %.1f)', minGap);

%% --- Locked door needs its key ---
found = false;
for m = 1:numel(maps)
    M = wd_loadwad(wad, maps{m});
    cand = find(ismember(M.lnSpecial, [26 27 28 32 33 34]) & M.lnGap <= 0);
    for c = cand'
        [ln, p] = placeAt(M, c);
        if isempty(ln), continue; end
        W = wd_newworld();
        [M2, W] = wd_specials('use', M, W, p);
        assert(isempty(W.movers), 'locked door opened without a key');
        assert(contains(W.msg, 'KEY'), 'no key message');
        need = find(strcmp({'BLUE', 'YELLOW', 'RED'}, extractBetween(W.msg, 'A ', ' KEY')));
        W.keys(need) = true;
        [~, W] = wd_specials('use', M2, W, p);
        assert(numel(W.movers) == 1, 'locked door stayed shut with the key');
        fprintf('key: %s line %d refused ("%s"), opened after key %d\n', maps{m}, c, 'locked', need);
        found = true; break;
    end
    if found, break; end
end
assert(found, 'no locked door found in any map');

% Touching a key thing picks it up and removes the sprite.
for m = 1:numel(maps)
    M = wd_loadwad(wad, maps{m});
    k = find(ismember(M.things.type, [5 6 13 38 39 40]), 1);
    if isempty(k), continue; end
    W = wd_newworld();
    before = numel(M.things.x);
    q = struct('x', M.things.x(k), 'y', M.things.y(k), 'ang', 0);
    q.z = M.secFloor(wd_sector(M, q.x, q.y)) + 41;
    [~, ~, q] = wd_combat(M, W, q, 'init');
    [M, W] = wd_combat(M, W, q, 'tick', struct('tics', 1, 'fire', false, 'slot', 0, 'moving', false));
    assert(any(W.keys) && numel(M.things.x) == before - 1, 'key pickup failed');
    fprintf('key: picked up on %s: "%s"\n', maps{m}, W.msg);
    break;
end

%% --- Lift: goes down, rider follows, comes back ---
found = false;
for m = 1:numel(maps)
    M = wd_loadwad(wad, maps{m});
    for c = find(ismember(M.lnSpecial, [62 21 123 122]))'
        secs = find(M.secTag == M.lnTag(c) & M.lnTag(c) > 0);
        if isempty(secs), continue; end
        s = secs(1);
        nb = [M.lnSecB(M.lnSecA == s); M.lnSecA(M.lnSecB == s)];
        nb(nb == 0 | nb == s) = [];
        if isempty(nb) || min(M.secFloor(nb)) >= M.secFloor(s), continue; end
        [~, sw] = placeAt(M, c);
        if isempty(sw), continue; end
        rider = insideSector(M, s, sw);
        if isempty(rider), continue; end
        startFloor = M.secFloor(s);
        bottom = min(M.secFloor(nb));
        rider.z = startFloor + 41;
        W = wd_newworld();
        [M, W] = wd_specials('use', M, W, sw);
        assert(any([W.movers.sec] == s), 'lift did not start');
        low = startFloor; t = 0; maxErr = 0;
        if m == 1 || ~exist(fullfile(outDir, 'lift_top.png'), 'file')
            imwrite(wd_render(M, rider, 320, 200), M.palette, fullfile(outDir, 'lift_top.png'));
        end
        still = struct('fwd', 0, 'strafe', 0, 'turn', 0, 'run', 0);
        lowShot = false;
        while ~isempty(W.movers) && t < 30
            [M, W] = wd_specials('tick', M, W, rider, 1/35);
            rider = wd_move(M, rider, still, 1/35);
            t = t + 1/35;
            low = min(low, M.secFloor(s));
            maxErr = max(maxErr, abs(rider.z - (M.secFloor(s) + 41)));
            if ~lowShot && M.secFloor(s) == bottom
                imwrite(wd_render(M, rider, 320, 200), M.palette, fullfile(outDir, 'lift_bottom.png'));
                lowShot = true;
            end
        end
        assert(low == bottom, 'lift stopped at %g, expected %g', low, bottom);
        assert(M.secFloor(s) == startFloor, 'lift did not return');
        assert(maxErr < 12, 'rider left the lift floor by %.1f units', maxErr);
        fprintf('lift: %s sector %d %g to %g and back in %.2f s, rider error %.1f\n', ...
            maps{m}, s, startFloor, bottom, t, maxErr);
        found = true; break;
    end
    if found, break; end
end
assert(found, 'no testable lift found');

%% --- Switch: one-shot clears, picture flips, repeatable flips back ---
checked = 0;
for m = 1:numel(maps)
    M = wd_loadwad(wad, maps{m});
    for c = find(ismember(M.lnSpecial, [29 50 103 111 112 113 21 122 61 63 42 62 114 115 116 123]))'
        segs = find(M.sgLine == c);
        tex = [M.sgUpper(segs); M.sgLower(segs); M.sgMid(segs)];
        tex = tex(tex > 0);
        if isempty(tex) || ~any(M.texSwap(tex) > 0), continue; end
        [~, p] = placeAt(M, c);
        if isempty(p), continue; end
        sp = M.lnSpecial(c);
        once = ismember(sp, [29 50 103 111 112 113 21 122]);
        W = wd_newworld();
        [M2, W] = wd_specials('use', M, W, p);
        tex2 = [M2.sgUpper(segs); M2.sgLower(segs); M2.sgMid(segs)];
        tex2 = tex2(tex2 > 0);
        if isequal(tex, tex2), continue; end
        if once
            assert(M2.lnSpecial(c) == 0, 'one-shot switch stayed live');
            assert(~isempty(tex2), 'flip lost its texture');
            checked = bitor(checked, 1);
        else
            assert(M2.lnSpecial(c) == sp, 'repeatable switch was cleared');
            for i = 1:ceil(1.2 * 35)
                [M2, W] = wd_specials('tick', M2, W, p, 1/35);
            end
            tex3 = [M2.sgUpper(segs); M2.sgLower(segs); M2.sgMid(segs)];
            assert(isequal(tex3(tex3 > 0), tex), 'repeatable switch did not flip back');
            checked = bitor(checked, 2);
        end
        if checked == 3, break; end
    end
    if checked == 3, break; end
end
assert(checked == 3, 'switch coverage incomplete: %d', checked);
disp('switch: one-shot and repeatable behave correctly');

%% --- Walk-over line fires once when crossed ---
found = false;
for m = 1:numel(maps)
    M = wd_loadwad(wad, maps{m});
    for c = find(ismember(M.lnSpecial, [2 4 10 108 109 121]))'
        if ~any(M.secTag == M.lnTag(c)) || M.lnTag(c) == 0, continue; end
        mx = M.lnX1(c) + M.lnDX(c) / 2; my = M.lnY1(c) + M.lnDY(c) / 2;
        len = sqrt(M.lnLen2(c));
        nx = M.lnDY(c) / len; ny = -M.lnDX(c) / len;
        W = wd_newworld();
        q = struct('x', mx - nx, 'y', my - ny, 'z', 41, 'ang', 0);
        [M2, W] = wd_specials('cross', M, W, q, [mx + nx, my + ny]);
        assert(~isempty(W.movers), 'crossing did not trigger');
        assert(M2.lnSpecial(c) == 0, 'walk line stayed live');
        % Not crossing must do nothing.
        W2 = wd_newworld();
        [~, W2] = wd_specials('cross', M, W2, q, [q.x - nx, q.y - ny]);
        assert(isempty(W2.movers), 'fired without crossing');
        fprintf('walk line: %s line %d special %d fired once\n', maps{m}, c, M.lnSpecial(c));
        found = true; break;
    end
    if found, break; end
end
assert(found, 'no walk-over line tested');

%% --- Feature report across every map ---
M0 = wd_loadwad(wad, 'E1M1');
supported = [find(~strcmp({M0.info.lines.trigger}, '')) - 1, M0.info.scrollSpecial];
counts = containers.Map('KeyType', 'double', 'ValueType', 'double');
mapsWith = containers.Map('KeyType', 'double', 'ValueType', 'double');
res = zeros(numel(maps), 3); total = 0; sup = 0; monsters = 0;
for m = 1:numel(maps)
    M = wd_loadwad(wad, maps{m});
    sp = M.lnSpecial(M.lnSpecial > 0);
    total = total + numel(sp);
    sup = sup + sum(ismember(sp, supported));
    u = unique(sp(~ismember(sp, supported)))';
    for v = u
        c0 = 0; mw = 0;
        if isKey(counts, v), c0 = counts(v); mw = mapsWith(v); end
        counts(v) = c0 + sum(sp == v);
        mapsWith(v) = mw + 1;
    end
    res(m, :) = [reachable(M, false), reachable(M, true), M.nSectors];
    monsters = monsters + sum(ismember(M.things.type, [3004 9 3001 3002 58 3006 3005 3003 16 7 65 64 66 67 68 69 71 84]));
end
fprintf('\nreachable sectors, doors shut vs doors and lifts usable:\n');
fprintf('  E1M1: %d -> %d of %d\n', res(1, 1), res(1, 2), res(1, 3));
fprintf('  all maps: %.0f%% -> %.0f%%\n', 100 * sum(res(:, 1)) / sum(res(:, 3)), 100 * sum(res(:, 2)) / sum(res(:, 3)));
fprintf('line specials handled: %d of %d (%.0f%%)\n', sup, total, 100 * sup / total);
fprintf('monsters placed across maps at medium skill: %d\n', monsters);
ks = cell2mat(keys(counts)); vs = cell2mat(values(counts));
[~, o] = sort(vs, 'descend');
fprintf('most common unhandled specials (special: lines, maps):\n');
for i = o(1:min(14, end))
    fprintf('  %3d: %4d lines, %2d maps\n', ks(i), vs(i), mapsWith(ks(i)));
end
disp('doortest OK');
end

%% ===================== helpers =====================
function maps = allMaps()
maps = {};
for e = 1:4
    for m = 1:9
        maps{end + 1} = sprintf('E%dM%d', e, m); %#ok<AGROW>
    end
end
end

function [ln, p] = closedDoor(L, special, from)
%CLOSEDDOOR  Nearest shut door of a given special with room in front of it.
c = find(L.lnSpecial == special & L.lnGap <= 0);
mx = L.lnX1(c) + L.lnDX(c) / 2; my = L.lnY1(c) + L.lnDY(c) / 2;
[~, o] = sort(hypot(mx - from(1), my - from(2)));
ln = []; p = [];
for k = c(o)'
    [ln, p] = placeAt(L, k);
    if ~isempty(ln), return; end
end
end

function [ln, p] = placeAt(L, c)
%PLACEAT  Stand 40 units in front of line C, facing it, if that spot is valid.
ln = []; p = [];
len = sqrt(L.lnLen2(c));
mx = L.lnX1(c) + L.lnDX(c) / 2; my = L.lnY1(c) + L.lnDY(c) / 2;
nx = L.lnDY(c) / len; ny = -L.lnDX(c) / len;       % right side is the front
x = mx + 40 * nx; y = my + 40 * ny;
s = wd_sector(L, x, y);
if s ~= L.lnSecA(c), return; end
if L.secCeil(s) - L.secFloor(s) < 56, return; end
ln = c;
p = struct('x', x, 'y', y, 'z', L.secFloor(s) + 41, 'ang', atan2(-ny, -nx));
end

function d = sideOf(L, ln, p)
d = (p.x - L.lnX1(ln)) * L.lnDY(ln) - (p.y - L.lnY1(ln)) * L.lnDX(ln);
end

function q = walk(L, p, frames)
q = p;
in = struct('fwd', 1, 'strafe', 0, 'turn', 0, 'run', 0);
for i = 1:frames
    q = wd_move(L, q, in, 1/30);
end
end

function q = insideSector(L, s, template)
%INSIDESECTOR  A point inside sector S: tries the centres of its bordering lines,
%   nudged sideways, until the BSP confirms it.
q = [];
idx = find(L.lnSecA == s | L.lnSecB == s);
xs = L.lnX1(idx) + L.lnDX(idx) / 2;
ys = L.lnY1(idx) + L.lnDY(idx) / 2;
cx = mean(xs); cy = mean(ys);
if wd_sector(L, cx, cy) ~= s
    found = false;
    for k = 1:numel(idx)
        len = sqrt(L.lnLen2(idx(k)));
        for sgn = [1 -1]
            tx = xs(k) + sgn * 8 * L.lnDY(idx(k)) / len;
            ty = ys(k) - sgn * 8 * L.lnDX(idx(k)) / len;
            if wd_sector(L, tx, ty) == s
                cx = tx; cy = ty; found = true; break;
            end
        end
        if found, break; end
    end
    if ~found, return; end
end
q = template;
q.x = cx; q.y = cy; q.z = L.secFloor(s) + 41;
end

function n = reachable(L, usable)
%REACHABLE  Sectors walkable from the start. With USABLE, doors count as open and
%   lifts as lowered, for every door or lift line in the rule table.
f = L.secFloor; c = L.secCeil;
liftSec = [];
if usable
    actions = {L.info.lines(L.lnSpecial + 1).action}';
    for k = find(startsWith(actions, 'door_') & ~strcmp(actions, 'door_close'))'
        if strcmp(L.info.lines(L.lnSpecial(k) + 1).trigger, 'door')
            ss = L.lnSecB(k);
        else
            ss = find(L.secTag == L.lnTag(k) & L.lnTag(k) > 0);
        end
        ss = ss(ss > 0);
        c(ss) = max(c(ss), f(ss) + 72);
    end
    for k = find(strcmp(actions, 'lift'))'
        if L.lnTag(k) > 0, liftSec = [liftSec; find(L.secTag == L.lnTag(k))]; end %#ok<AGROW>
    end
end
a = L.lnSecA; b = L.lnSecB;
keep = b > 0 & ~L.lnBlock;
a = a(keep); b = b(keep);
seen = false(L.nSectors, 1);
s0 = wd_sector(L, L.startX, L.startY);
seen(s0) = true; q = s0;
while ~isempty(q)
    u = q(end); q(end) = [];
    for v = unique([b(a == u); a(b == u)])'
        if seen(v), continue; end
        climb = f(v) - f(u) <= 24 || any(liftSec == v) || any(liftSec == u);
        if climb && min(c(v), c(u)) - max(f(v), f(u)) >= 56
            seen(v) = true; q(end + 1) = v; %#ok<AGROW>
        end
    end
end
n = sum(seen);
end
