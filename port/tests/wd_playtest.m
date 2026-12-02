function results = wd_playtest(maps, wallLimit, verbose)
%WD_PLAYTEST  A bot plays levels from the start to the exit using only the game's code.
%   r = WD_PLAYTEST runs all 36 maps. WD_PLAYTEST({'E1M1'}) runs some of them.
%   wallLimit is the seconds of real time allowed per map, default 300.
%
%   The player only ever moves through wd_move, wd_specials and wd_combat, one frame
%   at a time, so a finished map really was walked. The bot aims directly instead of
%   turning, and searches ahead with wd_move on a copy of the level.
%
%   What this does not test: monsters are removed and the player cannot be hurt, so
%   it says nothing about fights. A map's boss rule is applied at the start, because
%   there is no boss to kill. Shootable lines fire when the bot has a clear line to
%   them, without using a weapon. This is slow, so it is not part of the other suites.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
wad = fullfile(here, '..', '..', 'wad', 'freedoom1.wad');
if nargin < 1 || isempty(maps), maps = allMaps(); end
if nargin < 2, wallLimit = 300; end
if nargin < 3, verbose = false; end
results = struct('map', {}, 'outcome', {}, 'gameSeconds', {}, 'wallSeconds', {}, ...
    'actions', {}, 'sectors', {}, 'detail', {});
for i = 1:numel(maps)
    r = playMap(wd_loadwad(wad, maps{i}), maps{i}, wallLimit, verbose);
    results(end + 1) = r; %#ok<AGROW>
    fprintf('%-5s %-8s game %5.0f s, wall %4.0f s, %3d actions, %3d sectors  %s\n', ...
        r.map, r.outcome, r.gameSeconds, r.wallSeconds, r.actions, r.sectors, r.detail);
end
done = sum(strcmp({results.outcome}, 'exit'));
fprintf('walked to the exit on %d of %d maps\n', done, numel(results));
end

function maps = allMaps()
maps = {};
for e = 1:4
    for m = 1:9
        maps{end + 1} = sprintf('E%dM%d', e, m); %#ok<AGROW>
    end
end
end

%% ======================= one map =======================
function r = playMap(L, name, wallLimit, verbose)
DT = 1/35;
EYE = 41;
wallStart = tic;
W = wd_newworld();
p = struct('x', L.startX, 'y', L.startY, 'ang', L.startAng);
p.z = L.secFloor(wd_sector(L, p.x, p.y)) + EYE;
[~, ~, p] = wd_combat(L, W, p, 'init');
p.invuln = inf;
frames = 0; actions = 0;
visited = false(L.nSectors, 1);
visited(wd_sector(L, p.x, p.y)) = true;
tried = zeros(numel(L.lnX1), 1);
TRY_LIMIT = 2;

outcome = '';
detail = '';
waited = 0;
restarts = 0;
applyBossRule();
removeMonsters();
if W.exit > 0, outcome = 'boss'; detail = 'the boss rule ends this map'; end

while isempty(outcome)
    if toc(wallStart) > wallLimit, outcome = 'timeout'; break; end
    [path, goal] = search(@(state) findGoal(state));
    if isempty(goal)
        % Something may be about to change, but a sector can also wait for ever.
        if hasMovers() && waited < 20
            waited = waited + 1;
            waitFrames(35);
            continue;
        end
        % The way out may be a lift or switch already tried, now from somewhere new.
        if restarts < 3
            restarts = restarts + 1;
            tried(:) = 0;
            continue;
        end
        outcome = 'stuck';
        break;
    end
    waited = 0;
    note('goal %s line %d at frame %d', goal.kind, goal.line, frames);
    if ~follow(path)
        continue;       % something moved or got in the way: look again from here
    end
    if W.exit > 0, break; end
    act(goal);
    if W.exit > 0, break; end
end
if W.exit == 2, detail = 'secret exit'; end
if W.exit > 0 && ~strcmp(outcome, 'boss'), outcome = 'exit'; end
if strcmp(outcome, 'stuck') || strcmp(outcome, 'timeout')
    detail = sprintf('keys %d%d%d, at sector %d', W.keys, wd_sector(L, p.x, p.y));
end
r = struct('map', name, 'outcome', outcome, 'gameSeconds', frames * DT, ...
    'wallSeconds', toc(wallStart), 'actions', actions, 'sectors', sum(visited), 'detail', detail);

