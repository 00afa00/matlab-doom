function [L, W, p] = wd_specials(action, L, W, p, arg)
%WD_SPECIALS  What the map itself does: doors, lifts, floors, teleports, exits.
%
%   [L, W]    = wd_specials('use',   L, W, p)       player pressed use
%   [L, W, p] = wd_specials('cross', L, W, p, [oldX oldY])   player walked
%   [L, W]    = wd_specials('tick',  L, W, p, dt)   move sectors along
%   [L, W]    = wd_specials('shoot', L, W, [], ln)  a bullet hit line ln
%   [L, W]    = wd_specials('monsteruse', L, W, [], ln)  a monster pushed line ln
%   [L, W, p] = wd_specials('activate', L, W, p, ln)     run line ln directly
%   [L, W]    = wd_specials('boss',  L, W, [], name)     boss rule from wd_info
%
%   Which line does what is listed in wd_info. The world state W comes from
%   wd_newworld, which also describes a "mover", the thing that moves a sector.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

switch action
    case 'use'
        [L, W] = pressUse(L, W, p);
    case 'cross'
        [L, W, p] = crossLines(L, W, p, arg);
    case 'tick'
        [L, W] = moveSectors(L, W, p, arg);
    case 'shoot'
        if strcmp(ruleOf(L, arg).trigger, 'shoot')
            [L, W, p] = activate(L, W, p, arg, ruleOf(L, arg));
        end
    case 'monsteruse'
        % Monsters only open plain doors, never secret ones, and never close them.
        if L.lnSpecial(arg) == 1 && ~L.lnSecret(arg) && ~doorOpening(L, W, L.lnSecB(arg))
            [L, W, p] = activate(L, W, p, arg, ruleOf(L, arg));
        end
    case 'activate'
        [L, W, p] = activate(L, W, p, arg, ruleOf(L, arg));
    case 'boss'
        [L, W] = bossDied(L, W, arg);
    otherwise
        error('wd_specials:action', 'Unknown action %s.', action);
end
end

function rule = ruleOf(L, ln)
rule = L.info.lines(L.lnSpecial(ln) + 1);
end

%% ======================= triggers =======================
function [L, W] = pressUse(L, W, p)
RANGE = 64;
dx = RANGE * cos(p.ang);
dy = RANGE * sin(p.ang);
ax = L.lnX1 - p.x;
ay = L.lnY1 - p.y;
den = dx * L.lnDY - dy * L.lnDX;
along = (ax .* L.lnDY - ay .* L.lnDX) ./ den;
across = (ax * dy - ay * dx) ./ den;
hit = find(den ~= 0 & along >= 0 & along <= 1 & across >= 0 & across <= 1);
[~, order] = sort(along(hit));

for ln = hit(order)'
    if L.lnSpecial(ln) == 0
        if L.lnSecB(ln) == 0 || L.lnGap(ln) <= 0, return; end   % solid wall
        continue;                                               % open passage
    end
    % The first line with any special ends the search. Only its front side works.
    onFront = (p.x - L.lnX1(ln)) * L.lnDY(ln) - (p.y - L.lnY1(ln)) * L.lnDX(ln) > 0;
    rule = ruleOf(L, ln);
    if onFront && any(strcmp(rule.trigger, {'door', 'switch'}))
        [L, W] = activate(L, W, p, ln, rule);
    end
    return;
end
end

function [L, W, p] = crossLines(L, W, p, old)
if old(1) == p.x && old(2) == p.y, return; end
walkLines = find(L.info.isWalk(L.lnSpecial + 1));
[crossed, fromFront] = wd_crossed(L, old(1), old(2), p.x, p.y, walkLines);
for k = 1:numel(crossed)
    rule = ruleOf(L, crossed(k));
    % Stepping off a teleporter through its back must not send you back.
    if strcmp(rule.action, 'teleport') && ~fromFront(k), continue; end
    [L, W, p] = activate(L, W, p, crossed(k), rule);
end
end

%% ======================= actions =======================
function [L, W, p] = activate(L, W, p, ln, rule)
if rule.key > 0 && ~W.keys(rule.key)
    names = {'BLUE', 'YELLOW', 'RED'};
    W.msg = sprintf('YOU NEED A %s KEY', names{rule.key});
    W.msgT = 2.5;
    W = addSfx(W, 'DSNOWAY');
    return;
end

started = true;
switch rule.action
    case 'exit'
        W.exit = 1;
    case 'exit_secret'
        W.exit = 2;
    case 'teleport'
        dest = wd_teledest(L, L.lnTag(ln));
        if ~isempty(dest)
            p.x = dest(1); p.y = dest(2); p.ang = dest(3);
            p.z = L.secFloor(wd_sector(L, p.x, p.y)) + 41;
            W = addSfx(W, 'DSTELEPT');
        end
    case 'teleport_monster'
        return;                             % done in the monster's own move
    case 'stop'
        W = pauseLoopingMovers(L, W, L.lnTag(ln));
    case {'light_brightest', 'light_255', 'light_35', 'light_strobe', 'light_lowest'}
        L = changeLights(L, L.lnTag(ln), rule.action);
    otherwise
        [L, W, started] = startMovers(L, W, ln, rule);
