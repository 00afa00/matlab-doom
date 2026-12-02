function wd_gametest()
%WD_GAMETEST  Animation, lights, infighting, skills, menus, level-end screen, map, saves.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
wad = fullfile(here, '..', '..', 'wad', 'freedoom1.wad');

testAnimation(wad);
testLights(wad);
testLightLines(wad);
testInfighting(wad);
testSkills(wad);
testCounters(wad);
testIntermission(wad, here);
testAutomap(wad, here);
testMenu(wad, here);
testSaves(wad);
testWholeGame(wad, here);
disp('gametest OK');
end

%% ======================= helpers =======================
function maps = allMaps()
maps = {};
for e = 1:4
    for m = 1:9
        maps{end + 1} = sprintf('E%dM%d', e, m); %#ok<AGROW>
    end
end
end

function L = firstMapWhere(wad, test)
for m = allMaps()
    L = wd_loadwad(wad, m{1});
    if test(L), return; end
end
error('wd_gametest:map', 'No map has what this test needs.');
end

function p = playerOn(L)
p.x = L.startX; p.y = L.startY; p.ang = L.startAng;
p.z = L.secFloor(wd_sector(L, p.x, p.y)) + 41;
[~, ~, p] = wd_combat(L, wd_newworld(), p, 'init');
p.invuln = inf;
end

function act = idle()
act = struct('tics', 1, 'fire', false, 'slot', 0, 'moving', false);
end

function L = onlyThese(L, rows)
% Removes every other monster, so that a test sees only what it set up.
others = L.things.mon > 0;
others(rows) = false;
L.things.mon(others) = 0;
L.things.st(others) = 0;
L.things.solid(others) = false;
end

%% ======================= animation =======================
function testAnimation(wad)
L = firstMapWhere(wad, @(M) ~isempty(M.flatAnim) && ~isempty(M.texAnim));
seq = L.flatAnim{1};
assert(numel(seq) >= 2);
L1 = wd_anim('tick', L, L.info.animTics - 1);
assert(isequal(L1.flatFrame, L.flatFrame), 'pictures changed too early');
L1 = wd_anim('tick', L1, 1);
assert(L1.flatFrame(seq(1)) == seq(2), 'flat did not move to its next picture');
L2 = wd_anim('tick', L, L.info.animTics * numel(seq));
assert(L2.flatFrame(seq(1)) == seq(1), 'flat did not come back to its first picture');
s = L.texAnim{1};
L3 = wd_anim('tick', L, L.info.animTics);
assert(L3.texFrame(s(1)) == s(2), 'texture did not move to its next picture');
fprintf('animation: %s has %d flat and %d texture sequences\n', L.mapName, numel(L.flatAnim), numel(L.texAnim));

% The picture on screen really changes. Look down at a floor of the animated flat.
sec = find(ismember(L.secFloorPic, seq), 1);
assert(~isempty(sec), 'no sector uses the animated flat');
ln = find(L.lnSecA == sec, 1);
cam = struct('x', L.lnX1(ln) + 40 * L.lnDY(ln) / sqrt(L.lnLen2(ln)), ...
    'y', L.lnY1(ln) - 40 * L.lnDX(ln) / sqrt(L.lnLen2(ln)), 'z', L.secFloor(sec) + 41, 'ang', 0);
assert(~isequal(wd_render(L, cam, 320, 168), wd_render(wd_anim('tick', L, L.info.animTics), cam, 320, 168)), ...
    'animating a flat did not change the picture');

% Scrolling walls move one unit a tic, and only on the line's front side.
M = firstMapWhere(wad, @(M) ~isempty(M.scrollSegs));
before = M.sgU0(M.scrollSegs);
M2 = wd_anim('tick', M, 5);
assert(all(M2.sgU0(M.scrollSegs) == before + 5), 'wall did not scroll');
others = true(size(M.sgU0));
others(M.scrollSegs) = false;
assert(isequal(M2.sgU0(others), M.sgU0(others)), 'other walls scrolled');
fprintf('scrolling: %s has %d scrolling wall pieces\n', M.mapName, numel(M.scrollSegs));
end

