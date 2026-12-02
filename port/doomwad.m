function result = doomwad(mapName, wadPath, testFrames, testExitAt, testKeys)
%DOOMWAD  Play a Doom-format WAD in pure MATLAB.
%   doomwad                   opens the title screen and menu of wad/freedoom1.wad
%   doomwad('E1M3')           goes straight into a map, on the middle difficulty
%   doomwad(map, wad)         uses another IWAD, e.g. your own DOOM.WAD; '' opens the menu
%
%   Controls: W/S or Up/Down move, A/D strafe, Left/Right or Q/E turn, Shift run,
%             Ctrl, F or left mouse button fire, 1-7 choose a weapon,
%             Space opens doors, presses switches and continues after a level or
%             a death, Tab or H map screen, +/- zoom the map, M music on or off,
%             Esc menu. A click in the window turns on mouse turning. Esc or Alt
%             gives the mouse back.
%
%   r = doomwad(map, wad, N, exitAt) runs N frames with scripted input for tests,
%   with an unkillable player and every monster awake. If exitAt > 0, the level
%   ends on that frame, and the next one starts 30 frames later.
%   r = doomwad(map, wad, N, 0, keys) instead presses only the given keys, for testing
%   the menus. KEYS has rows {frame, key}, and the key 'mouse:40' moves the mouse by 40.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

here = fileparts(mfilename('fullpath'));
if nargin < 1, mapName = ''; end
if nargin < 2 || isempty(wadPath), wadPath = fullfile(here, '..', 'wad', 'freedoom1.wad'); end
testMode = nargin >= 3;
if nargin < 4, testExitAt = 0; end
if nargin < 5, testKeys = cell(0, 2); end
scriptedKeys = nargin >= 5;
quickLevels = testMode && ~scriptedKeys;    % tests of level changes skip the results

SCREEN_W = 320; SCREEN_H = 200; VIEW_H = 168;
MOUSE_TURN = 0.004;                         % radians for each pixel of mouse movement
saveDir = fullfile(here, '..', 'saves');
if testMode, saveDir = fullfile(tempdir, 'wd_savetest'); end

keys = struct(); usePressed = false; slotPressed = 0; mouseDown = false;
running = true;
betweenLevels = false;
screen = 'game';                            % 'title' or 'game'
skill = 3;

S = wd_loadpics(wadPath);
startAtTitle = isempty(mapName);
if startAtTitle
    screen = 'title';
    mapName = 'E1M1';
    if ~any(strcmp(S.maps, mapName)) && ~isempty(S.maps), mapName = S.maps{1}; end
end
episodes = episodesIn(S.maps);

L0 = wd_loadwad(wadPath, mapName, {}, skill);
L = L0; world = wd_newworld(); totalKills = 0;
startLevel();
p = newPlayer();

menuOpen = false; menu = wd_menu('new'); slots = repmat({''}, 1, 6);
tally = []; tallyDone = false;
automapOn = false; mapZoom = 4;
mouseHeld = false; mouseCenter = [0 0]; mousePending = 0;
gameFB = zeros(SCREEN_H, SCREEN_W, 'uint8');

audio = wd_sound('none', []);
if ~testMode
    audio = wd_sound('init', [], wadPath);
    if startAtTitle
        audio = wd_sound('music', audio, 'INTRO');
    else
        audio = wd_sound('music', audio, mapName);
    end
end
% Also runs if the game errors. The Java objects in this copy are the ones in use.
stopSoundOnExit = onCleanup(@() wd_sound('close', audio)); %#ok<NASGU>

[fig, im, hInfo, hMsg] = openWindow();
shownMsg = ''; shownPal = 0; shownInfo = '';

tPrev = tic; fpsT = tic; fpsFrames = 0; frame = 0; tickAcc = 0; levelsDone = 0; waitFrames = 0;
timing = struct('logic', 0, 'render', 0, 'draw', 0, 'slowest', 0);
wallClock = tic;
lastFrame = gameFB;

