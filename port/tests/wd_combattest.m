function wd_combattest(outDir)
%WD_COMBATTEST  Behaviour tests for weapons, pickups, monsters and damage.
%   Each test places the player and one monster in a clear spot of a real map,
%   runs the real game tics and checks what happened. PNG frames go to OUTDIR.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if nargin < 1, outDir = pwd; end
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
wad = fullfile(here, '..', '..', 'wad', 'freedoom1.wad');
rng(11, 'twister');

%% --- Table sanity on the real data ---
L = wd_loadwad(wad, 'E1M1', {'POSS','SPOS','TROO','SARG','SKUL','HEAD','BOSS','BAR1','MEDI','ARM1'});
I = L.info;
T = L.things;
fprintf('E1M1: %d things, %d monsters, %d items, %d barrels; atlas %.1f MB\n', numel(T.x), ...
    sum(T.mon > 0 & T.type ~= I.barrelType), sum(T.item > 0), sum(T.type == I.barrelType), numel(L.atlas) / 1e6);
assert(sum(T.mon > 0) > 0 && sum(T.item > 0) > 0, 'map has no monsters or items');
for w = 1:numel(I.weap)
    wp = I.weap(w);
    for c = unique([wp.ready wp.fire])
        assert(isKey(L.pics, sprintf('%s%c0', wp.gun, c)), 'missing weapon frame %s%c0', wp.gun, c);
    end
    for c = wp.flashF
        assert(isKey(L.pics, sprintf('%s%c0', wp.flash, c)), 'missing flash frame %s%c0', wp.flash, c);
    end
end
disp('data: every weapon frame exists in the WAD');

imp = I.mon(I.monTypes == 3001);
sid = L.sprId(imp.spr);
for c = [imp.walk imp.melee imp.painF imp.death]
    fr = c - 'A' + 1;
    assert(all(L.sprTex(sid, fr, :) > 0), 'imp frame %c lacks a rotation', c);
end
assert(any(L.sprFlip(sid, 1, :)), 'expected mirrored imp rotations');
disp('data: imp has all frames in all eight rotations');

%% --- Pickups ---
[L, W, p] = fresh(wad);
[L, q] = placeItem(L, p, 2007);
ammo0 = p.ammo(1);
[L, W, p] = run(L, W, p, 2, false, 0);
assert(p.ammo(1) == ammo0 + 10, 'clip gave %d', p.ammo(1) - ammo0);
assert(numel(L.things.x) == q - 1, 'clip stayed on the floor');
fprintf('pickup: "%s"\n', W.msg);

[L, W, p] = fresh(wad);
L = placeItem(L, p, 2001);
[L, W, p] = run(L, W, p, 2, false, 0);
assert(p.owned(4) && p.ammo(2) == 8, 'shotgun pickup failed');
[L, W, p] = run(L, W, p, 60, false, 0);
assert(p.w == 4 && p.wState == 1, 'did not switch to the new weapon');
disp('pickup: shotgun owned, gives shells, gets equipped');

% Full health leaves a medikit where it is; a wounded player takes it.
[L, W, p] = fresh(wad);
[L, q] = placeItem(L, p, 2012);
[L, W, p] = run(L, W, p, 2, false, 0);
assert(numel(L.things.x) == q && p.hp == 100, 'medikit consumed at full health');
p.hp = 50;
[L, W, p] = run(L, W, p, 2, false, 0);
assert(p.hp == 75 && numel(L.things.x) == q - 1, 'medikit did not heal');
disp('pickup: medikit refused at full health, heals when hurt');

%% --- Armor absorbs its share ---
[L, W, p] = fresh(wad);
L = placeItem(L, p, 2018);
[L, W, p] = run(L, W, p, 2, false, 0);
assert(p.armor == 100 && p.armorClass == 1, 'armor pickup failed');

%% --- Pistol: uses ammo, hurts and kills, leaves a corpse and a drop ---
[L, W, p] = fresh(wad);
[L, m] = placeMonster(L, p, 3004, 200, false);
L.things.ambush(m) = true;
ammo0 = p.ammo(1);
hp0 = L.things.hp(m);
[L, W, p, hit] = fireUntilHit(L, W, p, m);
assert(hit, 'pistol never hit a zombie straight ahead');
assert(p.ammo(1) < ammo0, 'pistol used no ammo');
fprintf('pistol: zombie hp %d -> %d using %d bullets\n', hp0, L.things.hp(m), ammo0 - p.ammo(1));
for k = 1:400
    if L.things.hp(m) <= 0, break; end
    [L, W, p] = run(L, W, p, 1, true, 0);