%% ---- setting up ----
    function applyBossRule()
        row = find(strcmp(name, L.info.bossRules(:, 1)));
        if ~isempty(row) && any(L.things.type == L.info.bossRules{row, 2})
            [L, W, p] = wd_specials('boss', L, W, p, L.info.bossRules{row, 3});
        end
    end

    function removeMonsters()
        keep = L.things.mon == 0;
        n = numel(keep);
        names = fieldnames(L.things);
        for f = 1:numel(names)
            v = L.things.(names{f});
            if isnumeric(v) || islogical(v)
                if isvector(v) && numel(v) == n
                    L.things.(names{f}) = v(keep);
                elseif size(v, 1) == n
                    L.things.(names{f}) = v(keep, :);
                end
            elseif iscell(v) && numel(v) == n
                L.things.(names{f}) = v(keep);
            end
        end
    end

%% ---- playing: everything that changes the level happens in step ----
    function step(in)
        old = [p.x, p.y];
        p = wd_move(L, p, in, DT);
        [L, W, p] = wd_specials('cross', L, W, p, old);
        [L, W] = wd_specials('tick', L, W, p, DT);
        [L, W, p] = wd_combat(L, W, p, 'tick', struct('tics', 1, 'fire', false, 'slot', 0, 'moving', in.fwd ~= 0));
        frames = frames + 1;
        s = wd_sector(L, p.x, p.y);
        if ~visited(s)
            visited(s) = true;
            tried(:) = 0;       % new ground: repeatable lines are worth another try
        end
    end

    function waitFrames(n)
        still = struct('fwd', 0, 'strafe', 0, 'turn', 0, 'run', 0);
        for t = 1:n
            if W.exit > 0, return; end
            step(still);
        end
    end

    function tf = hasMovers()
        tf = false;
        for m = 1:numel(W.movers)
            if ~W.movers(m).loop && isfinite(W.movers(m).timer), tf = true; return; end
        end
    end

    function ok = follow(path)
        % Walk the planned frames. False means the world no longer matches the plan.
        ok = true;
        run = struct('fwd', 1, 'strafe', 0, 'turn', 0, 'run', 1);
        for k = 1:size(path, 1)
            p.ang = path(k, 1);
            tries = 0;
            while true
                pressDoorAhead(tries);
                step(run);
                if W.exit > 0, return; end
                offBy = hypot(p.x - path(k, 2), p.y - path(k, 3));
                if offBy < 3, break; end
                tries = tries + 1;
                if tries > 90 || offBy > 40, ok = false; return; end
                % Blocked for now, most likely by a door that is still opening.
                p.ang = atan2(path(k, 3) - p.y, path(k, 2) - p.x);
            end
        end
    end

    function pressDoorAhead(tries)
        if mod(tries, 12) ~= 0, return; end
        ln = doorAhead();
        if ln == 0, return; end
        s = L.lnSecB(ln);
        if L.secCeil(s) - L.secFloor(s) >= 56, return; end
        m = find([W.movers.sec] == s, 1);
        % Pressing a door that is already opening would shut it.
        if ~isempty(m) && ~(W.movers(m).timer <= 0 && W.movers(m).steps(1, 1) < L.secCeil(s)), return; end
        [L, W] = wd_specials('use', L, W, p);
    end

    function ln = doorAhead()
        ln = 0;
        hit = rayHits(L, p.x, p.y, p.x + 64 * cos(p.ang), p.y + 64 * sin(p.ang));
        for h = hit'
            if L.lnSpecial(h) == 0
                if L.lnSecB(h) == 0 || L.lnGap(h) <= 0, return; end
                continue;
            end
            rule = L.info.lines(L.lnSpecial(h) + 1);
            front = (p.x - L.lnX1(h)) * L.lnDY(h) - (p.y - L.lnY1(h)) * L.lnDX(h) > 0;
            if strcmp(rule.trigger, 'door') && front && L.lnSecB(h) > 0, ln = h; end
            return;
        end
    end

    function act(goal)
        actions = actions + 1;
        rule = L.info.lines(max(goal.special, 0) + 1);
        switch goal.kind
            case 'press'
                tried(goal.line) = tried(goal.line) + 1;
                p.ang = goal.ang;
                [L, W] = wd_specials('use', L, W, p);
            case 'shoot'
                tried(goal.line) = tried(goal.line) + 1;
                p.ang = goal.ang;
                [L, W, p] = wd_specials('shoot', L, W, p, goal.line);
            case 'walk'
                tried(goal.line) = tried(goal.line) + 1;   % crossing it was the last step
            case 'key'
                return;
        end
        if W.exit > 0, return; end
        if strcmp(rule.action, 'lift') || strcmp(rule.action, 'platform_loop')
            rideLift(goal.tag);
        else
            waitForTag(goal.tag, 8);
        end
    end

    function waitForTag(tag, seconds)
        secs = find(L.secTag == tag & tag > 0);
        for t = 1:round(seconds * 35)
            if W.exit > 0, return; end
            m = W.movers(ismember([W.movers.sec], secs));
            if isempty(m) || any([m.timer] > 0), return; end
            waitFrames(1);
        end
    end

    function rideLift(tag)
        % The lift is down for three seconds: wait for that, get on, and ride it up. A
        % bot that called it from the top wants to go down, so it gets off at the bottom.
        secs = find(L.secTag == tag & tag > 0);
        if isempty(secs), return; end
        fromAbove = p.z - EYE >= max(L.secFloor(secs)) - 24;
        waitForTag(tag, 8);
        if ~any(secs == wd_sector(L, p.x, p.y))
            [path, goal] = search(@(state) enterGoal(state, secs));
            if isempty(goal) || ~follow(path), return; end
        end
        if fromAbove, return; end
        for t = 1:35 * 10
            if W.exit > 0 || ~any(ismember([W.movers.sec], secs)), return; end
            waitFrames(1);
        end
    end

    function note(varargin)
        if verbose, fprintf('  %s\n', sprintf(varargin{:})); end
    end