%% ---- Main loop ----
while running && ishandle(fig)
    frameStart = tic;
    dt = min(toc(tPrev), 0.05);
    tPrev = tic;
    if testMode, dt = scriptedInput(); end

    t = tic;
    if menuOpen
        menu.tic = menu.tic + dt * 35;
    elseif betweenLevels
        stepBetweenLevels(dt);
    elseif strcmp(screen, 'game')
        updateGame(dt);
    end
    audio = wd_sound('play', audio, world.sfx, p);
    world.sfx = cell(0, 3);
    timing.logic = timing.logic + toc(t);

    t = tic;
    view = [];
    if strcmp(screen, 'game') && ~betweenLevels && ~menuOpen && ~automapOn
        [view, seen] = wd_render(L, p, SCREEN_W, VIEW_H);
        L.lnSeen(L.sgLine(seen.seenSegs)) = true;
    end
    timing.render = timing.render + toc(t);

    t = tic;
    drawScreen(view);
    timing.draw = timing.draw + toc(t);
    if frame > 10 || ~testMode
        timing.slowest = max(timing.slowest, toc(frameStart));
    end
end

releaseMouse();
if nargout > 0, result = testReport(); end
if ishandle(fig), delete(fig); end

%% ---- Game update ----
    function updateGame(dt)
        tickAcc = tickAcc + dt * 35;
        tics = floor(tickAcc);
        tickAcc = tickAcc - tics;
        world.levelTics = world.levelTics + tics;

        in.fwd = (down('w') || down('uparrow')) - (down('s') || down('downarrow'));
        in.strafe = down('d') - down('a');
        in.turn = (down('rightarrow') || down('e')) - (down('leftarrow') || down('q'));
        in.run = down('shift');
        turned = mouseMoved();                  % read even when dead, so nothing builds up

        if p.dead
            p.z = max(L.secFloor(wd_sector(L, p.x, p.y)) + 10, p.z - 60 * dt);
            if takeUse()
                startLevel();
                p = newPlayer();
                return;
            end
        else
            p.ang = p.ang - turned * MOUSE_TURN;
            old = [p.x, p.y];
            p = wd_move(L, p, in, dt);
            [L, world, p] = wd_specials('cross', L, world, p, old);
            if takeUse()
                [L, world] = wd_specials('use', L, world, p);
            end
        end

        [L, world] = wd_specials('tick', L, world, p, dt);
        L = wd_anim('tick', L, tics);
        act = struct('tics', tics, 'fire', down('control') || down('f') || mouseDown, ...
            'slot', slotPressed, 'moving', in.fwd ~= 0 || in.strafe ~= 0);
        if tics > 0, slotPressed = 0; end
        [L, world, p] = wd_combat(L, world, p, 'tick', act);

        if world.exit > 0, beginBetweenLevels(); end
    end

    function beginBetweenLevels()
        betweenLevels = true;
        automapOn = false;
        releaseMouse();
        next = wd_nextmap(mapName, world.exit == 2);
        if ~any(strcmp(S.maps, next)), next = ''; end
        tally = struct('map', mapName, 'next', next, 'kills', p.kills, 'totalKills', L.totals(1), ...
            'items', p.items, 'totalItems', L.totals(2), 'secrets', p.secrets, 'totalSecrets', L.totals(3), ...
            'time', floor(world.levelTics / 35), 'par', parTime(mapName), 'stage', 1, 't', 0);
        tallyDone = false;
        if ~quickLevels, audio = wd_sound('music', audio, 'INTER'); end
    end

    function stepBetweenLevels(dt)
        tally.t = tally.t + dt * 35;
        if ~takeUse(), return; end
        if quickLevels
            nextLevel();
        elseif ~tallyDone
            tally.t = inf;
        elseif tally.stage == 1 && ~isempty(tally.next)
            tally.stage = 2;
        else
            nextLevel();
        end
    end

    function par = parTime(map)
        par = NaN;
        if map(1) == 'E'
            e = map(2) - '0';
            m = map(4) - '0';
            if e <= size(L.info.parEpisodes, 1), par = L.info.parEpisodes(e, m); end
        else
            m = str2double(map(4:5));
            if m <= numel(L.info.parMaps), par = L.info.parMaps(m); end
        end
    end

    function nextLevel()
        % A WAD with fewer episodes simply runs out of maps: that ends the game.
        next = wd_nextmap(mapName, world.exit == 2);
        try
            loaded = wd_loadwad(wadPath, next, {}, skill);
        catch err
            if ~strcmp(err.identifier, 'wd_loadwad:map')
                fprintf('Could not load %s: %s\n', next, err.message);
            end
            if quickLevels
                running = false;
            else
                showTitle();
            end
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
        automapOn = false;
        totalKills = L.totals(1);
        if testMode && ~scriptedKeys, wakeEverything(); end
    end

    function startGame(map, newSkill)
        skill = newSkill;
        mapName = map;
        L0 = wd_loadwad(wadPath, map, {}, skill);
        startLevel();
        p = newPlayer();
        screen = 'game';
        menuOpen = false;
        tickAcc = 0;
        audio = wd_sound('music', audio, mapName);
        set(fig, 'Name', ['MATLAB DOOM - ' mapName]);
    end

    function showTitle()
        screen = 'title';
        betweenLevels = false;
        menuOpen = false;
        audio = wd_sound('music', audio, 'INTRO');
    end

    function q = newPlayer()
        q.x = L0.startX; q.y = L0.startY; q.ang = L0.startAng;
        q.z = L0.secFloor(wd_sector(L0, q.x, q.y)) + 41;
        [~, ~, q] = wd_combat(L0, world, q, 'init');
        if testMode && ~scriptedKeys, q.invuln = inf; end
    end

    function q = keepPlayer(old)
        % Health, armor, ammo and weapons carry over. Power-ups, keys, the screen
        % tint and the position do not.
        q = old;
        q.x = L0.startX; q.y = L0.startY; q.ang = L0.startAng;
        q.z = L0.secFloor(wd_sector(L0, q.x, q.y)) + 41;
        q.kills = 0; q.items = 0; q.secrets = 0;
        q.damage = 0; q.bonus = 0; q.suit = 0; q.berserk = false;
        if ~quickLevels, q.invuln = 0; end
    end

    function wakeEverything()
        sleeping = L.things.mon > 0 & L.things.st == 1;
        L.things.st(sleeping) = 2;
        L.things.tic(sleeping) = 1;
    end