end
assert(L.things.hp(m) <= 0, 'zombie survived');
assert(~L.things.solid(m), 'corpse still blocks');
[L, W, p] = run(L, W, p, 60, false, 0);
assert(L.things.st(m) == 7, 'death animation did not finish');
last = L.info.mon(L.things.mon(m)).death(end) - 'A' + 1;
assert(L.things.fr(m) == last, 'corpse shows the wrong frame');
assert(p.kills == 1, 'kill not counted');
assert(any(L.things.type == 2007 & L.things.x == L.things.x(m)), 'zombie dropped no clip');
disp('pistol: zombie died, became a non-solid corpse, dropped a clip, kill counted');

%% --- A wall stops bullets ---
[L, W, p] = fresh(wad);
[L, m, wallOk, p] = monsterBehindWall(L, p, 3004);
assert(wallOk, 'could not find a wall to test behind');
hp0 = L.things.hp(m);
L.things.st(m) = 0;         % frozen so only the shot matters
[L, W, p] = run(L, W, p, 200, true, 0);
assert(L.things.hp(m) == hp0, 'bullets passed through a wall');
disp('walls: bullets do not pass through');

%% --- Every weapon works ---
wNames = {'fist', 'chainsaw', 'pistol', 'shotgun', 'chaingun', 'rocket', 'plasma', 'BFG'};
for w = 1:8
    [L, W, p] = fresh(wad);
    p.owned(:) = true; p.ammo = [200 50 50 300];
    p.w = w; p.wFrame = I.weap(w).ready(1);
    if w <= 2, dist = 56; else, dist = 300; end
    [L, m] = placeMonster(L, p, 3003, dist, false);     % baron: tough target
    L.things.st(m) = 0;
    hp0 = L.things.hp(m);
    a0 = p.ammo;
    [L, W, p] = run(L, W, p, 200, true, 0);
    used = sum(a0 - p.ammo);
    dealt = hp0 - L.things.hp(m);
    fprintf('weapon %-8s dealt %4d, ammo used %3d\n', wNames{w}, dealt, used);
    assert(dealt > 0, '%s did no damage', wNames{w});
    if w >= 3, assert(used > 0, '%s used no ammo', wNames{w}); end
end

%% --- Rocket splash reaches the player when fired point blank ---
[L, W, p] = fresh(wad);
p.owned(:) = true; p.ammo = [200 50 50 300];
p.w = 6; p.wFrame = 'A'; p.hp = 100;
[L, m] = placeMonster(L, p, 3003, 60, false);
L.things.st(m) = 0;
[L, W, p] = run(L, W, p, 40, true, 0);
assert(p.hp < 100, 'rocket splash spared the player');
fprintf('rocket: point-blank splash, player hp %d\n', p.hp);

%% --- Weapon switching ---
[L, W, p] = fresh(wad);
p.owned(4) = true; p.ammo(2) = 10;
[L, W, p] = run(L, W, p, 1, false, 3);
assert(p.wState == 3, 'slot key did not lower the weapon');
[L, W, p] = run(L, W, p, 60, false, 0);
assert(p.w == 4 && p.wState == 1 && p.sy == 32, 'switch did not finish');
[L, W, p] = run(L, W, p, 1, false, 7);
assert(p.w == 4 && p.wState == 1, 'switched to a weapon not owned');
disp('weapons: switching works and ignores unowned slots');

% Out of ammo falls back to another weapon.
[L, W, p] = fresh(wad);
p.ammo(1) = 0;
[L, W, p] = run(L, W, p, 80, true, 0);
assert(p.w == 1, 'empty pistol did not switch to the fist');
disp('weapons: empty gun switches automatically');

%% --- Monster AI: wakes on sight, walks, attacks ---
[L, W, p] = fresh(wad);
[L, m] = placeMonster(L, p, 3001, 300, true);
L.things.reaction(m) = 0;
x0 = L.things.x(m); y0 = L.things.y(m);
startD = hypot(x0 - p.x, y0 - p.y);
woke = false; hurt = false; minD = startD; missiles = 0;
for k = 1:700
    [L, W, p] = run(L, W, p, 1, false, 0);
    woke = woke || L.things.st(m) >= 2;
    missiles = max(missiles, sum(L.missiles.st == 1));
    minD = min(minD, hypot(L.things.x(m) - p.x, L.things.y(m) - p.y));
    if p.hp < 100, hurt = true; end
    if hurt && minD < startD - 16, break; end
