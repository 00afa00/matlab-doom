function result = doomwad(mapName, wadPath, testFrames, testExitAt)
%DOOMWAD  Play a Doom-format WAD in pure MATLAB.
%   doomwad                   starts E1M1 of wad/freedoom1.wad
%   doomwad('E1M3')           starts another map
%   doomwad(map, wad)         uses another IWAD, e.g. your own DOOM.WAD
%
%   Controls: W/S or Up/Down move, A/D strafe, Left/Right or Q/E turn, Shift run,
%             Ctrl, F or left mouse button fire, 1-7 choose a weapon,
%             Space opens doors, presses switches and continues after a level or
%             a death, M music on or off, Esc quit.
%
%   r = doomwad(map, wad, N, exitAt) runs N frames with scripted input for tests,
%   with an unkillable player and every monster awake. If exitAt > 0, the level
%   ends on that frame, and the next one starts 30 frames later.

here = fileparts(mfilename('fullpath'));
if nargin < 1 || isempty(mapName), mapName = 'E1M1'; end
if nargin < 2 || isempty(wadPath), wadPath = fullfile(here, '..', 'wad', 'freedoom1.wad'); end
testMode = nargin >= 3;
if nargin < 4, testExitAt = 0; end

SCREEN_W = 320; SCREEN_H = 200; VIEW_H = 168;

keys = struct(); usePressed = false; slotPressed = 0; mouseDown = false;
running = true;
betweenLevels = false;

L0 = wd_loadwad(wadPath, mapName);
L = L0; world = wd_newworld(); totalKills = 0;
startLevel();
p = newPlayer();

audio = wd_sound('none', []);
if ~testMode
    audio = wd_sound('init', [], wadPath);
    audio = wd_sound('music', audio, mapName);
end
% Also runs if the game errors. The Java objects in this copy are the ones in use.
stopSoundOnExit = onCleanup(@() wd_sound('close', audio)); %#ok<NASGU>

[fig, im, hInfo, hMsg] = openWindow();
shownMsg = ''; shownPal = 0;

tPrev = tic; fpsT = tic; fpsFrames = 0; frame = 0; tickAcc = 0; levelsDone = 0; waitFrames = 0;
timing = struct('logic', 0, 'render', 0, 'draw', 0, 'slowest', 0);
wallClock = tic;

%% ---- Main loop ----
while running && ishandle(fig)
    frameStart = tic;
    dt = min(toc(tPrev), 0.05);
    tPrev = tic;
    if testMode, dt = scriptedInput(); end

    t = tic;
    if betweenLevels
        if takeUse(), nextLevel(); end
    else
        updateGame(dt);
    end
    audio = wd_sound('play', audio, world.sfx, p);
    world.sfx = cell(0, 3);
    timing.logic = timing.logic + toc(t);

    t = tic;
    view = wd_render(L, p, SCREEN_W, VIEW_H);
    timing.render = timing.render + toc(t);

    t = tic;
    drawScreen(view);
    timing.draw = timing.draw + toc(t);
    if frame > 10 || ~testMode
        timing.slowest = max(timing.slowest, toc(frameStart));
    end
end

if nargout > 0, result = testReport(); end
if ishandle(fig), delete(fig); end