%% ---- what is worth doing next ----
    function goal = enterGoal(state, secs)
        goal = [];
        if any(secs == wd_sector(L, state.x, state.y))
            goal = struct('kind', 'enter', 'line', 0, 'special', 0, 'tag', 0, 'ang', 0, 'rank', 1);
        end
    end

    function goal = findGoal(state)
        goal = [];
        % Keys, from the rule in wd_combat's pickups.
        T = L.things;
        if ~isempty(T.x)
            near = T.item > 0 & abs(T.x - state.x) < 36 & abs(T.y - state.y) < 36;
            for j = find(near)'
                d = L.info.itemData(T.item(j), :);
                feet = state.z - EYE;
                z = L.secFloor(T.sec(j));
                if d(1) == 12 && ~W.keys(d(2)) && z - feet <= 56 && z - feet >= -8
                    goal = struct('kind', 'key', 'line', j, 'special', 0, 'tag', 0, 'ang', 0, 'rank', 2);
                    return;
                end
            end
        end
        % Lines crossed on the way to this state.
        if ~isempty(state.oldX)
            [crossed, fromFront] = wd_crossed(L, state.oldX, state.oldY, state.x, state.y, walkGoals);
            for c = 1:numel(crossed)
                ln = crossed(c);
                rule = L.info.lines(L.lnSpecial(ln) + 1);
                if strcmp(rule.action, 'teleport') && ~fromFront(c), continue; end
                if rule.key > 0 && ~W.keys(rule.key), continue; end
                goal = struct('kind', 'walk', 'line', ln, 'special', L.lnSpecial(ln), 'tag', L.lnTag(ln), ...
                    'ang', 0, 'rank', lineRank(rule, ln));
                return;
            end
        end
        % Lines within reach of this state.
        for ln = pressGoals(hypot(pressMidX - state.x, pressMidY - state.y) <= pressReach)'
            rule = L.info.lines(L.lnSpecial(ln) + 1);
            if rule.key > 0 && ~W.keys(rule.key), continue; end
            isShot = strcmp(rule.trigger, 'shoot');
            range = 64 + isShot * 1000;
            onFront = (state.x - L.lnX1(ln)) * L.lnDY(ln) - (state.y - L.lnY1(ln)) * L.lnDX(ln) > 0;
            if ~onFront && ~isShot, continue; end
            for along = [0.5 0.25 0.75]
                tx = L.lnX1(ln) + along * L.lnDX(ln);
                ty = L.lnY1(ln) + along * L.lnDY(ln);
                if hypot(tx - state.x, ty - state.y) > range, continue; end
                if reaches(ln, state.x, state.y, tx, ty, isShot)
                    kind = 'press';
                    if isShot, kind = 'shoot'; end
                    goal = struct('kind', kind, 'line', ln, 'special', L.lnSpecial(ln), ...
                        'tag', L.lnTag(ln), 'ang', atan2(ty - state.y, tx - state.x), 'rank', lineRank(rule, ln));
                    return;
                end
            end
        end
    end

    function r = lineRank(rule, ln)
        % An exit first. Then something new before something already tried.
        if startsWith(rule.action, 'exit')
            r = 1;
        elseif tried(ln) == 0
            r = 3;
        else
            r = 4;
        end
    end

    function tf = reaches(k, x, y, tx, ty, isShot)
        % The same walk along the ray as pressUse in wd_specials.
        tf = false;
        for h = rayHits(L, x, y, tx, ty)'
            if h == k, tf = true; return; end
            if L.lnSecB(h) == 0 || L.lnGap(h) <= 0, return; end
            if L.lnSpecial(h) ~= 0 && ~isShot, return; end
        end
    end

    function [lines, presses] = goalLines()
        special = L.lnSpecial;
        rules = L.info.lines(special + 1);
        triggers = {rules.trigger}';
        actionsOf = {rules.action}';
        once = [rules.once]';
        useful = special > 0 & tried < TRY_LIMIT & ~strcmp(actionsOf, 'teleport_monster') ...
            & ~startsWith(actionsOf, 'door_close') & ~strcmp(actionsOf, 'stop');
        lines = find(useful & strcmp(triggers, 'walk'));
        % A plain door needs no goal of its own: the bot opens it when it walks up to
        % it. A door that stays open may hide something behind it, like E3M3's switch.
        doors = strcmp(triggers, 'door') & once;
        presses = find(useful & (strcmp(triggers, 'switch') | strcmp(triggers, 'shoot') | doors));
    end