end
assert(woke, 'imp never noticed the player in front of it');
assert(minD < startD - 16, 'imp did not approach');
assert(hurt, 'imp never hurt the player');
fprintf('imp: woke, closed from %.0f to %.0f units, fireballs seen %d, player hp %d\n', startD, minD, missiles, p.hp);

% Facing away and in silence it stays asleep; a gunshot wakes it.
[L, W, p] = fresh(wad);
[L, m] = placeMonster(L, p, 3001, 300, false);
[L, W, p] = run(L, W, p, 100, false, 0);
assert(L.things.st(m) == 1, 'imp woke though it faces away in silence');
p.ang = p.ang + pi;         % aim away so the shot does not hit it
[L, W, p] = run(L, W, p, 30, true, 0);
assert(L.things.st(m) ~= 1 || L.things.heard(m), 'gunshot did not wake the imp');
for k = 1:30
    [L, W, p] = run(L, W, p, 1, false, 0);
    if L.things.st(m) ~= 1, break; end
end
assert(L.things.st(m) ~= 1, 'imp heard but stayed asleep');
disp('imp: stays asleep facing away, gunfire wakes it');

% Melee: a demon only bites.
[L, W, p] = fresh(wad);
[L, m] = placeMonster(L, p, 3002, 70, true);
L.things.reaction(m) = 0;
for k = 1:300
    [L, W, p] = run(L, W, p, 1, false, 0);
    if p.hp < 100, break; end
end
assert(p.hp < 100, 'demon never bit');
assert(isempty(L.missiles.x) || ~any(L.missiles.st == 1), 'demon threw something');
fprintf('demon: bit the player, hp %d\n', p.hp);

% Zombie: hitscan damage.
[L, W, p] = fresh(wad);
[L, m] = placeMonster(L, p, 3004, 200, true);
L.things.reaction(m) = 0;
for k = 1:1200
    [L, W, p] = run(L, W, p, 1, false, 0);
    if p.hp < 100, break; end
end
assert(p.hp < 100, 'zombie never hit the player');
fprintf('zombie: shot the player, hp %d\n', p.hp);

% Armor takes a third of the damage.
[L, W, p] = fresh(wad);
p.armor = 100; p.armorClass = 1;
[L, m] = placeMonster(L, p, 3002, 70, true);
L.things.reaction(m) = 0;
for k = 1:300
    [L, W, p] = run(L, W, p, 1, false, 0);
    if p.hp < 100, break; end
end
assert(p.armor < 100, 'armor absorbed nothing');
taken = 100 - p.hp; absorbed = 100 - p.armor;
assert(absorbed == floor((taken + absorbed) / 3), 'armor share wrong: %d of %d', absorbed, taken + absorbed);
fprintf('armor: absorbed %d of %d damage\n', absorbed, taken + absorbed);

% Death: the player stops and monsters go back to idle.
[L, W, p] = fresh(wad);
p.hp = 5;
[L, m] = placeMonster(L, p, 3002, 70, true);
L.things.reaction(m) = 0;
for k = 1:400
    [L, W, p] = run(L, W, p, 1, false, 0);
    if p.dead, break; end
end
assert(p.dead && p.hp == 0, 'player did not die');
[L, W, p] = run(L, W, p, 80, false, 0);
assert(L.things.st(m) == 1, 'monster kept attacking a dead player');
disp('death: player dies, monster stops');

%% --- Barrel: blows up and hurts neighbours ---
[L, W, p] = fresh(wad);
[L, b] = placeMonster(L, p, I.barrelType, 200, false);
[L, m] = placeNear(L, b, 3004, 40);
L.things.st(m) = 0;
hp0 = L.things.hp(m);
for k = 1:300
    [L, W, p] = run(L, W, p, 1, true, 0);
    if ~any(L.things.type == I.barrelType & L.things.x == L.things.x(b)), break; end
end
assert(L.things.hp(m) < hp0, 'barrel explosion spared its neighbour');
disp('barrel: exploded and hurt the zombie next to it');