%% ======================= lights =======================
function testLights(wad)
seen = false(1, 4);
for m = allMaps()
    L = wd_loadwad(wad, m{1});
    A = L.lights;
    if isempty(A.sec), continue; end
    base = L.secLight;
    M = L;
    history = zeros(numel(A.sec), 400);
    state = rng;
    for t = 1:400
        M = wd_anim('tick', M, 1);
        history(:, t) = M.secLight(A.sec);
    end
    after = rng;
    assert(isequal(state.State, after.State), 'lights used the game''s random numbers');
    for k = 1:numel(A.sec)
        h = history(k, :);
        % Every effect stays between its own two limits.
        assert(all(h >= min(A.low(k), A.high(k)) - 8 & h <= max(A.low(k), A.high(k)) + 8), '%s: light %d left its range', m{1}, k);
        if A.high(k) > A.low(k) + 16    % as in Doom, a glow this small settles in one step
            assert(numel(unique(h)) >= 2, '%s: light %d of kind %d never changed', m{1}, k, A.kind(k));
        end
        seen(A.kind(k)) = true;
    end
    % Sectors with no effect keep their light.
    % A blink rests between changes. It must not flicker every tic.
    for k = find(A.kind == 1 & A.high > A.low)'
        changes = find(diff(history(k, :)) ~= 0);
        assert(numel(changes) < 200, '%s: blink light %d flickers: %d changes', m{1}, k, numel(changes));
        assert(numel(changes) < 2 || max(diff(changes)) > 7, '%s: blink light %d never rests', m{1}, k);
    end
    still = true(size(base));
    still(A.sec) = false;
    assert(isequal(M.secLight(still), base(still)), '%s: a plain sector changed light', m{1});
    if all(seen), break; end
end
fprintf('lights: kinds found blink %d, strobe %d, glow %d, flicker %d\n', seen);
assert(all(seen), 'not every kind of light was found');
end

function testLightLines(wad)
L = wd_loadwad(wad, 'E1M1');
W = wd_newworld();
p = playerOn(L);
tagged = find(L.secTag > 0, 1);
ln = find(L.lnSpecial == 0, 1);
L.lnTag(ln) = L.secTag(tagged);
others = unique([L.lnSecB(L.lnSecA == tagged); L.lnSecA(L.lnSecB == tagged)]);
others(others == 0 | others == tagged) = [];
around = L.secLight(others);
assert(~isempty(around), 'the test sector has no neighbours');
checks = {13 255; 81 255; 138 255; 35 35; 79 35; 139 35; 12 max(around); 80 max(around); ...
    104 min([around; 100])};
for k = 1:size(checks, 1)
    L.lnSpecial(ln) = checks{k, 1};
    L.secLight(tagged) = 100;
    [M, ~, ~] = wd_specials('activate', L, W, p, ln);
    assert(M.secLight(tagged) == checks{k, 2}, 'line %d set light %d', checks{k, 1}, M.secLight(tagged));
    assert((M.lnSpecial(ln) == 0) == L.info.lines(checks{k, 1} + 1).once, 'line %d used up wrongly', checks{k, 1});
end
L.lnSpecial(ln) = 17;
before = numel(L.lights.sec);
M = wd_specials('activate', L, W, p, ln);
assert(numel(M.lights.sec) > before, 'strobe line added no effect');
disp('light lines: set, dim and strobe work');
end

%% ======================= infighting =======================
function testInfighting(wad)
rng(7);
L = wd_loadwad(wad, 'E1M1');
W = wd_newworld();
p = playerOn(L);
T = L.things;
zombie = find(T.type == 3004, 1);
imp = find(T.type == 3001, 1);
if isempty(imp), imp = find(T.type == 9, 1); end
L = onlyThese(L, [zombie imp]);
T = L.things;
% Side by side in the start room, with the player standing behind them.
T.x(zombie) = p.x + 64; T.y(zombie) = p.y;
T.x(imp) = p.x + 64 + 48; T.y(imp) = p.y;
T.sec([zombie imp]) = wd_sector(L, p.x + 64, p.y);
T.hp(imp) = 400;
L.things = T;