%% ---- Menu ----
    function ctx = menuContext()
        ctx = struct('canSave', strcmp(screen, 'game') && ~betweenLevels && ~p.dead, ...
            'episodes', episodes, 'slots', {slots});
    end

    function openMenu()
        menuOpen = true;
        menu = wd_menu('new');
        slots = wd_savegame('list', saveDir);
        keys = struct();
        mouseDown = false;
        usePressed = false;
        releaseMouse();
    end

    function menuKey(k)
        [menu, act] = wd_menu('key', menu, k, menuContext());
        if ~isempty(act.sound), world.sfx(end + 1, :) = {act.sound, [], []}; end
        switch act.do
            case 'close'
                menuOpen = false;
            case 'quit'
                running = false;
            case 'new'
                if act.episode > 0
                    map = sprintf('E%dM1', act.episode);
                else
                    map = 'MAP01';
                end
                startGame(map, act.skill);
            case 'save'
                wd_savegame('save', saveDir, act.slot, L, world, p, mapName, skill, wadPath);
                menuOpen = false;
                world.msg = 'GAME SAVED';
                world.msgT = 2.5;
            case 'load'
                try
                    [L0, L, world, p, mapName, skill] = wd_savegame('load', saveDir, act.slot, wadPath);
                catch err
                    menu.note = 'THIS SAVE CANNOT BE LOADED';
                    fprintf('Load failed: %s\n', err.message);
                    return;
                end
                totalKills = L.totals(1);
                screen = 'game';
                betweenLevels = false;
                automapOn = false;
                menuOpen = false;
                tickAcc = 0;
                audio = wd_sound('music', audio, mapName);
                set(fig, 'Name', ['MATLAB DOOM - ' mapName]);
        end
    end