%% --- A monster chasing the player opens a plain door ---
[L, W, p] = fresh(wad);
c = find(L.lnSpecial == 1 & L.lnGap <= 0);
opened = false;
for k = c'
    len = sqrt(L.lnLen2(k));
    mx = L.lnX1(k) + L.lnDX(k) / 2; my = L.lnY1(k) + L.lnDY(k) / 2;
    nx = L.lnDY(k) / len; ny = -L.lnDX(k) / len;
    fx = mx + 30 * nx; fy = my + 30 * ny;
    if wd_sector(L, fx, fy) ~= L.lnSecA(k), continue; end
    bx = mx - 120 * nx; by = my - 120 * ny;
    if L.secCeil(wd_sector(L, bx, by)) - L.secFloor(wd_sector(L, bx, by)) < 56, continue; end
    La = L; Wa = W; pa = p;
    pa.x = bx; pa.y = by; pa.z = La.secFloor(wd_sector(La, bx, by)) + 41;
    [La, m] = addThing(La, 3004, fx, fy);
    La.things.st(m) = 2; La.things.tic(m) = 1; La.things.reaction(m) = 200;
    La.things.dir(m) = mod(round(atan2(-ny, -nx) / (pi / 4)), 8);
    door = La.lnSecB(k);
    ceil0 = La.secCeil(door);
    for tick = 1:250
        [La, Wa, pa] = run(La, Wa, pa, 1, false, 0);
        [La, Wa] = wd_specials('tick', La, Wa, pa, 1/35);
        if La.secCeil(door) > ceil0, opened = true; break; end
    end
    if opened
        % The monster keeps pushing: the door must still rise all the way.
        for tick = 1:70
            [La, Wa, pa] = run(La, Wa, pa, 1, false, 0);
            [La, Wa] = wd_specials('tick', La, Wa, pa, 1/35);
        end
        assert(La.secCeil(door) - La.secFloor(door) >= 56, 'door shut on the monster pushing it');
        break;
    end
end
assert(opened, 'no monster opened a door');
disp('monster: opened a door and it stayed open while it pushed');

%% --- Monsters use teleporters, but not into an occupied spot ---
[M, ln, m1, walker] = monsterAtTeleporter(wad);
assert(~isempty(ln), 'no monster teleporter worked');
dest = wd_teledest(M, M.lnTag(ln));
[M2, m2] = addThing(M, 3001, dest(1), dest(2));
M2.things.st(m2) = 0;
Wb = wd_newworld();
x0 = M2.things.x(m1);
[M2, Wb, walker] = run(M2, Wb, walker, 2, false, 0);
assert(M2.things.x(m1) ~= dest(1) || M2.things.y(m1) ~= dest(2), 'monster teleported onto another');
assert(M2.lnSpecial(ln) > 0, 'refused teleport used up the line');
disp('monster: refuses to teleport into an occupied spot');

%% --- Lost soul charges and hurts ---
[L, W, p] = fresh(wad);
[L, m] = placeMonster(L, p, 3006, 200, true);
L.things.reaction(m) = 0;
sawCharge = false;
for k = 1:900
    [L, W, p] = run(L, W, p, 1, false, 0);
    sawCharge = sawCharge || L.things.st(m) == 8;
    if p.hp < 100, break; end
end
assert(sawCharge, 'lost soul never charged');
assert(p.hp < 100, 'lost soul charge did no damage');
fprintf('lost soul: charged, player hp %d\n', p.hp);

%% --- Cacodemon flies towards the player's height and shoots ---
[L, W, p] = fresh(wad);
[L, m] = placeMonster(L, p, 3005, 340, true);
floorZ = L.secFloor(L.things.sec(m));
room = L.secCeil(L.things.sec(m)) - floorZ - L.things.h(m);
assert(room >= 40, 'test spot too low for a flyer (%g)', room);
L.things.z(m) = floorZ + 40;            % body fully inside the room
L.things.reaction(m) = 0;
z0 = L.things.z(m);
balls = 0;
for k = 1:900
    [L, W, p] = run(L, W, p, 1, false, 0);
    if any(L.missiles.st == 1 & L.missiles.kind == 2), balls = balls + 1; end
    if L.things.z(m) < z0 && balls > 0, break; end