% The zombie's missile hits the other monster, as if it had missed the player.
M = L.missiles;
M.x(1, 1) = T.x(imp) - 30; M.y(1, 1) = T.y(imp); M.z(1, 1) = L.secFloor(T.sec(imp)) + 30;
M.vx(1, 1) = 10; M.vy(1, 1) = 0; M.vz(1, 1) = 0; M.ang(1, 1) = 0;
M.owner(1, 1) = T.uid(zombie); M.kind(1, 1) = 1;
M.spr(1, 1) = L.sprId('BAL1'); M.fr(1, 1) = 1; M.st(1, 1) = 1; M.tic(1, 1) = 4; M.idx(1, 1) = 1;
M.sec(1, 1) = T.sec(imp);
L.missiles = M;
hpBefore = L.things.hp(imp);
for t = 1:10
    [L, W, p] = wd_combat(L, W, p, 'tick', idle());
    if L.things.hp(imp) < hpBefore, break; end
end
assert(L.things.hp(imp) < hpBefore, 'the missile did not hurt the monster');
assert(L.things.target(imp) == L.things.uid(zombie), 'the monster did not turn on its attacker');
assert(L.things.threshold(imp) > 0, 'the monster has no reason to stay angry');
disp('infighting: a monster hit by another turns on it');

% A hit from the player does not win it back while the fight is fresh.
M = L.missiles;
M.x(1, 1) = L.things.x(imp) - 30; M.y(1, 1) = L.things.y(imp); M.z(1, 1) = L.secFloor(L.things.sec(imp)) + 30;
M.vx(1, 1) = 10; M.vy(1, 1) = 0; M.vz(1, 1) = 0; M.ang(1, 1) = 0;
M.owner(1, 1) = 0; M.kind(1, 1) = 1;
M.spr(1, 1) = L.sprId('BAL1'); M.fr(1, 1) = 1; M.st(1, 1) = 1; M.tic(1, 1) = 4; M.idx(1, 1) = 1;
M.sec(1, 1) = L.things.sec(imp);
L.missiles = M;
hpBefore = L.things.hp(imp);
for t = 1:6
    [L, W, p] = wd_combat(L, W, p, 'tick', idle());
    if L.things.hp(imp) < hpBefore, break; end
end
assert(L.things.hp(imp) < hpBefore, 'the player''s missile missed');
assert(L.things.target(imp) == L.things.uid(zombie), 'the player took over the fight too soon');

% They fight until one dies, and the winner then forgets the enemy.
L.things.hp(zombie) = 20;
for t = 1:3000
    [L, W, p] = wd_combat(L, W, p, 'tick', idle());
    if L.things.hp(zombie) <= 0, break; end
end
assert(L.things.hp(zombie) <= 0, 'the monster never killed its enemy');
fightTics = t;
for t = 1:200
    [L, W, p] = wd_combat(L, W, p, 'tick', idle());
end
assert(L.things.target(imp) == 0, 'the winner kept chasing a corpse');
fprintf('infighting: the enemy died after %d tics, and the winner forgot it\n', fightTics);
end

%% ======================= skills =======================
function testSkills(wad)
n = zeros(1, 5);
for s = 1:5
    L = wd_loadwad(wad, 'E1M3', {}, s);
    assert(L.skill == s);
    n(s) = sum(L.things.mon > 0 & L.things.type ~= L.info.barrelType);
end
fprintf('skills: E1M3 monsters on skills 1 to 5: %d %d %d %d %d\n', n);
assert(n(1) == n(2) && n(4) == n(5), 'skills that share a setting differ');
assert(n(4) >= n(3) && n(3) >= n(1) && n(4) > n(1), 'harder skills should not have fewer monsters');

% Half damage on the easiest skill.
hpAfter = zeros(1, 2);
for k = 1:2
    L = wd_loadwad(wad, 'E1M1', {}, 1 + (k - 1) * 2);
    W = wd_newworld();
    p = playerOn(L);
    p.invuln = 0;
    W.crushDamage = 40;
    [~, ~, p] = wd_combat(L, W, p, 'tick', idle());
    hpAfter(k) = p.hp;
end
assert(hpAfter(1) == 80 && hpAfter(2) == 60, 'damage %d %d', hpAfter);