end

% A one-shot switch is only used up if it did something. Other lines always are.
isSwitch = strcmp(rule.trigger, 'switch');
if (isSwitch && started) || strcmp(rule.trigger, 'shoot')
    [L, W] = flipSwitch(L, W, ln, ~rule.once);
    W = addSfx(W, 'DSSWTCHN', L.lnX1(ln) + L.lnDX(ln) / 2, L.lnY1(ln) + L.lnDY(ln) / 2);
end
if rule.once && (started || ~isSwitch)
    L.lnSpecial(ln) = 0;
end
end

function [L, W, started] = startMovers(L, W, ln, rule)
started = false;
if strcmp(rule.trigger, 'door')
    s = L.lnSecB(ln);                       % the door is behind the pressed line
    if s == 0, return; end
    m = find([W.movers.sec] == s, 1);
    if ~isempty(m)
        W.movers(m) = pressedAgain(L, W.movers(m), rule);
        started = true;
        return;
    end
    sectors = s;
else
    if L.lnTag(ln) == 0, return; end
    sectors = find(L.secTag == L.lnTag(ln))';
end

if strcmp(rule.action, 'stairs')
    for s = sectors
        before = numel(W.movers);
        W = buildStairs(L, W, s, rule);
        started = started || numel(W.movers) > before;
    end
    return;
end

for s = sectors
    m = find([W.movers.sec] == s, 1);
    if isempty(m)
        W = startOne(L, W, s, rule);
        [L, W] = changeFloor(L, W, s, ln, rule);
        started = true;
    elseif isinf(W.movers(m).timer)
        W.movers(m).timer = 0;              % a stopped crusher or platform resumes
        started = true;
    end
end
end

function L = changeLights(L, tag, action)
if tag == 0, return; end
sectors = find(L.secTag == tag)';
if strcmp(action, 'light_strobe')
    L = wd_anim('strobe', L, sectors);
    return;
end
for s = sectors
    neighbours = unique([L.lnSecB(L.lnSecA == s); L.lnSecA(L.lnSecB == s)]);
    neighbours(neighbours == 0 | neighbours == s) = [];
    near = L.secLight(neighbours);
    switch action
        case 'light_255'
            L.secLight(s) = 255;
        case 'light_35'
            L.secLight(s) = 35;
        case 'light_brightest'
            L.secLight(s) = max([near; 0]);
        case 'light_lowest'
            L.secLight(s) = min([near; L.secLight(s)]);
    end
end
end

function W = pauseLoopingMovers(L, W, tag)
tagged = find(L.secTag == tag);
for m = find(ismember([W.movers.sec], tagged) & [W.movers.loop])
    W.movers(m).timer = inf;
end
end

function tf = doorOpening(L, W, s)
m = find([W.movers.sec] == s, 1);
tf = ~isempty(m) && ~doorClosing(L, W.movers(m));
end

function tf = doorClosing(L, m)
tf = m.timer <= 0 && m.steps(1, 1) < L.secCeil(m.sec);
end

function m = pressedAgain(L, m, rule)
% Pressing a repeatable door reopens it if closing, and otherwise shuts it now.
if rule.once, return; end
if doorClosing(L, m)
    m.steps = m.plan;
else
    m.steps = m.plan(end, :);
end
m.timer = 0;
end

function W = startOne(L, W, s, rule)
fl = L.secFloor(s);
ce = L.secCeil(s);
[nearFloors, nearCeils] = around(L, s);
if isempty(nearCeils), nearCeils = ce + 4; end      % a door with no neighbours stays put
crush = false; reopen = false; loop = false;