end
assert(L.things.z(m) < z0, 'cacodemon did not change height');
assert(balls > 0, 'cacodemon never fired');
fprintf('cacodemon: sank from %g to %g and fired\n', z0, L.things.z(m));

%% --- Spectre darkens the view instead of showing its colours ---
[L, W, p] = fresh(wad);
empty = wd_render(L, p, 320, 168);
[L, m] = placeMonster(L, p, 3002, 150, true);
L.things.st(m) = 0;
solidView = wd_render(L, p, 320, 168);
L.things.fuzz(m) = true;
fuzzView = wd_render(L, p, 320, 168);
assert(any(solidView(:) ~= empty(:)), 'demon was not drawn');
changed = fuzzView ~= empty;
assert(any(changed(:)), 'spectre was not drawn at all');
assert(any(fuzzView(:) ~= solidView(:)), 'spectre looks the same as a demon');
fuzzLum = sum(L.palette(double(fuzzView(changed)) + 1, :), 2);
backLum = sum(L.palette(double(empty(changed)) + 1, :), 2);
assert(mean(fuzzLum) < mean(backLum), 'spectre did not darken the background');
disp('spectre: drawn as a darkening of the background');

%% --- Frames for the eye ---
[L, W, p] = fresh(wad);
p.owned(:) = true; p.ammo = [200 50 50 300];
[L, m] = placeMonster(L, p, 3001, 160, true);
L.things.st(m) = 0;
L.things.ang(m) = p.ang + pi;       % facing the player
imwrite(wd_hud(wd_render(L, p, 320, 168), L, p, [true false true]), L.palette, fullfile(outDir, 'combat_imp_front.png'));
L.things.ang(m) = p.ang;            % back to the player
imwrite(wd_hud(wd_render(L, p, 320, 168), L, p, [false false false]), L.palette, fullfile(outDir, 'combat_imp_back.png'));
L.things.ang(m) = p.ang + pi;
for w = [4 6]
    p.w = w; p.wFrame = I.weap(w).fire(2); p.flashIdx = 1;
    imwrite(wd_hud(wd_render(L, p, 320, 168), L, p, [false false false]), L.palette, ...
        fullfile(outDir, sprintf('combat_weapon%d.png', w)));
end

%% --- Every map survives real play ---
maps = {};
for e = 1:4, for m = 1:9, maps{end + 1} = sprintf('E%dM%d', e, m); end, end %#ok<AGROW>
worst = 0; worstMap = ''; totalLoad = 0; totalMon = 0;
for i = 1:numel(maps)
    t = tic;
    M = wd_loadwad(wad, maps{i});
    totalLoad = totalLoad + toc(t);
    totalMon = totalMon + sum(M.things.mon > 0);
    W2 = wd_newworld();
    pl = struct('x', M.startX, 'y', M.startY, 'ang', M.startAng);
    pl.z = M.secFloor(wd_sector(M, pl.x, pl.y)) + 41;
    [~, ~, pl] = wd_combat(M, W2, pl, 'init');
    pl.invuln = inf;
    % Wake everything: the heaviest case for the AI.
    awake = M.things.mon > 0 & M.things.st == 1;
    M.things.st(awake) = 2;
    M.things.tic(awake) = 1;
    arg = struct('tics', 1, 'fire', true, 'slot', 0, 'moving', false);
    t = tic;
    for k = 1:105
        [M, W2, pl] = wd_combat(M, W2, pl, 'tick', arg);
        [M, W2] = wd_specials('tick', M, W2, pl, 1/35);
    end
    perTic = toc(t) / 105;
    v = wd_render(M, pl, 320, 168);
    wd_hud(v, M, pl, W2.keys);
    if perTic > worst, worst = perTic; worstMap = maps{i}; end
end
fprintf('all %d maps played 3 s with every monster awake: slowest %.1f ms per tic on %s; %d monsters; avg load %.2f s\n', ...
    numel(maps), worst * 1000, worstMap, totalMon, totalLoad / numel(maps));
disp('combattest OK');
end

%% ===================== helpers =====================
function [L, W, p] = fresh(wad)
persistent base
if isempty(base), base = wd_loadwad(wad, 'E1M1', {'POSS','SPOS','TROO','SARG','SKUL','HEAD','BOSS','BAR1','MEDI','ARM1'}); end
L = base;
% Clear the field so that only the object under test acts.
gone = L.things.mon > 0;
fn = fieldnames(L.things);
for f = 1:numel(fn)
    L.things.(fn{f})(gone) = [];