% Double ammo on the easiest and hardest skills.
got = zeros(1, 3);
skills = [1 3 5];
for k = 1:3
    L = wd_loadwad(wad, 'E1M1', {}, skills(k));
    W = wd_newworld();
    p = playerOn(L);
    clip = find(L.things.type == 2007, 1);
    if isempty(clip)
        clip = find(L.things.item > 0, 1);
        L.things.item(clip) = find(L.info.itemTypes == 2007, 1);
    end
    L.things.x(clip) = p.x; L.things.y(clip) = p.y; L.things.sec(clip) = wd_sector(L, p.x, p.y);
    p.ammo(1) = 0;
    [~, ~, p] = wd_combat(L, W, p, 'tick', idle());
    got(k) = p.ammo(1);
end
assert(isequal(got, [20 10 20]), 'clips gave %d %d %d', got);

% On the hardest skill the dead come back.
rng(3);
L = wd_loadwad(wad, 'E1M1', {}, 5);
W = wd_newworld();
p = playerOn(L);
z = find(L.things.type == 3004, 1);
L = onlyThese(L, z);
L.things.hp(z) = 0; L.things.st(z) = 7; L.things.tic(z) = inf; L.things.solid(z) = false;
L.things.x(z) = L.things.x(z) + 16;
L.things.moveCount(z) = 12 * 35;
for t = 1:30000
    [L, W, p] = wd_combat(L, W, p, 'tick', idle());
    if L.things.hp(z) > 0, break; end
end
assert(L.things.hp(z) == L.info.mon(L.things.mon(z)).hp, 'the corpse did not come back');
assert(L.things.solid(z), 'a monster that came back has no body');
assert(L.things.x(z) == L.things.spawnX(z), 'a monster came back where it died');
fprintf('skills: on nightmare a corpse rose after %d more tics\n', t);
end

%% ======================= counters =======================
function testCounters(wad)
L = firstMapWhere(wad, @(M) M.totals(3) > 0);
W = wd_newworld();
p = playerOn(L);
assert(p.secrets == 0 && p.items == 0);
s = find(L.secSpecial == L.info.secretSpecial, 1);
ln = find(L.lnSecA == s, 1);
% A spot just inside the sector, on its floor.
inside = 3;
len = sqrt(L.lnLen2(ln));
x = L.lnX1(ln) + L.lnDX(ln) / 2 + inside * L.lnDY(ln) / len;
y = L.lnY1(ln) + L.lnDY(ln) / 2 - inside * L.lnDX(ln) / len;
assert(wd_sector(L, x, y) == s, 'the test spot is not in the secret sector');
p.x = x; p.y = y; p.z = L.secFloor(s) + 41;
[L, W, p] = wd_combat(L, W, p, 'tick', idle());
assert(p.secrets == 1, 'a secret was not counted');
[L, W, p] = wd_combat(L, W, p, 'tick', idle());
assert(p.secrets == 1, 'a secret was counted twice');
assert(L.totals(3) >= 1);
fprintf('counters: %s has %d monsters, %d items, %d secrets\n', L.mapName, L.totals);

% Lost souls are not kills, on the total or when they die.
Q = firstMapWhere(wad, @(Q) any(Q.things.type == Q.info.lostSoulType));
isKill = Q.things.mon > 0 & Q.things.type ~= Q.info.barrelType & Q.things.type ~= Q.info.lostSoulType;
assert(Q.totals(1) == sum(isKill), 'lost souls were counted in the total');

% A computer map counts as an item and turns on the full map.
M = firstMapWhere(wad, @(Q) any(Q.things.type == 2026));
W2 = wd_newworld();
p2 = playerOn(M);
c = find(M.things.type == 2026, 1);
M.things.x(c) = p2.x; M.things.y(c) = p2.y; M.things.sec(c) = wd_sector(M, p2.x, p2.y);
assert(~W2.allMap);
[~, W2, p2] = wd_combat(M, W2, p2, 'tick', idle());
assert(W2.allMap, 'the computer map did not work');
assert(p2.items >= 1, 'the computer map did not count as an item');
disp('counters: secrets, items and the computer map work');
end

%% ======================= level-end screen =======================
function testIntermission(wad, here)
S = wd_loadpics(wad);
tally = struct('map', 'E1M1', 'next', 'E1M2', 'kills', 7, 'totalKills', 14, 'items', 3, 'totalItems', 4, ...
    'secrets', 0, 'totalSecrets', 0, 'time', 125, 'par', 30, 'stage', 1, 't', 0);