switch rule.action
    % --- ceilings: doors first ---
    case 'door_raise'
        part = 'ceil'; steps = [min(nearCeils) - 4, 150/35; fl, 0]; reopen = true;
    case 'door_open'
        part = 'ceil'; steps = [min(nearCeils) - 4, 0];
    case 'door_close'
        part = 'ceil'; steps = [fl, 0];
    case 'door_close30'
        part = 'ceil'; steps = [fl, 30; ce, 0];
    case 'ceil_floor'
        part = 'ceil'; steps = [fl, 0];
    case 'ceil_floor8'
        part = 'ceil'; steps = [fl + 8, 0];
    case 'ceil_highest'                             % also drops the floor
        part = 'ceil'; steps = [max([nearCeils; ce]), 0];
        W.movers(end + 1) = wd_newmover(s, 'floor', [min([nearFloors; fl]), 0], rule.speed);
    case 'crusher'
        part = 'ceil'; steps = [fl + 8, 0; ce, 0]; loop = true; crush = true;
    % --- floors ---
    case 'lift'
        part = 'floor'; steps = [min([nearFloors; fl]), 3; fl, 0]; reopen = true;
    case 'platform_loop'
        part = 'floor'; steps = [min([nearFloors; fl]), 3; max([nearFloors; fl]), 3]; loop = true;
    case 'floor_lowest'
        part = 'floor'; steps = [min([nearFloors; fl]), 0];
    case 'floor_highest'
        part = 'floor'; steps = [max([nearFloors; -500]), 0];
    case 'floor_highest8'
        target = max([nearFloors; -500]);
        if target ~= fl, target = target + 8; end
        part = 'floor'; steps = [target, 0];
    case 'floor_next'
        higher = nearFloors(nearFloors > fl);
        if isempty(higher), higher = fl; end
        part = 'floor'; steps = [min(higher), 0];
    case 'floor_lowest_ceil'
        part = 'floor'; steps = [min([nearCeils; ce]), 0];
    case 'floor_crush'
        part = 'floor'; steps = [min([nearCeils; ce]) - 8, 0]; crush = true;
    case 'floor_up24'
        part = 'floor'; steps = [fl + 24, 0];
    case 'floor_up32'
        part = 'floor'; steps = [fl + 32, 0];
    otherwise
        error('wd_specials:rule', 'No code for action %s.', rule.action);
end
W.movers(end + 1) = wd_newmover(s, part, steps, rule.speed, loop, crush, reopen);
W = moverStartSound(L, W, W.movers(end));
end

%% ======================= sounds =======================
function W = addSfx(W, name, x, y)
% The queue is emptied by the main loop. Tests never empty it, so it is kept short.
if nargin < 3, x = []; y = []; end
if size(W.sfx, 1) < 32, W.sfx(end + 1, :) = {name, x, y}; end
end

function W = moverStartSound(L, W, m)
if m.crush, return; end
[x, y] = sectorSpot(L, m.sec);
if strcmp(m.part, 'ceil')
    if m.steps(1, 1) >= L.secCeil(m.sec)
        names = {'DSDOROPN', 'DSBDOPN'};
    else
        names = {'DSDORCLS', 'DSBDCLS'};
    end
    W = addSfx(W, names{1 + (m.speed >= 280)}, x, y);
elseif size(m.plan, 1) == 2
    W = addSfx(W, 'DSPSTART', x, y);        % lifts and platforms go there and back
else
    W = addSfx(W, 'DSSTNMOV', x, y);
end
end

function [x, y] = sectorSpot(L, s)
k = L.lnSecA == s | L.lnSecB == s;
x = mean(L.lnX1(k));
y = mean(L.lnY1(k));
end

function [L, W] = changeFloor(L, W, s, ln, rule)
% rule.change: 1 take the front sector's picture, 2 also stop hurting, 3 also copy
% its hurting, 4 take picture and hurting from the neighbour at the destination,
% once the floor gets there.
front = L.lnSecA(ln);
switch rule.change
    case 1
        L.secFloorPic(s) = L.secFloorPic(front);
    case 2
        L.secFloorPic(s) = L.secFloorPic(front);
        L.secSpecial(s) = 0;
    case 3
        L.secFloorPic(s) = L.secFloorPic(front);
        L.secSpecial(s) = L.secSpecial(front);
    case 4
        [nearFloors, ~, neighbours] = around(L, s);
        k = find(nearFloors == W.movers(end).steps(1, 1), 1);
        if ~isempty(k)
            W.movers(end).onArrive = [L.secFloorPic(neighbours(k)), L.secSpecial(neighbours(k))];
        end
end
end

function W = buildStairs(L, W, first, rule)
% Each step rises one height more. The next step is the sector behind a two-sided
% line whose front is this step, when it uses the same floor picture.
height = L.secFloor(first);
s = first;
pic = L.secFloorPic(first);
while s > 0
    height = height + rule.stepHeight;
    if any([W.movers.sec] == s), return; end
    W.movers(end + 1) = wd_newmover(s, 'floor', [height, 0], rule.speed);
    candidates = L.lnSecB(L.lnSecA == s);
    candidates = candidates(candidates > 0);
    candidates = candidates(L.secFloorPic(candidates) == pic);
    candidates = candidates(~ismember(candidates, [W.movers.sec]));
    if isempty(candidates)
        s = 0;
    else
        s = candidates(1);
    end
end
end

function [floors, ceils, neighbours] = around(L, s)
neighbours = unique([L.lnSecB(L.lnSecA == s); L.lnSecA(L.lnSecB == s)]);
neighbours(neighbours == 0 | neighbours == s) = [];
floors = L.secFloor(neighbours);
ceils = L.secCeil(neighbours);
end