end
W = wd_newworld();
p.x = L.startX; p.y = L.startY; p.ang = L.startAng;
p.z = L.secFloor(wd_sector(L, p.x, p.y)) + 41;
[~, ~, p] = wd_combat(L, W, p, 'init');
% Stand somewhere with a long clear view straight ahead.
[p.x, p.y, p.ang] = clearSpot(L);
p.z = L.secFloor(wd_sector(L, p.x, p.y)) + 41;
% Remove stray items near the test spot so they cannot be picked up by accident.
near = hypot(L.things.x - p.x, L.things.y - p.y) < 500 & ~L.things.solid;
for f = 1:numel(fn)
    L.things.(fn{f})(near) = [];
end
solidNear = hypot(L.things.x - p.x, L.things.y - p.y) < 500 & L.things.solid;
for f = 1:numel(fn)
    L.things.(fn{f})(solidNear) = [];
end
end

function [x, y, a] = clearSpot(L)
%CLEARSPOT  The start position and heading with the longest flat clear line.
best = -1; x = L.startX; y = L.startY; a = L.startAng;
for ang = 0:pi/8:2*pi - 0.01
    d = clearDistance(L, L.startX, L.startY, ang);
    if d > best
        best = d; a = ang;
    end
end
assert(best >= 300, 'test spot has only %.0f clear units', best);
end

function d = clearDistance(L, x, y, a)
R = 4096;
ddx = cos(a) * R; ddy = sin(a) * R;
den = ddx * L.lnDY - ddy * L.lnDX;
ax = L.lnX1 - x; ay = L.lnY1 - y;
s = (ax .* L.lnDY - ay .* L.lnDX) ./ den;
u = (ax * ddy - ay * ddx) ./ den;
hit = den ~= 0 & s > 0 & s < 1 & u >= 0 & u <= 1;
stop = hit & (L.lnSecB == 0 | L.lnGap < 56 | L.lnMaxFloor > L.secFloor(wd_sector(L, x, y)) + 24);
d = min([s(stop) * R; R]);
end

function [L, W, p] = run(L, W, p, tics, fire, slot)
arg = struct('tics', 1, 'fire', fire, 'slot', slot, 'moving', false);
for k = 1:tics
    [L, W, p] = wd_combat(L, W, p, 'tick', arg);
    arg.slot = 0;
end
end

function [L, W, p, hit] = fireUntilHit(L, W, p, m)
hit = false;
hp0 = L.things.hp(m);
for k = 1:300
    [L, W, p] = run(L, W, p, 1, true, 0);
    if L.things.hp(m) < hp0, hit = true; return; end
end
end

function [L, m] = placeMonster(L, p, type, dist, facing)
x = p.x + cos(p.ang) * dist;
y = p.y + sin(p.ang) * dist;
[L, m] = addThing(L, type, x, y);
if facing
    L.things.ang(m) = p.ang + pi;
else
    L.things.ang(m) = p.ang;
end
end

function [M, ln, m, q] = monsterAtTeleporter(wad)
%MONSTERATTELEPORTER  A map and an imp set to walk through a monster teleporter.
M = wd_loadwad(wad, 'E1M4', {'TROO'});
fn = fieldnames(M.things);
monsters = M.things.mon > 0;
for f = 1:numel(fn)
    M.things.(fn{f})(monsters) = [];