[start, done] = wd_intermission(tally, S.pics);
assert(~done, 'finished before counting');
tally.t = 20;
[middle, done] = wd_intermission(tally, S.pics);
assert(~done);
assert(~isequal(start, middle), 'the numbers did not count up');
tally.t = inf;
[final, done] = wd_intermission(tally, S.pics);
assert(done, 'not finished at the end');
tally.stage = 2;
entering = wd_intermission(tally, S.pics);
assert(~isequal(final, entering), 'the next level page looks the same');
L = wd_loadwad(wad, 'E1M1');
imwrite(final, L.palette, fullfile(here, 'game_tally.png'));
imwrite(entering, L.palette, fullfile(here, 'game_entering.png'));

% No par on the fourth episode, and its background exists under another name.
tally.map = 'E4M1'; tally.par = NaN; tally.stage = 1;
[e4, done] = wd_intermission(tally, S.pics);
assert(done && any(e4(:) > 0), 'the fourth episode screen failed');

% A level with no secrets shows 100 percent, the same as one with all of them found.
tally = struct('map', 'E1M1', 'next', 'E1M2', 'kills', 0, 'totalKills', 1, 'items', 0, 'totalItems', 1, ...
    'secrets', 0, 'totalSecrets', 0, 'time', 0, 'par', 0, 'stage', 1, 't', inf);
none = wd_intermission(tally, S.pics);
tally.secrets = 2; tally.totalSecrets = 2;
assert(isequal(none, wd_intermission(tally, S.pics)), 'no secrets should count as all of them');
disp('level end: results count up, then the next level is named');
end

%% ======================= map screen =======================
function testAutomap(wad, here)
L = wd_loadwad(wad, 'E1M1');
p = playerOn(L);
blank = wd_automap(L, p, 320, 168, 4, false);
assert(any(blank(:) == 209), 'the player arrow is missing');
assert(sum(blank(:) > 0 & blank(:) ~= 209) == 0, 'unseen lines were drawn');

[~, st] = wd_render(L, p, 320, 168);
L.lnSeen(L.sgLine(st.seenSegs)) = true;
assert(any(L.lnSeen));
seenMap = wd_automap(L, p, 320, 168, 4, false);
assert(sum(seenMap(:) == 176) > 50, 'seen walls were not drawn');
assert(~any(seenMap(:) == 99), 'unseen lines were drawn without the power-up');

full = wd_automap(L, p, 320, 168, 4, true);
assert(any(full(:) == 99), 'the power-up did not show unseen lines');

far = wd_automap(L, p, 320, 168, 32, true);
assert(any(far(:) > 0) && ~isequal(far, full), 'zoom had no effect');
imwrite(wd_hud(full, L, p, [false false false], false), L.palette, fullfile(here, 'game_map.png'));
fprintf('map screen: %d of %d lines seen from the start\n', sum(L.lnSeen), numel(L.lnSeen));
end

%% ======================= menu =======================
function testMenu(wad, here)
S = wd_loadpics(wad);
ctx = struct('canSave', false, 'episodes', [1 2 3 4], 'slots', {repmat({''}, 1, 6)});
M = wd_menu('new');
assert(strcmp(M.page, 'main') && M.item == 1);
[M, a] = wd_menu('key', M, 'uparrow', ctx);
assert(M.item == 4 && ~isempty(a.sound), 'the menu does not wrap upwards');
[M, ~] = wd_menu('key', M, 'downarrow', ctx);
assert(M.item == 1, 'the menu does not wrap downwards');

% Saving is refused when there is no game.
M.item = 3;
[M, a] = wd_menu('key', M, 'return', ctx);
assert(strcmp(M.page, 'main') && ~isempty(M.note) && strcmp(a.do, ''), 'saving should be refused');
ctx.canSave = true;
[M, ~] = wd_menu('key', M, 'return', ctx);
assert(strcmp(M.page, 'save') && isempty(M.note));
[M, a] = wd_menu('key', M, 'return', ctx);
assert(strcmp(a.do, 'save') && a.slot == 1);
[M, a] = wd_menu('key', M, 'escape', ctx);
assert(strcmp(M.page, 'main') && isempty(a.do), 'Esc should go back a page');