%% ---- looking ahead: wd_move on a copy, with usable doors open ----
    function [path, goal] = search(goalTest)
        [walkGoals, pressGoals] = goalLines();
        pressMidX = L.lnX1(pressGoals) + L.lnDX(pressGoals) / 2;
        pressMidY = L.lnY1(pressGoals) + L.lnDY(pressGoals) / 2;
        shots = strcmp({L.info.lines(L.lnSpecial(pressGoals) + 1).trigger}', 'shoot');
        pressReach = 64 + shots * 1000 + sqrt(L.lnLen2(pressGoals)) / 2;
        M = openDoors();
        % A coarse look first. The finer one is for gaps that need an exact line. A step
        % must be long enough to leave its grid cell, or the search dies in corridors.
        for pass = 1:2
            if pass == 1
                dirs = (0:7) * pi / 4; cell = 16; framesPerStep = 2;
            else
                dirs = (0:23) * pi / 12; cell = 8; framesPerStep = 1;
            end
            [path, goal] = breadthFirst(M, goalTest, dirs, cell, framesPerStep);
            if ~isempty(goal) || toc(wallStart) > wallLimit, return; end
        end
    end

    function M = openDoors()
        M = L;
        special = L.lnSpecial;
        rules = L.info.lines(special + 1);
        for ln = find(strcmp({rules.trigger}', 'door') & L.lnSecB > 0)'
            rule = rules(ln);
            if rule.key > 0 && ~W.keys(rule.key), continue; end
            s = L.lnSecB(ln);
            around = [L.lnSecB(L.lnSecA == s); L.lnSecA(L.lnSecB == s)];
            around = around(around > 0 & around ~= s);
            if isempty(around), continue; end
            M.secCeil(s) = max(M.secCeil(s), min(L.secCeil(around)) - 4);
        end
        M = wd_linegeom(M);
    end

    function [path, goal] = breadthFirst(M, goalTest, dirs, cell, framesPerStep)
        MAX_NODES = 60000;
        xs = zeros(MAX_NODES, 1); ys = xs; zs = xs; falls = xs; stand = xs; parents = xs; angs = xs;
        midX = xs; midY = xs;
        inAir = xs;                 % how far the current fall has dropped
        dropped = false(MAX_NODES, 1);
        xs(1) = p.x; ys(1) = p.y; zs(1) = p.z;
        if isfield(p, 'fallSpeed'), falls(1) = p.fallSpeed; end
        if isfield(p, 'standingIn'), stand(1) = p.standingIn; end
        seen = containers.Map('KeyType', 'double', 'ValueType', 'logical');
        nearby = containers.Map('KeyType', 'double', 'ValueType', 'any');
        seen(stateKey(p.x, p.y, p.z, cell)) = true;
        count = 1;
        head = 1;
        path = zeros(0, 3);
        goal = goalTest(struct('x', p.x, 'y', p.y, 'z', p.z, 'oldX', [], 'oldY', []));
        if ~isempty(goal) && goal.rank == 1, return; end
        in = struct('fwd', 1, 'strafe', 0, 'turn', 0, 'run', 1);
        q = struct('x', 0, 'y', 0, 'ang', 0, 'z', 0, 'fallSpeed', 0, 'standingIn', 0);
        while head <= count && count < MAX_NODES
            Mhere = nearbyLevel(M, nearby, xs(head), ys(head));
            for d = dirs
                q.x = xs(head); q.y = ys(head); q.z = zs(head); q.ang = d;
                q.fallSpeed = falls(head); q.standingIn = stand(head);
                q = wd_move(Mhere, q, in, DT);
                middle = [q.x, q.y];
                if framesPerStep == 2, q = wd_move(Mhere, q, in, DT); end
                if q.x == xs(head) && q.y == ys(head) && q.z == zs(head), continue; end
                key = stateKey(q.x, q.y, q.z, cell);
                if isKey(seen, key), continue; end
                seen(key) = true;
                count = count + 1;
                xs(count) = q.x; ys(count) = q.y; zs(count) = q.z;
                falls(count) = q.fallSpeed; stand(count) = q.standingIn;
                parents(count) = head; angs(count) = d;
                midX(count) = middle(1); midY(count) = middle(2);
                if q.fallSpeed > 0
                    inAir(count) = inAir(head) + max(0, zs(head) - q.z);
                end
                dropped(count) = dropped(head) || inAir(count) > 24;
                found = goalTest(struct('x', q.x, 'y', q.y, 'z', q.z, 'oldX', xs(head), 'oldY', ys(head)));
                % Breadth first, so the first of a rank is the nearest. The search goes on
                % for an exit: heading for the nearest switch can drop the bot into a pit
                % it cannot leave, when it could have walked straight to the exit.
                if ~isempty(found) && dropped(count), found.rank = found.rank + 0.5; end
                if ~isempty(found) && (isempty(goal) || found.rank < goal.rank)
                    goal = found;
                    path = trace(count);
                    if goal.rank == 1, return; end    % nothing can beat a level exit
                end
                if count >= MAX_NODES, break; end
            end
            head = head + 1;
            if mod(head, 500) == 0 && toc(wallStart) > wallLimit, return; end
        end

        function out = trace(n)
            chain = [];
            while n > 1
                chain(end + 1) = n; %#ok<AGROW>
                n = parents(n);
            end
            chain = fliplr(chain);
            out = zeros(0, 3);
            for c = chain
                if framesPerStep == 2, out(end + 1, :) = [angs(c), midX(c), midY(c)]; end %#ok<AGROW>
                out(end + 1, :) = [angs(c), xs(c), ys(c)]; %#ok<AGROW>
            end
        end
    end

    walkGoals = []; pressGoals = []; pressMidX = []; pressMidY = []; pressReach = []; %#ok<NASGU> shared above
end

function Mhere = nearbyLevel(M, nearby, x, y)
% wd_move looks at every line of the level, which is most of the search's time. Walking
% only ever meets what is close, so it gets a copy of the level with just that in it.
SIZE = 128; MARGIN = 80;    % far more than a step or two, plus the player's radius
cx = floor(x / SIZE); cy = floor(y / SIZE);
key = (cx + 1000) * 10000 + cy + 1000;
if isKey(nearby, key)
    Mhere = nearby(key);
    return;
end
x0 = cx * SIZE - MARGIN; x1 = (cx + 1) * SIZE + MARGIN;
y0 = cy * SIZE - MARGIN; y1 = (cy + 1) * SIZE + MARGIN;
ex = M.lnX1 + M.lnDX; ey = M.lnY1 + M.lnDY;
near = max(M.lnX1, ex) >= x0 & min(M.lnX1, ex) <= x1 & max(M.lnY1, ey) >= y0 & min(M.lnY1, ey) <= y1;
Mhere = M;
for f = {'lnX1', 'lnY1', 'lnDX', 'lnDY', 'lnLen2', 'lnBlock', 'lnMaxFloor', 'lnGap'}
    Mhere.(f{1}) = M.(f{1})(near);
end
T = M.things;
if ~isempty(T.x)
    close = T.solid & T.x >= x0 & T.x <= x1 & T.y >= y0 & T.y <= y1;
    Mhere.things = struct('x', T.x(close), 'y', T.y(close), 'r', T.r(close), 'solid', T.solid(close));
end
nearby(key) = Mhere; %#ok<NASGU> a handle object: the caller's map keeps it
end

function k = stateKey(x, y, z, cell)
k = floor((x + 40000) / cell) * 1e9 + floor((y + 40000) / cell) * 1e4 + round((z + 2000) / 4);
end

function hit = rayHits(L, x, y, tx, ty)
dx = tx - x; dy = ty - y;
ax = L.lnX1 - x; ay = L.lnY1 - y;
den = dx * L.lnDY - dy * L.lnDX;
along = (ax .* L.lnDY - ay .* L.lnDX) ./ den;
across = (ax * dy - ay * dx) ./ den;
hit = find(den ~= 0 & along >= 0 & along <= 1 & across >= 0 & across <= 1);
[~, order] = sort(along(hit));
hit = hit(order);
end
