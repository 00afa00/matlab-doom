function wd_maptest()
%WD_MAPTEST  Tests for level flow: exits, floors, ceilings, teleports, hurting floors.
%   Most tests search all 36 maps for a real line of the wanted kind, run it through
%   the game's own code and compare the result with a height worked out here.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
wad = fullfile(here, '..', '..', 'wad', 'freedoom1.wad');
rng(21, 'twister');
maps = allMaps();
levels = cell(numel(maps), 1);
for i = 1:numel(maps)
    levels{i} = wd_loadwad(wad, maps{i});
end

%% --- Next map order ---
assert(strcmp(wd_nextmap('E1M1', false), 'E1M2'));
assert(strcmp(wd_nextmap('E1M3', true), 'E1M9'));
assert(strcmp(wd_nextmap('E1M9', false), 'E1M4'));
assert(strcmp(wd_nextmap('E4M9', false), 'E4M3'));
assert(strcmp(wd_nextmap('E1M8', false), 'E2M1'));
assert(isempty(wd_nextmap('E4M8', false)));
disp('next map: order is right');

%% --- Exits, by switch and by walking ---
for special = [11 52 51 124]
    [L, ln, name] = findLine(levels, maps, special);
    if isempty(ln)
        fprintf('exit: no line %d in any map\n', special);
        continue;
    end
    W = wd_newworld();
    [~, W] = wd_specials('activate', L, W, player(L), ln);
    if any(special == [51 124]), want = 2; else, want = 1; end
    assert(W.exit == want, 'special %d gave exit %d', special, W.exit);
    fprintf('exit: special %3d on %s line %d ends the level\n', special, name, ln);
end

%% --- Floors and ceilings reach the right height ---
checks = {
    'floor_lowest',      @(f, c, nf, nc) min([nf; f]),      2
    'floor_highest',     @(f, c, nf, nc) max(nf),           2
    'floor_highest8',    @(f, c, nf, nc) plus8(max(nf), f), 2
    'floor_next',        @(f, c, nf, nc) nextUp(nf, f),     2
    'floor_lowest_ceil', @(f, c, nf, nc) min([nc; c]),      2
    'floor_crush',       @(f, c, nf, nc) min([nc; c]) - 8,  2
    'floor_up24',        @(f, c, nf, nc) f + 24,            2
    'floor_up32',        @(f, c, nf, nc) f + 32,            2
    'ceil_floor',        @(f, c, nf, nc) f,                 1
    'ceil_floor8',       @(f, c, nf, nc) f + 8,             1
    'ceil_highest',      @(f, c, nf, nc) max([nc; c]),      1
};
for k = 1:size(checks, 1)
    [L, ln, name] = findAction(levels, maps, checks{k, 1});
    if isempty(ln)
        fprintf('%-18s no line in any map\n', checks{k, 1});
        continue;
    end
    s = find(L.secTag == L.lnTag(ln), 1);
    [nf, nc] = around(L, s);
    want = checks{k, 2}(L.secFloor(s), L.secCeil(s), nf, nc);
    W = wd_newworld();
    away = farPlayer(L, s);
    [L, W] = wd_specials('activate', L, W, away, ln);
    [L, W] = runSeconds(L, W, away, 60);
    if checks{k, 3} == 2, got = L.secFloor(s); else, got = L.secCeil(s); end
    assert(got == want, '%s on %s: height %g, expected %g', checks{k, 1}, name, got, want);
    assert(isempty(W.movers), '%s never finished', checks{k, 1});
    fprintf('%-18s %s line %4d reached %g\n', checks{k, 1}, name, ln, got);
end

%% --- Floor changes its picture when the rule says so ---
[L, ln, name] = findRule(levels, maps, @(r) any(r.change == [1 2 3]));
if ~isempty(ln)
    s = find(L.secTag == L.lnTag(ln), 1);
    want = L.secFloorPic(L.lnSecA(ln));
    W = wd_newworld();
    [L, ~] = wd_specials('activate', L, W, farPlayer(L, s), ln);
    assert(L.secFloorPic(s) == want, 'floor picture did not change');
    fprintf('floor picture: changed on %s\n', name);
end

%% --- Stairs: every step higher than the last ---
[L, ln, name] = findAction(levels, maps, 'stairs');
assert(~isempty(ln), 'no stairs in any map');
W = wd_newworld();
away = player(L);
[L2, W] = wd_specials('activate', L, W, away, ln);
assert(numel(W.movers) >= 2, 'stairs have only %d steps', numel(W.movers));
steps = [W.movers.sec];
rise = L.info.lines(L.lnSpecial(ln) + 1).stepHeight;
want = L.secFloor(steps(1)) + rise * (1:numel(steps));
away = farPlayer(L2, steps(1));
[L2, W] = runSeconds(L2, W, away, 120);
assert(isempty(W.movers), 'stairs never finished');
assert(isequal(L2.secFloor(steps)', want(:)') || isequal(L2.secFloor(steps), want(:)), 'stair heights wrong');
fprintf('stairs: %s built %d steps of %g\n', name, numel(steps), rise);

%% --- Crusher: closes, opens again, hurts, and a stop line stops it ---
[L, ln, name] = findAction(levels, maps, 'crusher');
assert(~isempty(ln), 'no crusher in any map');
s = find(L.secTag == L.lnTag(ln), 1);
high = L.secCeil(s);
low = L.secFloor(s) + 8;
W = wd_newworld();
away = farPlayer(L, s);
[L, W] = wd_specials('activate', L, W, away, ln);
lowest = high; sawHigh = false;
for t = 1:round(40 * 35)
    [L, W] = wd_specials('tick', L, W, away, 1/35);
    lowest = min(lowest, L.secCeil(s));
    if lowest == low && L.secCeil(s) == high, sawHigh = true; break; end