%% ---- Game update ----
    function updateGame(dt)
        tickAcc = tickAcc + dt * 35;
        tics = floor(tickAcc);
        tickAcc = tickAcc - tics;

        in.fwd = (down('w') || down('uparrow')) - (down('s') || down('downarrow'));
        in.strafe = down('d') - down('a');
        in.turn = (down('rightarrow') || down('e')) - (down('leftarrow') || down('q'));
        in.run = down('shift');

        if p.dead
            p.z = max(L.secFloor(wd_sector(L, p.x, p.y)) + 10, p.z - 60 * dt);
            if takeUse()
                startLevel();
                p = newPlayer();
                return;
            end
        else
            old = [p.x, p.y];
            p = wd_move(L, p, in, dt);
            [L, world, p] = wd_specials('cross', L, world, p, old);
            if takeUse()
                [L, world] = wd_specials('use', L, world, p);
            end
        end

        [L, world] = wd_specials('tick', L, world, p, dt);
        act = struct('tics', tics, 'fire', down('control') || down('f') || mouseDown, ...
            'slot', slotPressed, 'moving', in.fwd ~= 0 || in.strafe ~= 0);
        if tics > 0, slotPressed = 0; end
        [L, world, p] = wd_combat(L, world, p, 'tick', act);

        if world.exit > 0, betweenLevels = true; end
    end

    function nextLevel()
        % A WAD with fewer episodes simply runs out of maps: that ends the game.
        next = wd_nextmap(mapName, world.exit == 2);
        try
            loaded = wd_loadwad(wadPath, next);
        catch
            running = false;
            return;
        end
        mapName = next;
        L0 = loaded;
        startLevel();
        audio = wd_sound('music', audio, mapName);
        if p.dead
            p = newPlayer();
        else
            p = keepPlayer(p);
        end
        levelsDone = levelsDone + 1;
        set(fig, 'Name', ['MATLAB DOOM - ' mapName]);
    end

    function startLevel()
        L = L0;
        world = wd_newworld();
        betweenLevels = false;
        totalKills = sum(L.things.mon > 0 & L.things.type ~= L.info.barrelType);
        if testMode, wakeEverything(); end
    end

    function q = newPlayer()
        q.x = L0.startX; q.y = L0.startY; q.ang = L0.startAng;
        q.z = L0.secFloor(wd_sector(L0, q.x, q.y)) + 41;
        [~, ~, q] = wd_combat(L0, world, q, 'init');
        if testMode, q.invuln = inf; end
    end

    function q = keepPlayer(old)
        % Health, armor, ammo and weapons carry over. Power-ups, keys, the screen
        % tint and the position do not.
        q = old;
        q.x = L0.startX; q.y = L0.startY; q.ang = L0.startAng;
        q.z = L0.secFloor(wd_sector(L0, q.x, q.y)) + 41;
        q.kills = 0;
        q.damage = 0; q.bonus = 0; q.suit = 0; q.berserk = false;
        if ~testMode, q.invuln = 0; end
    end

    function wakeEverything()
        sleeping = L.things.mon > 0 & L.things.st == 1;
        L.things.st(sleeping) = 2;
        L.things.tic(sleeping) = 1;
    end