%% ---- Drawing ----
    function FB = composeScreen(view)
        if strcmp(screen, 'title')
            FB = wd_blit(zeros(SCREEN_H, SCREEN_W, 'uint8'), S.pics, 'TITLEPIC', 0, 0);
        elseif betweenLevels
            [FB, tallyDone] = wd_intermission(tally, S.pics);
        elseif menuOpen
            FB = gameFB;
        else
            if automapOn
                FB = wd_hud(wd_automap(L, p, SCREEN_W, VIEW_H, mapZoom, world.allMap), L, p, world.keys, false);
            else
                FB = wd_hud(view, L, p, world.keys);
            end
            gameFB = FB;
        end
        if menuOpen, FB = wd_menu('draw', menu, FB, S.pics, menuContext()); end
    end

    function drawScreen(view)
        lastFrame = composeScreen(view);
        set(im, 'CData', lastFrame);

        % Damage tints the screen red, pickups tint it gold.
        pal = 1;
        if strcmp(screen, 'game') && ~betweenLevels
            if p.damage > 0
                pal = 1 + min(8, ceil(p.damage / 8));
            elseif p.bonus > 0
                pal = 9 + min(4, ceil(p.bonus / 8));
            end
        end
        if pal ~= shownPal && pal <= size(L.palettes, 3)
            set(fig, 'Colormap', L.palettes(:, :, pal));
            shownPal = pal;
        end

        inGame = strcmp(screen, 'game') && ~betweenLevels && ~menuOpen;
        fpsFrames = fpsFrames + 1;
        if ~inGame
            info = '';
        elseif toc(fpsT) >= 0.5
            info = sprintf('%s  %.0f FPS  KILLS %d/%d', mapName, fpsFrames / toc(fpsT), p.kills, totalKills);
            fpsFrames = 0; fpsT = tic;
        else
            info = shownInfo;
        end
        if ~strcmp(info, shownInfo)
            set(hInfo, 'String', info);
            shownInfo = info;
        end

        if ~inGame
            wanted = '';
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

%% ---- Mouse ----
    function setMouse(state)
        playing = strcmp(screen, 'game') && ~betweenLevels && ~menuOpen;
        mouseDown = state && playing;
        if state && playing && ~mouseHeld && ~testMode, holdMouse(); end
    end

    function holdMouse()
        % MATLAB cannot hide the pointer's travel, so it goes back to the middle of the
        % window every frame and only the distance moved counts.
        try
            pos = get(fig, 'Position');
            set(0, 'PointerLocation', pos(1:2) + pos(3:4) / 2);
            mouseCenter = get(0, 'PointerLocation');
            set(fig, 'Pointer', 'custom', 'PointerShapeCData', nan(16, 16));
            mouseHeld = true;
        catch
            mouseHeld = false;
        end
    end

    function releaseMouse()
        if ~mouseHeld, return; end
        mouseHeld = false;
        if ishandle(fig), set(fig, 'Pointer', 'arrow'); end
    end

    function dx = mouseMoved()
        dx = mousePending;
        mousePending = 0;
        if ~mouseHeld, return; end
        where = get(0, 'PointerLocation');
        dx = dx + where(1) - mouseCenter(1);
        if dx ~= 0
            set(0, 'PointerLocation', mouseCenter);
            mouseCenter = get(0, 'PointerLocation');
        end
    end