% An empty slot cannot be loaded, a full one can.
M.item = 2;
[M, ~] = wd_menu('key', M, 'return', ctx);
assert(strcmp(M.page, 'load'));
[M, a] = wd_menu('key', M, 'return', ctx);
assert(isempty(a.do) && ~isempty(M.note), 'an empty slot was loaded');
ctx.slots{1} = 'E1M1  01.01 12:00';
[M, a] = wd_menu('key', M, 'return', ctx);
assert(strcmp(a.do, 'load') && a.slot == 1);

% New game: episode two, then the fourth skill.
M = wd_menu('new');
[M, ~] = wd_menu('key', M, 'return', ctx);
assert(strcmp(M.page, 'episode'));
[M, ~] = wd_menu('key', M, 'downarrow', ctx);
[M, ~] = wd_menu('key', M, 'return', ctx);
assert(strcmp(M.page, 'skill') && M.item == 3, 'the skill menu should start on the middle one');
[M, ~] = wd_menu('key', M, 'downarrow', ctx);
[~, a] = wd_menu('key', M, 'return', ctx);
assert(strcmp(a.do, 'new') && a.episode == 2 && a.skill == 4);

% A WAD without episodes goes straight to the skills.
ctx2 = ctx;
ctx2.episodes = [];
M = wd_menu('new');
[M, ~] = wd_menu('key', M, 'return', ctx2);
assert(strcmp(M.page, 'skill'));
[~, a] = wd_menu('key', M, 'return', ctx2);
assert(a.episode == 0);

% Quitting and closing.
M = wd_menu('new');
M.item = 4;
[~, a] = wd_menu('key', M, 'return', ctx);
assert(strcmp(a.do, 'quit'));
[~, a] = wd_menu('key', wd_menu('new'), 'escape', ctx);
assert(strcmp(a.do, 'close'));

% Every page draws something different, and the skull blinks.
L = wd_loadwad(wad, 'E1M1');
pages = {'main', 'episode', 'skill', 'load', 'save'};
blank = zeros(200, 320, 'uint8');
last = blank;
for k = 1:numel(pages)
    M = wd_menu('new');
    M.page = pages{k};
    FB = wd_menu('draw', M, blank, S.pics, ctx);
    assert(any(FB(:) > 0) && ~isequal(FB, last), 'page %s drew nothing new', pages{k});
    last = FB;
    imwrite(FB, L.palette, fullfile(here, sprintf('game_menu_%s.png', pages{k})));
end
M = wd_menu('new');
M.tic = 8;
assert(~isequal(wd_menu('draw', wd_menu('new'), blank, S.pics, ctx), wd_menu('draw', M, blank, S.pics, ctx)), ...
    'the skull does not blink');
disp('menu: moving, new game, load and save choices, refusals and drawing work');
end

%% ======================= saves =======================
function testSaves(wad)
dirName = tempname;
assert(all(cellfun(@isempty, wd_savegame('list', dirName))), 'a new folder has saves');

rng(5);
L = wd_loadwad(wad, 'E1M1', {}, 4);
W = wd_newworld();
p = playerOn(L);
in = struct('fwd', 1, 'strafe', 0, 'turn', 0, 'run', 0);
for t = 1:40
    p = wd_move(L, p, in, 1/35);
    L = wd_anim('tick', L, 1);
    [L, W] = wd_specials('tick', L, W, p, 1/35);
    [L, W, p] = wd_combat(L, W, p, 'tick', idle());
end
L.things.hp(1) = 1;
L.secFloor(3) = L.secFloor(3) - 1;
L = wd_linegeom(L);
L.lnSeen(1:10) = true;
L.flatFrame(1) = numel(L.flatFrame);
W.keys(2) = true;
p.ammo(1) = 17;
W.sfx = {'DSPISTOL', [], []};

wd_savegame('save', dirName, 2, L, W, p, 'E1M1', 4, wad);
slots = wd_savegame('list', dirName);
assert(isempty(slots{1}) && contains(slots{2}, 'E1M1'), 'the slot list is wrong');