%% ---- Drawing ----
    function drawScreen(view)
        set(im, 'CData', wd_hud(view, L, p, world.keys));

        % Damage tints the screen red, pickups tint it gold.
        pal = 1;
        if p.damage > 0
            pal = 1 + min(8, ceil(p.damage / 8));
        elseif p.bonus > 0
            pal = 9 + min(4, ceil(p.bonus / 8));
        end
        if pal ~= shownPal && pal <= size(L.palettes, 3)
            set(fig, 'Colormap', L.palettes(:, :, pal));
            shownPal = pal;
        end

        fpsFrames = fpsFrames + 1;
        if toc(fpsT) >= 0.5
            set(hInfo, 'String', sprintf('%s  %.0f FPS  KILLS %d/%d', mapName, ...
                fpsFrames / toc(fpsT), p.kills, totalKills));
            fpsFrames = 0; fpsT = tic;
        end

        if betweenLevels
            wanted = sprintf('%s COMPLETE  KILLS %d/%d - PRESS SPACE', mapName, p.kills, totalKills);
        elseif p.dead
            wanted = 'YOU DIED - PRESS SPACE';
        elseif world.msgT > 0
            wanted = world.msg;
        else
            wanted = '';
        end
        if ~strcmp(wanted, shownMsg)
            set(hMsg, 'String', wanted);
            shownMsg = wanted;
        end
        drawnow;
    end

    function [fig, im, hInfo, hMsg] = openWindow()
        fig = figure('Name', ['MATLAB DOOM - ' mapName], 'NumberTitle', 'off', 'MenuBar', 'none', ...
            'ToolBar', 'none', 'Color', 'k', 'Position', [120 60 960 720], 'DockControls', 'off', ...
            'Colormap', L.palette, 'WindowKeyPressFcn', @onKeyDown, 'WindowKeyReleaseFcn', @onKeyUp, ...
            'CloseRequestFcn', @onClose, 'WindowButtonDownFcn', @(~, ~) setMouse(true), ...
            'WindowButtonUpFcn', @(~, ~) setMouse(false));
        ax = axes('Parent', fig, 'Position', [0 0 1 1]);
        im = image(ax, 'CData', zeros(SCREEN_H, SCREEN_W, 'uint8'), 'CDataMapping', 'direct');
        set(ax, 'XLim', [0.5 SCREEN_W + 0.5], 'YLim', [0.5 SCREEN_H + 0.5], 'YDir', 'reverse', 'Visible', 'off');
        ax.Toolbar = [];
        ax.Interactions = [];
        font = {'FontName', 'Consolas', 'Interpreter', 'none', 'FontWeight', 'bold'};
        hInfo = text(ax, 4, 4, '', 'Color', [1 1 0.3], 'FontSize', 11, 'VerticalAlignment', 'top', font{:});
        hMsg = text(ax, SCREEN_W / 2, 24, '', 'Color', [1 0.85 0.3], 'FontSize', 15, ...
            'HorizontalAlignment', 'center', font{:});
    end

%% ---- Input ----
    function setMouse(state)
        mouseDown = state;
    end
    function d = down(k)
        d = isfield(keys, k) && keys.(k);
    end
    function pressed = takeUse()
        pressed = usePressed;
        usePressed = false;
    end
    function onKeyDown(~, ev)
        k = ev.Key;
        if strcmp(k, 'escape'), running = false; end
        if strcmp(k, 'm'), audio = wd_sound('toggleMusic', audio); end
        if strcmp(k, 'space') && ~down('space'), usePressed = true; end
        if numel(k) == 1 && k >= '1' && k <= '7', slotPressed = k - '0'; end
        if isvarname(k), keys.(k) = true; end
    end
    function onKeyUp(~, ev)
        if isvarname(ev.Key), keys.(ev.Key) = false; end
    end
    function onClose(~, ~)
        running = false;
        delete(fig);
    end

%% ---- Test support ----
    function dt = scriptedInput()
        dt = 1/30;
        frame = frame + 1;
        keys = struct('w', true, 'shift', mod(frame, 200) < 100, 'control', true, ...
            'leftarrow', mod(frame, 90) < 12);
        usePressed = mod(frame, 20) == 0 && ~betweenLevels;
        if frame == testExitAt, world.exit = 1; end
        if betweenLevels
            waitFrames = waitFrames + 1;
            if waitFrames >= 30
                usePressed = true;
                waitFrames = 0;
            end
        end
        if frame >= testFrames, running = false; end
    end

    function r = testReport()
        n = max(frame, 1);
        r = struct('frames', frame, 'fps', frame / toc(wallClock), ...
            'logicMs', timing.logic / n * 1000, 'renderMs', timing.render / n * 1000, ...
            'drawMs', timing.draw / n * 1000, 'slowestMs', timing.slowest * 1000, ...
            'kills', p.kills, 'totalKills', totalKills, 'hp', p.hp, 'ammo', p.ammo, ...
            'owned', p.owned, 'map', mapName, 'levelsDone', levelsDone, ...
            'awake', sum(L.things.st == 2 | L.things.st == 3 | L.things.st == 4), ...
            'visible', isequal(get(fig, 'Visible'), 'on'));
    end
end