%% ---- Input ----
    function d = down(k)
        d = isfield(keys, k) && keys.(k);
    end
    function pressed = takeUse()
        pressed = usePressed;
        usePressed = false;
    end
    function onKeyDown(~, ev)
        k = ev.Key;
        % Windows repeats a held key. That is fine for moving up and down a menu only.
        repeated = down(k);
        if any(strcmp(k, {'alt', 'windows'}))
            releaseMouse();                     % leaving the window is not a key press
            return;
        end
        if menuOpen
            if ~repeated || any(strcmp(k, {'uparrow', 'downarrow', 'w', 's'})), menuKey(k); end
        elseif strcmp(screen, 'title')
            if ~repeated, openMenu(); end
        elseif strcmp(k, 'escape')
            if ~repeated, openMenu(); end
        else
            gameKey(k);
        end
        if isvarname(k), keys.(k) = true; end
    end
    function gameKey(k)
        if strcmp(k, 'm') && ~down('m'), audio = wd_sound('toggleMusic', audio); end
        if strcmp(k, 'space') && ~down('space'), usePressed = true; end
        if any(strcmp(k, {'tab', 'h'})) && ~down(k) && ~betweenLevels, automapOn = ~automapOn; end
        if any(strcmp(k, {'equal', 'add'})), mapZoom = max(1, mapZoom / 1.25); end
        if any(strcmp(k, {'hyphen', 'subtract'})), mapZoom = min(32, mapZoom * 1.25); end
        if numel(k) == 1 && k >= '1' && k <= '7' && ~betweenLevels, slotPressed = k - '0'; end
    end
    function onKeyUp(~, ev)
        if isvarname(ev.Key), keys.(ev.Key) = false; end
    end
    function onClose(~, ~)
        running = false;
        releaseMouse();
        delete(fig);
    end

%% ---- Test support ----
    function dt = scriptedInput()
        dt = 1/30;
        frame = frame + 1;
        if frame >= testFrames, running = false; end
        if scriptedKeys
            for row = find([testKeys{:, 1}] == frame)
                pressKey(testKeys{row, 2});
            end
            return;
        end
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
    end

    function pressKey(key)
        if startsWith(key, 'mouse:')
            mousePending = str2double(key(7:end));
        elseif startsWith(key, 'exit:')
            world.exit = str2double(key(6:end));
        else
            onKeyDown([], struct('Key', key));
            onKeyUp([], struct('Key', key));
        end
    end

    function r = testReport()
        n = max(frame, 1);
        r = struct('frames', frame, 'fps', frame / toc(wallClock), ...
            'logicMs', timing.logic / n * 1000, 'renderMs', timing.render / n * 1000, ...
            'drawMs', timing.draw / n * 1000, 'slowestMs', timing.slowest * 1000, ...
            'kills', p.kills, 'totalKills', totalKills, 'hp', p.hp, 'ammo', p.ammo, ...
            'owned', p.owned, 'map', mapName, 'levelsDone', levelsDone, ...
            'awake', sum(L.things.st == 2 | L.things.st == 3 | L.things.st == 4), ...
            'visible', isequal(get(fig, 'Visible'), 'on'), ...
            'screen', screen, 'menuOpen', menuOpen, 'page', menu.page, 'skill', skill, ...
            'automap', automapOn, 'betweenLevels', betweenLevels, 'stage', stageNow(), ...
            'ang', p.ang, 'x', p.x, 'y', p.y, 'weapon', p.w, 'levelTics', world.levelTics, ...
            'seenLines', sum(L.lnSeen), 'lastFrame', lastFrame);
    end

    function s = stageNow()
        s = 0;
        if betweenLevels, s = tally.stage; end
    end
end

function list = episodesIn(maps)
list = [];
for e = 1:9
    if any(strcmp(maps, sprintf('E%dM1', e))), list(end + 1) = e; end %#ok<AGROW>
end
end