[L0, L2, W2, p2, map, skill] = wd_savegame('load', dirName, 2, wad);
assert(strcmp(map, 'E1M1') && skill == 4, 'map or skill not restored');
assert(isequaln(L2.things, L.things), 'things not restored');
assert(isequal(L2.secFloor, L.secFloor) && isequal(L2.lnGap, L.lnGap), 'sector heights not restored');
assert(isequal(L2.lnSeen, L.lnSeen) && isequal(L2.flatFrame, L.flatFrame), 'map or pictures not restored');
assert(isequaln(p2, p), 'player not restored');
assert(W2.keys(2) && isempty(W2.sfx), 'level state not restored');
assert(L0.secFloor(3) == L2.secFloor(3) + 1, 'the restart copy should be the untouched level');
assert(L0.skill == 4);
assert(isequal(wd_render(L, p, 320, 168), wd_render(L2, p2, 320, 168)), 'the loaded view looks different');

% It goes on playing the same from there.
rng(9);
[A, ~, pa] = wd_combat(L, W, p, 'tick', idle());
rng(9);
[B, ~, pb] = wd_combat(L2, W2, p2, 'tick', idle());
assert(isequaln(A.things, B.things) && isequaln(pa, pb), 'the game runs differently after loading');

% A save from another WAD is refused.
other = fullfile(tempname, 'other.wad');
threw = false;
try
    wd_savegame('load', dirName, 2, other);
catch err
    threw = strcmp(err.identifier, 'wd_savegame:wad');
end
assert(threw, 'a save was accepted for another WAD');

% A damaged file does not break the slot list.
fid = fopen(fullfile(dirName, 'slot3.mat'), 'w');
fwrite(fid, 'not a save');
fclose(fid);
slots = wd_savegame('list', dirName);
assert(strcmp(slots{3}, 'UNREADABLE SAVE'), 'a damaged slot was not marked');
rmdir(dirName, 's');
disp('saves: everything comes back, and the game runs the same after loading');
end

%% ======================= the whole game, by key presses =======================
function testWholeGame(wad, here)
saveDir = fullfile(tempdir, 'wd_savetest');
if isfolder(saveDir), rmdir(saveDir, 's'); end

% Title screen.
r = doomwad('', wad, 3, 0, cell(0, 2));
assert(strcmp(r.screen, 'title') && ~r.menuOpen, 'the game did not open on the title');
assert(any(r.lastFrame(:) > 0), 'the title is blank');
imwrite(r.lastFrame, paletteOf(wad), fullfile(here, 'game_title.png'));

% Any key opens the menu, and Esc closes it again.
r = doomwad('', wad, 6, 0, {2 'space'});
assert(r.menuOpen && strcmp(r.page, 'main'), 'a key did not open the menu');
r = doomwad('', wad, 6, 0, {2 'space'; 4 'escape'});
assert(~r.menuOpen && strcmp(r.screen, 'title'), 'Esc did not close the menu');

% New game: second episode, fourth skill.
script = {2 'space'; 3 'return'; 4 'downarrow'; 5 'return'; 6 'downarrow'; 7 'return'};
r = doomwad('', wad, 14, 0, script);
assert(strcmp(r.screen, 'game') && ~r.menuOpen, 'the new game did not start');
assert(strcmp(r.map, 'E2M1') && r.skill == 4, 'wrong map or skill: %s %d', r.map, r.skill);
assert(r.seenLines > 0, 'the view marked nothing on the map');
imwrite(r.lastFrame, paletteOf(wad), fullfile(here, 'game_start.png'));

% The mouse turns the player, the right way.
r0 = doomwad('E1M1', wad, 6, 0, cell(0, 2));
r = doomwad('E1M1', wad, 6, 0, {3 'mouse:50'});
assert(abs((r0.ang - r.ang) - 50 * 0.004) < 1e-9, 'the mouse turned %.4f', r0.ang - r.ang);

% Rockets and cells sit on their own rows of the status bar.
L = wd_loadwad(wad, 'E1M1');
p = playerOn(L);
p.ammo = [0 0 0 0];
empty = wd_hud(zeros(168, 320, 'uint8'), L, p, false(1, 3));
p.ammo(3) = 7;
rocket = wd_hud(zeros(168, 320, 'uint8'), L, p, false(1, 3));
[rows, ~] = find(rocket ~= empty);
assert(min(rows) >= 185 && max(rows) <= 190, 'rockets were drawn on rows %d to %d', min(rows), max(rows));