function [L, W] = flipSwitch(L, W, ln, flipBack)
segs = find(L.sgLine == ln);
flipped = false;
for f = {'sgUpper', 'sgLower', 'sgMid'}
    ids = L.(f{1})(segs);
    has = ids > 0;
    has(has) = L.texSwap(ids(has)) > 0;
    if any(has)
        ids(has) = L.texSwap(ids(has));
        L.(f{1})(segs) = ids;
        flipped = true;
    end
end
if flipped && flipBack, W.switchBack(end + 1, :) = [ln, 1]; end
end

function [L, W] = bossDied(L, W, name)
switch name
    case 'exit'
        W.exit = 1;
    case 'lower_666'
        for s = find(L.secTag == 666)'
            W = startOne(L, W, s, struct('action', 'floor_lowest', 'speed', 35));
        end
    case 'open_666'
        for s = find(L.secTag == 666)'
            W = startOne(L, W, s, struct('action', 'door_open', 'speed', 280));
        end
end
end

%% ======================= moving sectors =======================
function [L, W] = moveSectors(L, W, p, dt)
W.msgT = max(0, W.msgT - dt);
[L, W] = flipSwitchesBack(L, W, dt);
if isempty(W.movers), return; end

[bodies, playerSectors] = occupiedSectors(L, p);
finished = false(1, numel(W.movers));
for i = 1:numel(W.movers)
    m = W.movers(i);
    if m.timer > 0
        m.timer = m.timer - dt;
        if m.timer <= 0 && ~isempty(m.steps), W = moverStartSound(L, W, m); end
        W.movers(i) = m;
        continue;
    end

    isCeil = strcmp(m.part, 'ceil');
    if isCeil, h = L.secCeil(m.sec); else, h = L.secFloor(m.sec); end
    target = m.steps(1, 1);
    newH = h + sign(target - h) * min(m.speed * dt, abs(target - h));

    % Would this squeeze somebody? Crushers hurt, doors reopen, the rest wait.
    if isCeil
        room = newH - L.secFloor(m.sec);
        closing = newH < h;
    else
        room = L.secCeil(m.sec) - newH;
        closing = newH > h;
    end
    if closing && room < 56 && any(bodies == m.sec)
        if m.crush
            if any(playerSectors == m.sec), W = addCrushDamage(W, dt); end
        elseif m.reopen
            m.steps = m.plan;
            W.movers(i) = m;
            continue;
        else
            continue;
        end
    end

    if isCeil, L.secCeil(m.sec) = newH; else, L.secFloor(m.sec) = newH; end
    if newH == target
        if ~isCeil && size(m.plan, 1) == 2
            [sx, sy] = sectorSpot(L, m.sec);
            W = addSfx(W, 'DSPSTOP', sx, sy);
        end
        m.timer = m.steps(1, 2);
        m.steps(1, :) = [];
        if isempty(m.steps)
            if m.loop
                m.steps = m.plan;
            else
                finished(i) = true;
                if ~isempty(m.onArrive)
                    L.secFloorPic(m.sec) = m.onArrive(1);
                    L.secSpecial(m.sec) = m.onArrive(2);
                end
            end
        end
    end
    W.movers(i) = m;
end
W.movers(finished) = [];
L = wd_linegeom(L);
end

function W = addCrushDamage(W, dt)
W.crushTimer = W.crushTimer + dt;
if W.crushTimer >= 4 / 35
    W.crushTimer = 0;
    W.crushDamage = W.crushDamage + 10;
end
end

function [L, W] = flipSwitchesBack(L, W, dt)
if isempty(W.switchBack), return; end
W.switchBack(:, 2) = W.switchBack(:, 2) - dt;
due = W.switchBack(:, 2) <= 0;
for ln = W.switchBack(due, 1)'
    [L, W] = flipSwitch(L, W, ln, false);
end
W.switchBack(due, :) = [];
end

function [bodies, playerSectors] = occupiedSectors(L, p)
% playerSectors: sectors the player's body touches. bodies: those plus any sector
% holding a live solid monster, because doors and lifts make way for monsters too.
RADIUS = 16;
t = max(0, min(1, ((p.x - L.lnX1) .* L.lnDX + (p.y - L.lnY1) .* L.lnDY) ./ L.lnLen2));
touching = (L.lnX1 + t .* L.lnDX - p.x).^2 + (L.lnY1 + t .* L.lnDY - p.y).^2 < RADIUS^2;
playerSectors = unique([wd_sector(L, p.x, p.y); L.lnSecA(touching); L.lnSecB(touching)]);
bodies = unique([playerSectors; L.things.sec(L.things.solid & L.things.mon > 0)]);
end