end
assert(lowest == low, 'crusher stopped at %g, expected %g', lowest, low);
assert(sawHigh, 'crusher did not come back up');
fprintf('crusher: %s travels %g to %g and back\n', name, high, low);

under = insidePlayer(L, s);
assert(~isempty(under), 'no spot under the crusher');
W.crushDamage = 0;
hit = 0;
for t = 1:round(40 * 35)
    [L, W] = wd_specials('tick', L, W, under, 1/35);
    hit = hit + W.crushDamage;
    W.crushDamage = 0;
    if hit > 0, break; end
end
assert(hit > 0, 'crusher did not hurt the player under it');
fprintf('crusher: hurts the player under it (%d damage)\n', hit);

% A monster under it does not hurt a player who is somewhere else.
[L, ln] = findAction(levels, maps, 'crusher');
s = find(L.secTag == L.lnTag(ln), 1);
spot = insidePlayer(L, s);
L.things.x(end + 1, 1) = spot.x;
for f = setdiff(fieldnames(L.things), {'x'})'
    L.things.(f{1})(end + 1, 1) = 0;
end
L.things.y(end) = spot.y; L.things.sec(end) = s; L.things.solid(end) = true; L.things.mon(end) = 1;
away = farPlayer(L, s);
W = wd_newworld();
[L, W] = wd_specials('activate', L, W, away, ln);
for t = 1:round(40 * 35)
    [L, W] = wd_specials('tick', L, W, away, 1/35);
end
assert(W.crushDamage == 0, 'crusher over a monster hurt the player elsewhere');
disp('crusher: a monster under it does not hurt the player elsewhere');

% Stopped and restarted, it keeps its full travel.
[L, ln] = findAction(levels, maps, 'crusher');
s = find(L.secTag == L.lnTag(ln), 1);
high = L.secCeil(s);
crushSpecial = L.lnSpecial(ln);
W = wd_newworld();
away = farPlayer(L, s);
[L, W] = wd_specials('activate', L, W, away, ln);
for t = 1:35
    [L, W] = wd_specials('tick', L, W, away, 1/35);
end
stoppedAt = L.secCeil(s);
assert(stoppedAt < high, 'crusher did not start');
L.lnSpecial(ln) = 74;                               % a stop line with the same tag
[L, W] = wd_specials('activate', L, W, away, ln);
for t = 1:35
    [L, W] = wd_specials('tick', L, W, away, 1/35);
end
assert(L.secCeil(s) == stoppedAt, 'stopped crusher kept moving');
L.lnSpecial(ln) = crushSpecial;
if L.info.lines(crushSpecial + 1).once, L.lnSpecial(ln) = 73; end
[L, W] = wd_specials('activate', L, W, away, ln);
peak = stoppedAt;
for t = 1:round(60 * 35)
    [L, W] = wd_specials('tick', L, W, away, 1/35);
    peak = max(peak, L.secCeil(s));
end
assert(peak == high, 'restarted crusher only reaches %g of %g', peak, high);
disp('crusher: stopped and restarted, it keeps its full travel');

%% --- Teleport: moves the player, from a real line ---
[L, ln, name] = findAction(levels, maps, 'teleport');
assert(~isempty(ln), 'no teleporter in any map');
dest = wd_teledest(L, L.lnTag(ln));
assert(~isempty(dest), 'teleporter has no destination');
len = sqrt(L.lnLen2(ln));
mx = L.lnX1(ln) + L.lnDX(ln) / 2; my = L.lnY1(ln) + L.lnDY(ln) / 2;
nx = L.lnDY(ln) / len; ny = -L.lnDX(ln) / len;
p = player(L);
p.x = mx - nx * 2; p.y = my - ny * 2;
W = wd_newworld();
[~, ~, p2] = wd_specials('cross', L, W, p, [mx + nx * 2, my + ny * 2]);
assert(p2.x == dest(1) && p2.y == dest(2), 'player was not teleported');
assert(p2.z == L.secFloor(wd_sector(L, dest(1), dest(2))) + 41, 'wrong height after teleport');
back = p; back.x = mx + nx * 2; back.y = my + ny * 2;
[~, ~, p3] = wd_specials('cross', L, W, back, [mx - nx * 2, my - ny * 2]);
assert(p3.x == back.x && p3.y == back.y, 'teleporter fired from behind');
disp('teleport: stepping off through the back does not teleport');
fprintf('teleport: %s line %d moved the player to (%g, %g)\n', name, ln, dest(1), dest(2));

%% --- Monster-only teleport leaves the player alone but moves monsters ---
[L, ln, name] = findAction(levels, maps, 'teleport_monster');
if ~isempty(ln)
    W = wd_newworld();
    p = player(L);
    mx = L.lnX1(ln) + L.lnDX(ln) / 2; my = L.lnY1(ln) + L.lnDY(ln) / 2;
    len = sqrt(L.lnLen2(ln));
    nx = L.lnDY(ln) / len; ny = -L.lnDX(ln) / len;
    q = p; q.x = mx - nx * 2; q.y = my - ny * 2;
    [~, ~, q2] = wd_specials('cross', L, W, q, [mx + nx * 2, my + ny * 2]);
    assert(q2.x == q.x, 'monster teleporter moved the player');
    fprintf('monster teleport: %s line %d ignores the player\n', name, ln);
end

%% --- Hurting floor, radiation suit ---
[L, s, name] = findHurtFloor(levels, maps);
assert(~isempty(s), 'no hurting floor in any map');
p = insidePlayer(L, s);
assert(~isempty(p), 'cannot stand on the hurting floor');
W = wd_newworld();
[~, ~, p] = wd_combat(L, W, p, 'init');
act = struct('tics', 1, 'fire', false, 'slot', 0, 'moving', false);
% Empty the map so that only the floor can change the player's health.
fn = fieldnames(L.things);
for f = 1:numel(fn)
    L.things.(fn{f}) = L.things.(fn{f})([]);