% The map screen opens and closes, and hides the gun.
r = doomwad('E1M1', wad, 8, 0, {3 'tab'});
assert(r.automap, 'Tab did not open the map');
imwrite(r.lastFrame, paletteOf(wad), fullfile(here, 'game_map_ingame.png'));
r = doomwad('E1M1', wad, 8, 0, {3 'h'; 5 'h'});
assert(~r.automap, 'H did not close the map');

% The menu pauses the game.
r = doomwad('E1M1', wad, 40, 0, {5 'escape'});
assert(r.menuOpen && r.levelTics < 8, 'the game ran under the menu: %d tics', r.levelTics);
r = doomwad('E1M1', wad, 40, 0, {5 'escape'; 7 'escape'});
assert(~r.menuOpen && r.levelTics > 30, 'the game did not continue after the menu');

% Saving, then loading from the title screen in a new start of the game.
script = {3 'mouse:75'; 6 'escape'; 7 'downarrow'; 8 'downarrow'; 9 'return'; 10 'downarrow'; 11 'return'};
saved = doomwad('E1M3', wad, 14, 0, script);
assert(~saved.menuOpen, 'saving did not close the menu');
assert(isfile(fullfile(saveDir, 'slot2.mat')), 'no save file was written');
script = {2 'space'; 3 'downarrow'; 4 'return'; 5 'downarrow'; 6 'return'};
loaded = doomwad('', wad, 10, 0, script);
assert(strcmp(loaded.screen, 'game') && strcmp(loaded.map, 'E1M3'), 'loading did not start the level');
assert(abs(loaded.ang - saved.ang) < 1e-9, 'loading did not restore the player');

% Finishing a level: results, the next level's name, then the level.
r = doomwad('E1M1', wad, 8, 0, {4 'exit:1'});
assert(r.betweenLevels && r.stage == 1, 'the results did not show');
imwrite(r.lastFrame, paletteOf(wad), fullfile(here, 'game_tally_ingame.png'));
script = {4 'exit:1'; 6 'space'; 8 'space'};
r = doomwad('E1M1', wad, 11, 0, script);
assert(r.betweenLevels && r.stage == 2, 'the next level was not named');
script = {4 'exit:1'; 6 'space'; 8 'space'; 10 'space'};
r = doomwad('E1M1', wad, 13, 0, script);
assert(~r.betweenLevels && strcmp(r.map, 'E1M2') && r.levelsDone == 1, 'the next level did not start');

% The secret exit goes to the secret level. The skill stays.
script = {2 'space'; 3 'return'; 4 'return'; 5 'downarrow'; 6 'return'; 8 'exit:2'; 10 'space'; 12 'space'; 14 'space'};
r = doomwad('', wad, 17, 0, script);
assert(strcmp(r.map, 'E1M9') && r.skill == 4, 'secret exit gave %s, skill %d', r.map, r.skill);

% Numbers pressed on the results screen do not change the weapon on the next level.
script = {4 'exit:1'; 6 '1'; 7 'space'; 8 'space'; 10 'space'};
r = doomwad('E1M1', wad, 30, 0, script);
assert(strcmp(r.map, 'E1M2') && r.weapon == 3, 'map %s, weapon %d', r.map, r.weapon);

% Alt is not a key press: it does not open the menu from the title screen.
r = doomwad('', wad, 6, 0, {2 'alt'});
assert(~r.menuOpen, 'Alt opened the menu');

% Quitting from the menu ends the game.
script = {2 'space'; 3 'uparrow'; 4 'return'};
r = doomwad('', wad, 30, 0, script);
assert(r.frames == 4, 'quitting did not end the game: %d frames', r.frames);
rmdir(saveDir, 's');
disp('whole game: title, menu, new game, mouse, map, pause, save, load and level end work');
end

function pal = paletteOf(wad)
persistent cached
if isempty(cached)
    L = wd_loadwad(wad, 'E1M1');
    cached = L.palette;
end
pal = cached;
end