end
q = struct('x', M.startX, 'y', M.startY, 'ang', 0);
q.z = M.secFloor(wd_sector(M, q.x, q.y)) + 41;
[~, ~, q] = wd_combat(M, wd_newworld(), q, 'init');
q.invuln = inf;
lines = find(M.lnSpecial == 125 | M.lnSpecial == 126);
for ln = lines'
    dest = wd_teledest(M, M.lnTag(ln));
    if isempty(dest), continue; end
    % These closets stay shut until the player opens them; open this one now.
    closet = M.lnSecA(ln);
    if M.lnSecB(ln) > 0, closet = [closet, M.lnSecB(ln)]; end %#ok<AGROW>
    M.secCeil(closet) = M.secFloor(closet) + 128;
    M = wd_linegeom(M);
    len = sqrt(M.lnLen2(ln));
    nx = M.lnDY(ln) / len; ny = -M.lnDX(ln) / len;
    for along = [0.5 0.25 0.75]
        x = M.lnX1(ln) + along * M.lnDX(ln) + nx * 4;
        y = M.lnY1(ln) + along * M.lnDY(ln) + ny * 4;
        [A, m] = addThing(M, 3001, x, y);
        A.things.st(m) = 2; A.things.tic(m) = 1; A.things.reaction(m) = 500;
        A.things.moveCount(m) = 20;
        % Point it at the nearest of the eight directions into the line.
        A.things.dir(m) = mod(round(atan2(-ny, -nx) / (pi / 4)), 8);
        Wt = wd_newworld();
        [A2, ~, ~] = run(A, Wt, q, 2, false, 0);
        if A2.things.x(m) == dest(1) && A2.things.y(m) == dest(2)
            M = A;
            return;
        end
    end
end
ln = [];
end

function [L, m] = placeNear(L, b, type, dist)
[L, m] = addThing(L, type, L.things.x(b) + dist, L.things.y(b));
end

function [L, n] = addThing(L, type, x, y)
I = L.info;
T = L.things;
fn = fieldnames(T);
n = numel(T.x) + 1;
for f = 1:numel(fn)
    v = T.(fn{f});
    if islogical(v), v(n, 1) = false; else, v(n, 1) = 0; end
    T.(fn{f}) = v;
end
T.x(n) = x; T.y(n) = y; T.z(n) = NaN; T.type(n) = type; T.fr(n) = 1; T.idx(n) = 1;
T.sec(n) = wd_sector(L, x, y);
T.uid(n) = L.nextUid; L.nextUid = L.nextUid + 1;
T.tic(n) = inf; T.r(n) = 20; T.h(n) = 16;
m = find(I.monTypes == type, 1);
if ~isempty(m)
    info = I.mon(m);
    T.mon(n) = m; T.hp(n) = info.hp; T.r(n) = info.r; T.h(n) = info.h;
    T.solid(n) = true; T.spr(n) = L.sprId(info.spr);
    if info.speed > 0, T.st(n) = 1; T.tic(n) = 1; end
    if info.fly, T.z(n) = L.secFloor(T.sec(n)); end
end
q = find(I.itemTypes == type, 1);
if ~isempty(q)
    T.item(n) = q;
    if type == 2007, nm = 'CLIP'; elseif type == 2001, nm = 'SHOT'; elseif type == 2012, nm = 'MEDI'; else, nm = 'ARM1'; end
    T.spr(n) = L.sprId(nm);
end
L.things = T;
end

function [L, n] = placeItem(L, p, type)
[L, n] = addThing(L, type, p.x + 4, p.y);
end

function [L, m, ok, p] = monsterBehindWall(L, p, type)
%MONSTERBEHINDWALL  Aim at a monster that no level shot can reach: every line from
%   the player to any point across its width is cut by a shot-stopping line.
%   Sampling the whole width matters, because a thin pillar hides only part of it.
ok = false; m = 0;
shotZ = p.z - 5;
for a = 0:pi/32:2*pi - 0.01
    for dist = 120:16:900
        x = p.x + cos(a) * dist;
        y = p.y + sin(a) * dist;
        q = wd_sector(L, x, y);
        if L.secCeil(q) - L.secFloor(q) < 56, continue; end
        blocked = true;
        for off = -24:6:24
            tx = x - sin(a) * off;
            ty = y + cos(a) * off;
            if ~lineCut(L, p.x, p.y, tx, ty, shotZ), blocked = false; break; end
        end
        if blocked
            [L, m] = addThing(L, type, x, y);
            p.ang = a;
            ok = true;
            return;
        end
    end
end
end

function cut = lineCut(L, x, y, tx, ty, z)
ddx = tx - x; ddy = ty - y;
den = ddx * L.lnDY - ddy * L.lnDX;
ax = L.lnX1 - x; ay = L.lnY1 - y;
s = (ax .* L.lnDY - ay .* L.lnDX) ./ den;
u = (ax * ddy - ay * ddx) ./ den;
hit = den ~= 0 & s > 0 & s < 1 & u >= 0 & u <= 1;
cut = any(hit & (L.lnSecB == 0 | z < L.lnMaxFloor | z > L.lnMaxFloor + L.lnGap));
end