end
hp0 = p.hp;
for t = 1:70
    [L, W, p] = wd_combat(L, W, p, 'tick', act);
end
perHit = L.info.hurtFloors(L.info.hurtFloors(:, 1) == L.secSpecial(s), 2);
assert(hp0 - p.hp == 2 * perHit, 'floor took %d health, expected %d', hp0 - p.hp, 2 * perHit);
fprintf('hurting floor: %s sector %d took %d health in 2 s, as the table says\n', name, s, hp0 - p.hp);
hp1 = p.hp;
p.suit = 1000;
for t = 1:70
    [L, W, p] = wd_combat(L, W, p, 'tick', act);
end
assert(p.hp == hp1, 'radiation suit did not protect');
disp('hurting floor: radiation suit protects');

%% --- The floor that ends a level ignores the suit, and ends it even if fatal ---
L.secSpecial(s) = L.info.exitWhenLow;
p.suit = 1000; p.hp = 15; p.floorTimer = 31; W = wd_newworld();
[L, W, p] = wd_combat(L, W, p, 'tick', act);
assert(p.hp == 0 && p.dead, 'suit protected on the level-ending floor');
assert(W.exit == 1, 'level-ending floor did not end the level');
disp('hurting floor: the level-ending floor works through a suit');

%% --- A WAD that runs out of maps ends the game instead of crashing ---
tmp = [tempname '.wad'];
fid = fopen(wad, 'rb'); bytes = fread(fid, inf, '*uint8'); fclose(fid);
dirOff = double(typecast(bytes(9:12), 'int32'));
nLumps = double(typecast(bytes(5:8), 'int32'));
for k = 0:nLumps - 1
    q = dirOff + 16 * k + 9;
    if isequal(char(bytes(q : q + 3)'), 'E1M2'), bytes(q) = 'X'; end
end
fid = fopen(tmp, 'wb'); fwrite(fid, bytes); fclose(fid);
cleanup = onCleanup(@() delete(tmp));
r = doomwad('E1M1', tmp, 120, 20);
assert(strcmp(r.map, 'E1M1') && r.levelsDone == 0, 'game went on to a missing map');
disp('level flow: a missing next map ends the game cleanly');

%% --- Killing the last boss runs its rule ---
idx = find(strcmp(maps, 'E1M8'));
L = wd_loadwad(wad, maps{idx}, {'BOSS'});
bosses = find(L.things.type == 3003);
if isempty(bosses)
    disp('boss: E1M8 has no barons at this skill');
else
    W = wd_newworld();
    p = player(L);
    [~, ~, p] = wd_combat(L, W, p, 'init');
    tagged = find(L.secTag == 666);
    floors0 = L.secFloor(tagged);
    % All but one boss already dead: nothing may have happened yet.
    L.things.hp(bosses(2:end)) = 0;
    L.things.solid(bosses(2:end)) = false;
    assert(isempty(W.movers), 'movers before the boss died');
    p.w = 8; p.owned(8) = true; p.ammo(4) = 300;
    % Stand next to the boss and fire until it dies.
    p.x = L.things.x(bosses(1)) + 40; p.y = L.things.y(bosses(1));
    p.ang = pi; p.z = L.secFloor(L.things.sec(bosses(1))) + 41; p.invuln = inf;
    L.things.hp(bosses(1)) = 1;
    act = struct('tics', 1, 'fire', true, 'slot', 0, 'moving', false);
    for t = 1:400
        [L, W, p] = wd_combat(L, W, p, 'tick', act);
        if L.things.hp(bosses(1)) <= 0, break; end
    end
    assert(L.things.hp(bosses(1)) <= 0, 'boss survived');
    fprintf('boss: E1M8 baron died, %d sectors tagged 666, %d movers started\n', numel(tagged), numel(W.movers));
    assert(isempty(tagged) || ~isempty(W.movers), 'boss death started nothing');
    if ~isempty(tagged)
        [L, W] = runSeconds(L, W, p, 60);
        assert(any(L.secFloor(tagged) < floors0), 'tagged floors did not lower');
    end
end

%% --- Which line specials in the maps still do nothing? ---
known = ~strcmp({levels{1}.info.lines.trigger}, '');
total = 0; handled = 0; counts = zeros(300, 1); mapCount = zeros(300, 1);
for i = 1:numel(levels)
    sp = levels{i}.lnSpecial(levels{i}.lnSpecial > 0);
    total = total + numel(sp);
    handled = handled + sum(known(sp + 1));
    missing = sp(~known(sp + 1));
    counts = counts + accumarray(missing + 1, 1, [300 1]);
    mapCount(unique(missing) + 1) = mapCount(unique(missing) + 1) + 1;
end
fprintf('\nline specials handled: %d of %d (%.0f%%)\n', handled, total, 100 * handled / total);
[~, o] = sort(counts, 'descend');
fprintf('still unhandled (special: lines, maps):\n');
for k = o(counts(o) > 0)'
    fprintf('  %3d: %4d lines, %2d maps\n', k - 1, counts(k), mapCount(k));
end

%% --- Stepping stones: the body rests on a ledge until it has fully left it ---
% E3M2 climbs 55, 56, 75, 74, 77 in 16 unit steps, but 75 and 74 are 33 units apart
% across the lower sector 56. Doom's player can cross, and the level needs it.
L = levels{strcmp(maps, 'E3M2')};
assert(wd_sector(L, 828, 1090) == 75 && wd_sector(L, 846, 1030) == 74, 'E3M2 changed');
heading = atan2(1030 - 1090, 846 - 828);
for run = [0 1]
    q = struct('x', 828, 'y', 1090, 'ang', heading, 'z', L.secFloor(75) + 41);
    [q, visited] = walk(L, q, run, 1.5);
    assert(any(visited == 74), 'stepping stone: stuck in sector %d, run %d', ...
        wd_sector(L, q.x, q.y), run);
end
% A plain 32 unit step, with no ledge to start from, stays too high.
assert(wd_sector(L, 880, 1075) == 56, 'E3M2 changed');
q = struct('x', 880, 'y', 1075, 'ang', -pi/2, 'z', L.secFloor(56) + 41);
[~, visited] = walk(L, q, 1, 1.5);
assert(all(visited == 56), 'climbed a 32 unit step');
disp('stepping stone: E3M2 crosses from 75 to 74, a plain 32 unit step still blocks');
% E4M8 has the same thing as a straight gap: 273 and 272 across the lower sector 337.
L = levels{strcmp(maps, 'E4M8')};
assert(wd_sector(L, 2048, 1824) == 273 && L.secFloor(337) == -24 && L.secFloor(272) == 8, 'E4M8 changed');
for run = [0 1]
    q = struct('x', 2048, 'y', 1824, 'ang', pi/2, 'z', L.secFloor(273) + 41);
    [~, visited] = walk(L, q, run, 0.6);
    assert(any(visited == 272), 'stepping stone: E4M8 did not reach sector 272, run %d', run);
end
disp('stepping stone: E4M8 crosses from 273 to 272');

%% --- A key can be touched across a diagonal ledge that blocks the player ---
% E1M7's yellow key stands in a diamond 33 units above the floor around it. Head on
% the player stops short, but from the corner the key is within reach on both axes.
L = levels{strcmp(maps, 'E1M7')};
assert(L.secFloor(646) == -87 && L.secFloor(664) == -120 && L.secTag(151) == 56, 'E1M7 changed');
far = player(L);
[L, W] = wd_specials('activate', L, wd_newworld(), far, 4156);
[L, ~] = runSeconds(L, W, far, 30);
assert(L.secFloor(151) == -87, 'E1M7 key stand stopped at %g', L.secFloor(151));
isYellowKey = @(M) any(M.things.item > 0 & M.things.x == 3424 & M.things.y == 992);
assert(isYellowKey(L), 'E1M7 changed');
keyAt = [3424, 992];
for approach = [3*pi/2, 5*pi/4]        % head on from the south, then from the corner
    M = L;
    q = struct('x', keyAt(1) + 60 * cos(approach), 'y', keyAt(2) + 60 * sin(approach), ...
        'ang', approach + pi, 'z', -120 + 41);
    [~, ~, q] = wd_combat(M, wd_newworld(), q, 'init');
    W = wd_newworld();
    for t = 1:40
        q = wd_move(M, q, struct('fwd', 1, 'strafe', 0, 'turn', 0, 'run', 0), 1/35);
        [M, W, q] = wd_combat(M, W, q, 'tick', struct('tics', 1, 'fire', false, 'slot', 0, 'moving', true));
    end
    assert(q.z - 41 == -120, 'E1M7: climbed the ledge');
    assert(isYellowKey(M) == (approach == 3*pi/2), 'E1M7: wrong result approaching at %.2f', approach);
end
disp('key: E1M7 yellow key is out of reach head on, within reach from the corner');

%% --- A running jump ---
% E3M4's stairs to the yellow key cross a 56 unit gap over a hurting floor, 16 units up.
% It is short enough that a walk gets across too.
L = levels{strcmp(maps, 'E3M4')};
assert(L.lnSpecial(825) == 18 && L.lnTag(825) == 49 && L.secFloor(177) == 88, 'E3M4 changed');
far = player(L);
[L, W] = wd_specials('activate', L, wd_newworld(), far, 825);
[L, ~] = runSeconds(L, W, far, 30);
assert(L.secFloor(272) == 72, 'E3M4: the floor to jump from stopped at %g', L.secFloor(272));
for run = [0 1]
    crossed = 0;
    starts = -1400:1.7:-1385;
    for x0 = starts
        q = struct('x', x0, 'y', -2016, 'ang', 0, 'z', 72 + 41);
        q = walk(L, q, run, 1);
        crossed = crossed + (q.z - 41 >= 88);
    end
    assert(crossed == numel(starts), 'E3M4: %d of %d jumps crossed, run %d', crossed, numel(starts), run);
end
disp('jump: E3M4 56 unit gap is crossed');

% E2M6 needs a longer one, level this time: the pit between sectors 91 and 105 is 124
% units across, and everything beyond it, the red key too, depends on crossing it.
L = levels{strcmp(maps, 'E2M6')};
assert(L.secFloor(98) == 0 && L.secFloor(91) == 64 && L.secFloor(105) == 64, 'E2M6 changed');
south = atan2(-0.965, -0.263);
for run = [0 1]
    crossed = 0;
    backs = 10:3:28;
    for back = backs
        q = struct('x', 1072 + 0.263 * back, 'y', 368 + 0.965 * back, 'ang', south, 'z', 64 + 41);
        [q, visited] = walk(L, q, run, 1);
        crossed = crossed + (q.z - 41 == 64 && any(visited == 105 | visited == 100));
    end
    assert(crossed == run * numel(backs), 'E2M6: %d of %d jumps crossed, run %d', crossed, numel(backs), run);
end
disp('jump: E2M6 124 unit pit is crossed running and not walking');

%% --- A used door no longer stops the next press going through it ---
% E3M3's key stands are lowered by a switch behind a thin red door. The player cannot
% fit past the door, so the first press opens it and the second reaches through.
L = levels{strcmp(maps, 'E3M3')};
assert(L.secFloor(537) == 240 && L.lnSpecial(3090) == 33 && L.lnSpecial(3086) == 23, 'E3M3 changed');
q = struct('x', 3850, 'y', -6608, 'ang', 0, 'z', 128 + 41);
W = wd_newworld();
W.keys = [false false true];
[L, W] = wd_specials('use', L, W, q);
[L, W] = runSeconds(L, W, q, 5);
assert(L.secCeil(541) > L.secFloor(541) && L.lnSpecial(3090) == 0, 'E3M3: door did not open');
assert(L.secFloor(537) == 240, 'E3M3: first press also lowered the stand');
[L, W] = wd_specials('use', L, W, q);
[L, ~] = runSeconds(L, W, q, 10);
assert(L.secFloor(537) == 136, 'E3M3: second press left the stand at %g', L.secFloor(537));
disp('switch: E3M3 first press opens the red door, second reaches the switch behind it');

%% --- Two switches raising the same floor add up ---
L = levels{strcmp(maps, 'E4M8')};
W = wd_newworld();
assert(L.secFloor(184) == -72, 'E4M8 changed');
q = farPlayer(L, 184);
for ln = [1326 1332]
    [L, W] = wd_specials('activate', L, W, q, ln);
    [L, W] = runSeconds(L, W, q, 10);
end
assert(L.secFloor(184) == -8, 'E4M8 floor ended at %g, expected -8', L.secFloor(184));
disp('floor: E4M8 two switches raise sector 184 from -72 to -8');

%% --- Stairs that only meet at a corner ---
% E3M7 climbs in 20 unit steps, but 340 and 360 share a corner and no line. Going
% straight on is a 40 unit step, so the way up is round the corner over the lower cell.
L = levels{strcmp(maps, 'E3M7')};
assert(L.secFloor(124) == 340 && L.secFloor(126) == 360 && L.secFloor(125) == 380, 'E3M7 changed');
q = struct('x', 30, 'y', -670, 'ang', 0, 'z', 340 + 41);
for run = [0 1]
    [q2, visited] = walkPath(L, q, [50 -702; 52 -716; 66 -722; 120 -770], run);
    assert(any(visited == 126) && q2.z == 360 + 41, ...
        'corner: did not get up, ended in sector %d at height %g, run %d', ...
        wd_sector(L, q2.x, q2.y), q2.z - 41, run);
end
disp('corner: E3M7 climbs from 124 to 126 round their shared corner');

%% --- A switch in a niche works from beyond an impassable line, within reach ---
L = levels{strcmp(maps, 'E4M3')};
reached = false(L.nSectors, 1);
reached(287) = true;
[canPress, q] = pressable(L, 1839, reached);
assert(canPress, 'E4M3 switch 1839 is out of reach');
assert(L.secCeil(63) == L.secFloor(63), 'E4M3 changed');
[L, W] = wd_specials('use', L, wd_newworld(), q);
[L, ~] = runSeconds(L, W, q, 5);
assert(L.secCeil(63) > L.secFloor(63), 'pressing the switch did not open its door');
disp('switch: E4M3 line 1839 pressed across an impassable line, its door opened');

%% --- Can each level be finished? An optimistic reachability check ---
finishable = false(numel(levels), 1);
for i = 1:numel(levels)
    finishable(i) = canFinish(levels{i}, []);
    if finishable(i), continue; end
    % Only maps that need it pay for the search for ledges a player can cross.
    [finishable(i), sectorsReached, untouched] = canFinish(levels{i}, steppingStones(levels{i}));
    if ~finishable(i)
        fprintf('  %s: reached %d of %d sectors; live lines at the edge: %s\n', maps{i}, ...
            sectorsReached, levels{i}.nSectors, mat2str(untouched));
    end
end
fprintf('\nexit reachable on %d of %d maps (optimistic check, ignores monsters)\n', sum(finishable), numel(levels));
stuck = maps(~finishable);
assert(isempty(stuck), 'no route to the exit on: %s', strjoin(stuck, ' '));
disp('maptest OK');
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

function p = player(L)
p = struct('x', L.startX, 'y', L.startY, 'ang', L.startAng);
p.z = L.secFloor(wd_sector(L, p.x, p.y)) + 41;
end

function [q, visited] = walk(L, q, run, seconds)
in = struct('fwd', 1, 'strafe', 0, 'turn', 0, 'run', run);
visited = zeros(1, round(seconds * 35));
for t = 1:numel(visited)
    q = wd_move(L, q, in, 1/35);
    visited(t) = wd_sector(L, q.x, q.y);
end
end

function [q, visited] = walkPath(L, q, points, run)
in = struct('fwd', 1, 'strafe', 0, 'turn', 0, 'run', run);
visited = [];
for k = 1:size(points, 1)
    for t = 1:60
        if hypot(points(k, 1) - q.x, points(k, 2) - q.y) < 8, break; end
        q.ang = atan2(points(k, 2) - q.y, points(k, 1) - q.x);
        q = wd_move(L, q, in, 1/35);
        visited(end + 1) = wd_sector(L, q.x, q.y); %#ok<AGROW>
    end
end
% Settle on whatever floor the walk ended on.
in.fwd = 0;
for t = 1:35
    q = wd_move(L, q, in, 1/35);
end
end

function p = farPlayer(L, s)
%FARPLAYER  The start position, unless it is in sector S itself; then any other spot.
p = player(L);
if wd_sector(L, p.x, p.y) == s
    other = find(L.lnSecA ~= s & (L.lnSecB == 0 | L.lnSecB ~= s), 1);
    p.x = L.lnX1(other) + 1; p.y = L.lnY1(other) + 1;
end
end

function p = insidePlayer(L, s)
%INSIDEPLAYER  A player standing inside sector S, or [] if no spot is found.
p = [];
idx = find(L.lnSecA == s | L.lnSecB == s);
xs = L.lnX1(idx) + L.lnDX(idx) / 2;
ys = L.lnY1(idx) + L.lnDY(idx) / 2;
candidates = [mean(xs), mean(ys)];
for k = 1:numel(idx)
    len = sqrt(L.lnLen2(idx(k)));
    candidates(end + 1, :) = [xs(k) + 20 * L.lnDY(idx(k)) / len, ys(k) - 20 * L.lnDX(idx(k)) / len]; %#ok<AGROW>
    candidates(end + 1, :) = [xs(k) - 20 * L.lnDY(idx(k)) / len, ys(k) + 20 * L.lnDX(idx(k)) / len]; %#ok<AGROW>
end
for k = 1:size(candidates, 1)
    if wd_sector(L, candidates(k, 1), candidates(k, 2)) == s
        p = struct('x', candidates(k, 1), 'y', candidates(k, 2), 'ang', 0);
        p.z = L.secFloor(s) + 41;
        return;
    end
end
end

function [L, ln, name] = findLine(levels, maps, special)
[L, ln, name] = findRuleLine(levels, maps, @(M, k) M.lnSpecial(k) == special);
end

function [L, ln, name] = findAction(levels, maps, action)
% A tagged line of this action whose sector is not also used by another test.
[L, ln, name] = findRuleLine(levels, maps, @(M, k) strcmp(M.info.lines(M.lnSpecial(k) + 1).action, action) ...
    && (M.lnTag(k) > 0 && any(M.secTag == M.lnTag(k)) || startsWith(action, 'teleport')));
end

function [L, ln, name] = findRule(levels, maps, test)
[L, ln, name] = findRuleLine(levels, maps, @(M, k) test(M.info.lines(M.lnSpecial(k) + 1)) ...
    && M.lnTag(k) > 0 && any(M.secTag == M.lnTag(k)));
end

function [L, ln, name] = findRuleLine(levels, maps, test)
L = []; ln = []; name = '';
for i = 1:numel(levels)
    M = levels{i};
    for k = find(M.lnSpecial > 0)'
        if test(M, k)
            L = M; ln = k; name = maps{i};
            return;
        end
    end
end
end

function [L, s, name] = findHurtFloor(levels, maps)
L = []; s = []; name = '';
for i = 1:numel(levels)
    M = levels{i};
    for c = find(ismember(M.secSpecial, M.info.hurtFloors(:, 1)))'
        if ~isempty(insidePlayer(M, c))
            L = M; s = c; name = maps{i};
            return;
        end
    end
end
end

function [floors, ceils] = around(L, s)
nb = unique([L.lnSecB(L.lnSecA == s); L.lnSecA(L.lnSecB == s)]);
nb(nb == 0 | nb == s) = [];
floors = L.secFloor(nb);
ceils = L.secCeil(nb);
end

function h = plus8(highest, f)
h = highest;
if highest ~= f, h = highest + 8; end
end

function h = nextUp(nearFloors, f)
higher = nearFloors(nearFloors > f);
if isempty(higher), h = f; else, h = min(higher); end
end

function [L, W] = runSeconds(L, W, p, seconds)
for t = 1:round(seconds * 35)
    [L, W] = wd_specials('tick', L, W, p, 1/35);
    if isempty(W.movers), break; end
end
end

function [ok, sectorsReached, untouched] = canFinish(L, stones)
%CANFINISH  Grow the walkable area from the start, using every line it can work.
%   Optimistic on purpose: a sector that ever moved counts at its best heights, and
%   monsters are ignored. It finds levels that cannot be finished; it does not prove
%   that a level can be played through.
p = player(L);
floorLow = L.secFloor; floorHigh = L.secFloor; ceilHigh = L.secCeil;
a = L.lnSecA; b = L.lnSecB;
acts = {L.info.lines(L.lnSpecial + 1).action}';
triggers = {L.info.lines(L.lnSpecial + 1).trigger}';
exits = strcmp(acts, 'exit') | strcmp(acts, 'exit_secret');
reachAcross = strcmp(triggers, 'door') | strcmp(triggers, 'switch') | strcmp(triggers, 'shoot');
reached = false(L.nSectors, 1);
reached(wd_sector(L, p.x, p.y)) = true;
used = false(numel(a), 1);
keysHave = false(1, 3);
ok = false; sectorsReached = 0; untouched = [];

% A boss comes to the player or can be shot from afar, so its rule always fires.
bossRow = find(strcmp(L.mapName, L.info.bossRules(:, 1)));
if ~isempty(bossRow) && any(L.things.type == L.info.bossRules{bossRow, 2})
    if strcmp(L.info.bossRules{bossRow, 3}, 'exit'), ok = true; end
    tagged = find(L.secTag == 666);
    floorLow(tagged) = floorLow(tagged) - 200;
    ceilHigh(tagged) = ceilHigh(tagged) + 200;
end

for attempt = 1:80
    % Walk as far as the best known heights allow.
    grew = true;
    while grew
        grew = false;
        for k = find(b > 0 & ~L.lnBlock & xor(reached(a), reachedB(reached, b)))'
            if reached(a(k)), from = a(k); to = b(k); else, from = b(k); to = a(k); end
            climbable = floorLow(to) - floorHigh(from) <= 24;
            roomy = min(ceilHigh(to), ceilHigh(from)) - max(floorLow(to), floorLow(from)) >= 56;
            if climbable && roomy
                reached(to) = true;
                grew = true;
            end
        end
        for k = 1:numel(stones)
            f = stones(k).from; to = stones(k).to; m = stones(k).between;
            if ~reached(f) || reached(to) || any(floorHigh(m) > floorHigh(f)), continue; end
            around = stones(k).roundVia;
            if ~isempty(around) && min(floorLow(around)) - floorHigh(f) > 24, continue; end
            top = min([ceilHigh(to); ceilHigh(f); ceilHigh(m(:))]);
            if floorLow(to) - floorHigh(f) + stones(k).drop <= 24 && top - max(floorLow(to), floorHigh(f)) >= 56
                reached(to) = true;
                grew = true;
            end
        end
    end

    % Keys lying in reached sectors.
    T = L.things;
    for j = find(T.item > 0)'
        d = L.info.itemData(T.item(j), :);
        if d(1) == 12 && canTouch(L, T.x(j), T.y(j), T.sec(j), reached, floorLow, floorHigh)
            keysHave(d(2)) = true;
        end
    end

    % Walking needs the line's own sector. Pressing and shooting also reach through
    % an open passage, so a switch in a niche too small to enter still counts.
    onFoot = reached(a) | reachedB(reached, b);
    two = find(b > 0 & min(ceilHigh(a), secOr(ceilHigh, b, inf)) - max(floorLow(a), secOr(floorLow, b, -inf)) > 0);
    seen = reached;
    seen(b(two(reached(a(two))))) = true;
    seen(a(two(reached(b(two))))) = true;
    inArmReach = seen(a) | reachedB(seen, b);
    usable = onFoot | (inArmReach & reachAcross);

    % A longer press crosses several sectors, so it is checked with the game's own rule.
    M = L;
    M.secFloor = floorLow;
    M.secCeil = ceilHigh;
    M = wd_linegeom(M);
    M.lnSpecial(used & [L.info.lines(L.lnSpecial + 1).once]' == 1) = 0;     % used up
    pressed = strcmp(triggers, 'door') | strcmp(triggers, 'switch');
    for k = find(~usable & ~used & pressed)'
        usable(k) = pressable(M, k, reached);
    end

    if any(usable & exits)
        ok = true;
        sectorsReached = sum(reached);
        return;
    end

    % Use each new line and record how far its sectors can move.
    progress = false;
    for k = find(usable & ~used & L.lnSpecial > 0)'
        rule = L.info.lines(L.lnSpecial(k) + 1);
        if isempty(rule.trigger) || (rule.key > 0 && ~keysHave(rule.key)), continue; end
        used(k) = true;
        progress = true;
        if startsWith(rule.action, 'teleport')
            dest = wd_teledest(L, L.lnTag(k));
            if ~isempty(dest), reached(wd_sector(L, dest(1), dest(2))) = true; end
            continue;
        end
        M = L;
        M.secFloor = floorLow;
        if startsWith(rule.action, 'floor_up')
            M.secFloor = floorHigh;         % several of these add up
        end
        M.secCeil = ceilHigh;
        M = wd_linegeom(M);
        W2 = wd_newworld();
        W2.keys = keysHave;
        [M, W2] = wd_specials('activate', M, W2, p, k);
        for t = 1:60
            [M, W2] = wd_specials('tick', M, W2, p, 1);
            floorLow = min(floorLow, M.secFloor);
            floorHigh = max(floorHigh, M.secFloor);
            ceilHigh = max(ceilHigh, M.secCeil);
            if isempty(W2.movers), break; end
        end
    end
    sectorsReached = sum(reached);
    if ~progress
        untouched = unique(L.lnSpecial(usable & ~used & L.lnSpecial > 0))';
        return;
    end
end
end

function stones = steppingStones(L)
%STEPPINGSTONES  Pairs of sectors with no shared line that a player's body can bridge.
%   132 units is as far as a run can go on the level: 6 tics in the air, 20 units of
%   fall, and a step of up to 24 at the end. wd_move is tested on E2M6's 124 unit pit.
GAP = 132;
stones = struct('from', {}, 'to', {}, 'between', {}, 'roundVia', {}, 'drop', {});
seen = containers.Map('KeyType', 'char', 'ValueType', 'logical');
xs = [L.lnX1, L.lnX1 + L.lnDX];
ys = [L.lnY1, L.lnY1 + L.lnDY];

% Sectors that meet at a corner: the way round it passes over one of the others.
[~, ~, cornerId] = unique([xs(:), ys(:)], 'rows');
nLines = numel(L.lnX1);
atCorner = accumarray(cornerId, [1:nLines, 1:nLines]', [], @(x) {x});
for c = 1:numel(atCorner)
    lines = atCorner{c};
    if numel(lines) < 3 || any(L.lnBlock(lines)), continue; end
    secs = unique([L.lnSecA(lines); L.lnSecB(lines)]);
    for f = secs'
        for to = secs'
            joined = (L.lnSecA(lines) == f & L.lnSecB(lines) == to) ...
                | (L.lnSecA(lines) == to & L.lnSecB(lines) == f);
            if f == to || any(joined), continue; end
            stones(end + 1) = struct('from', f, 'to', to, 'between', [], ...
                'roundVia', setdiff(secs, [f; to]), 'drop', 0); %#ok<AGROW>
        end
    end
end

% Ends find ledges at an angle. Middles find parallel ones, whose ends may be at walls.
xs(:, 3) = L.lnX1 + L.lnDX / 2;
ys(:, 3) = L.lnY1 + L.lnDY / 2;
for i = 1:numel(L.lnX1)
    for e = 1:3
        px = xs(i, e); py = ys(i, e);
        t = max(0, min(1, ((px - L.lnX1) .* L.lnDX + (py - L.lnY1) .* L.lnDY) ./ L.lnLen2));
        cx = L.lnX1 + t .* L.lnDX;
        cy = L.lnY1 + t .* L.lnDY;
        d = hypot(cx - px, cy - py);
        for j = find(d <= GAP & d > 0.5)'
            addStone(px, py, cx(j), cy(j), d(j), i, j);
            addStone(cx(j), cy(j), px, py, d(j), j, i);
        end
    end
end

    function addStone(ax, ay, bx, by, dist, lineA, lineB)
        if L.lnBlock(lineA) || L.lnBlock(lineB), return; end
        ux = (bx - ax) / dist; uy = (by - ay) / dist;
        % The whole width of the body must pass, not just its centre.
        for side = [-15 0 15]
            if crossesSolid(L, ax - uy * side - ux, ay + ux * side - uy, ...
                    bx - uy * side + ux, by + ux * side + uy)
                return;
            end
        end
        f = wd_sector(L, ax - ux, ay - uy);
        to = wd_sector(L, bx + ux, by + uy);
        if f == to || ~any([L.lnSecA(lineA), L.lnSecB(lineA)] == f) ...
                || ~any([L.lnSecA(lineB), L.lnSecB(lineB)] == to)
            return;
        end
        key = sprintf('%d_%d_%d', f, to, round(dist));
        if isKey(seen, key), return; end
        seen(key) = true;
        m = arrayfun(@(w) wd_sector(L, ax + ux * w, ay + uy * w), 2:4:dist - 1);
        stones(end + 1) = struct('from', f, 'to', to, 'between', setdiff(m, [f to]), ...
            'roundVia', [], 'drop', fallWhileCrossing(dist)); %#ok<AGROW>
    end
end

function h = fallWhileCrossing(gap)
% The body rests on the ledge until it has fully left it, so only the part of the gap
% wider than the body is in the air. A run covers 583/35 units a tic. As in wd_move, a
% fall drops nothing in its first tic, then 2 units, then one more each tic after that.
tics = ceil(max(0, gap - 32) / (583 / 35));
h = sum(2:tics) * (tics > 1);
end

function tf = crossesSolid(L, ax, ay, bx, by)
mx = bx - ax; my = by - ay;
qx = L.lnX1 - ax; qy = L.lnY1 - ay;
den = mx * L.lnDY - my * L.lnDX;
s = (qx .* L.lnDY - qy .* L.lnDX) ./ den;
u = (qx * my - qy * mx) ./ den;
tf = any(L.lnBlock & den ~= 0 & s > 1e-3 & s < 1 - 1e-3 & u >= 0 & u <= 1);
end

function [tf, q] = pressable(L, k, reached)
%PRESSABLE  Can a player in a reached sector press line K? Follows wd_specials' pressUse.
%   Q is a spot to press it from, facing the line.
RANGE = 64; RADIUS = 16;
tf = false; q = [];
midX = L.lnX1 + L.lnDX / 2;
midY = L.lnY1 + L.lnDY / 2;
lengths = sqrt(L.lnLen2);
near = find(hypot(midX - midX(k), midY - midY(k)) <= RANGE + RADIUS + (lengths + lengths(k)) / 2 ...
    & (reached(L.lnSecA) | reachedB(reached, L.lnSecB)));
for along = [0.25 0.5 0.75]
    tx = L.lnX1(k) + along * L.lnDX(k);
    ty = L.lnY1(k) + along * L.lnDY(k);
    for j = near'
        t = max(0, min(1, ((tx - L.lnX1(j)) * L.lnDX(j) + (ty - L.lnY1(j)) * L.lnDY(j)) / L.lnLen2(j)));
        cx = L.lnX1(j) + t * L.lnDX(j);
        cy = L.lnY1(j) + t * L.lnDY(j);
        for side = [-1 1]
            px = cx + side * RADIUS * L.lnDY(j) / lengths(j);
            py = cy - side * RADIUS * L.lnDX(j) / lengths(j);
            onFront = (px - L.lnX1(k)) * L.lnDY(k) - (py - L.lnY1(k)) * L.lnDX(k) > 0;
            if onFront && hypot(tx - px, ty - py) <= RANGE && reached(wd_sector(L, px, py)) ...
                    && rayReaches(L, k, px, py, tx, ty)
                tf = true;
                q = struct('x', px, 'y', py, 'ang', atan2(ty - py, tx - px));
                q.z = L.secFloor(wd_sector(L, px, py)) + 41;
                return;
            end
        end
    end
end
end

function tf = rayReaches(L, k, px, py, tx, ty)
dx = tx - px; dy = ty - py;
ax = L.lnX1 - px; ay = L.lnY1 - py;
den = dx * L.lnDY - dy * L.lnDX;
along = (ax .* L.lnDY - ay .* L.lnDX) ./ den;
across = (ax * dy - ay * dx) ./ den;
hit = find(den ~= 0 & along >= 0 & along <= 1 & across >= 0 & across <= 1);
[~, order] = sort(along(hit));
tf = false;
for ln = hit(order)'
    if ln == k, tf = true; return; end
    if L.lnSpecial(ln) ~= 0 || L.lnSecB(ln) == 0 || L.lnGap(ln) <= 0, return; end
end
end

function ok = canTouch(L, x, y, sec, reached, floorLow, floorHigh)
% Items are picked up by touch: within 36 units along each axis, up to 56 units above
% the feet and 8 below. The square reaches further across a diagonal ledge than a
% circle would, and E1M7's yellow key needs that. Spots are tried on a coarse grid.
ok = reached(sec);
if ok, return; end
reachX = L.lnX1 + L.lnDX / 2 - x;
reachY = L.lnY1 + L.lnDY / 2 - y;
nearby = find(hypot(reachX, reachY) < 60 + sqrt(L.lnLen2) / 2);
maxFloor = floorLow(L.lnSecA(nearby));
two = L.lnSecB(nearby) > 0;
maxFloor(two) = max(maxFloor(two), floorLow(L.lnSecB(nearby(two))));
for dx = -35:5:35
    for dy = -35:5:35
        px = x + dx; py = y + dy;
        s = wd_sector(L, px, py);
        if ~reached(s) || floorLow(sec) - floorHigh(s) > 56 || floorHigh(sec) - floorLow(s) < -8
            continue;
        end
        t = max(0, min(1, ((px - L.lnX1(nearby)) .* L.lnDX(nearby) + (py - L.lnY1(nearby)) .* L.lnDY(nearby)) ./ L.lnLen2(nearby)));
        d = hypot(L.lnX1(nearby) + t .* L.lnDX(nearby) - px, L.lnY1(nearby) + t .* L.lnDY(nearby) - py);
        wall = L.lnBlock(nearby) | maxFloor - floorHigh(s) > 24;
        if ~any(d < 16 & wall)
            ok = true;
            return;
        end
    end
end
end

function v = secOr(values, sectors, default)
v = default * ones(size(sectors));
v(sectors > 0) = values(sectors(sectors > 0));
end

function r = reachedB(reached, b)
r = false(size(b));
r(b > 0) = reached(b(b > 0));
end
