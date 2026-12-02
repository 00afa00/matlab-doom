function doom(testFrames)
%DOOM  A DOOM-style raycasting shooter written in pure MATLAB.
%   Run  >> doom   in the Command Window. No toolboxes, no external files.
%   doom(N) runs N frames with simulated input and exits (used by tests).
%
%   Controls:
%     W / S  or Up / Down     move forward / back
%     A / D                   strafe left / right
%     Left / Right  (Q / E)   turn
%     Shift                   run
%     Space                   fire
%     R                       restart (after death / level clear)
%     Esc                     quit
%
%   Goal: reach the green exit pad (shown in green on the minimap, inside the
%   marble room). Kill the imps on the way, pick up ammo clips and medikits.

% Copyright (C) 2026 A.F.A. Part of matlab-doom.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

W = 320; H = 200; FOV = deg2rad(66);
testMode = nargin > 0;

T   = dm_textures();
S   = dm_sprites();
lvl = dm_map();
map = lvl.map;
[nr, nc] = size(map);

keys    = struct();
running = true;
g       = struct();

%% ---- Window ----
fig = figure('Name', 'MATLAB DOOM', 'NumberTitle', 'off', 'MenuBar', 'none', ...
    'ToolBar', 'none', 'Color', 'k', 'Position', [120 120 960 600], ...
    'WindowKeyPressFcn', @onKeyDown, 'WindowKeyReleaseFcn', @onKeyUp, ...
    'CloseRequestFcn', @onClose, 'DockControls', 'off');
ax = axes('Parent', fig, 'Position', [0 0 1 1]);
im = image(ax, zeros(H, W, 3));
axis(ax, 'off');
set(ax, 'XLim', [0.5 W + 0.5], 'YLim', [0.5 H + 0.5], 'YDir', 'reverse');
hold(ax, 'on');

hudArgs = {'FontName', 'Consolas', 'FontWeight', 'bold', 'FontUnits', 'normalized', ...
           'Interpreter', 'none', 'Parent', ax};
hHP   = text(6, H - 4, 'HP 100',  hudArgs{:}, 'FontSize', 0.07, 'Color', [1 0.25 0.2], ...
             'VerticalAlignment', 'bottom');
hAmmo = text(W - 6, H - 4, 'AMMO 40', hudArgs{:}, 'FontSize', 0.07, 'Color', [1 0.85 0.2], ...
             'VerticalAlignment', 'bottom', 'HorizontalAlignment', 'right');
hKill = text(6, 4, 'KILLS 0/0', hudArgs{:}, 'FontSize', 0.05, 'Color', [0.9 0.9 0.9], ...
             'VerticalAlignment', 'top');
hFPS  = text(6, 18, '', hudArgs{:}, 'FontSize', 0.035, 'Color', [0.6 0.6 0.6], ...
             'VerticalAlignment', 'top');
hMsg  = text(W/2, 62, '', hudArgs{:}, 'FontSize', 0.08, 'Color', [1 0.9 0.3], ...
             'HorizontalAlignment', 'center');
hSub  = text(W/2, 80, '', hudArgs{:}, 'FontSize', 0.045, 'Color', [0.9 0.9 0.9], ...
             'HorizontalAlignment', 'center');

resetGame();
showMsg('FIND THE EXIT', 3);

%% ---- Main loop ----
tPrev = tic; fpsT = tic; frames = 0; total = 0;
while running && ishandle(fig)
    dt = min(toc(tPrev), 0.05);
    tPrev = tic;
    if testMode
        dt = 1/30; total = total + 1;
        keys = struct('w', true, 'space', true, 'leftarrow', mod(total, 60) < 30);
        if total >= testFrames, running = false; end
    end
    step(dt);

    F = dm_render(g, lvl, T, S, W, H, FOV);
    set(im, 'CData', F);
    set(hHP,   'String', sprintf('HP %d', max(0, round(g.hp))));
    set(hAmmo, 'String', sprintf('AMMO %d', g.ammo));
    set(hKill, 'String', sprintf('KILLS %d/%d', g.kills, g.total));
    if g.msgT > 0 || ~g.alive || g.won
        set(hMsg, 'String', g.msg); set(hSub, 'String', g.sub);
    else
        set(hMsg, 'String', ''); set(hSub, 'String', '');
    end
    frames = frames + 1;
    if toc(fpsT) >= 0.5
        set(hFPS, 'String', sprintf('%.0f FPS', frames / toc(fpsT)));
        frames = 0; fpsT = tic;
    end
    drawnow;
end
if ishandle(fig), delete(fig); end

%% ======================= nested functions =======================
    function resetGame()
        g = struct('px', lvl.start(1), 'py', lvl.start(2), 'ang', lvl.startAng, ...
            'hp', 100, 'ammo', 40, 'kills', 0, 'cd', 0, 'flash', 0, 'recoil', 0, ...
            'bob', 0, 'dmg', 0, 'alive', true, 'won', false, 'msg', '', 'sub', '', ...
            'msgT', 0, 'ents', {lvl.ents});
        g.total = sum([lvl.ents.kind] == 1);
        keys = struct();
    end

    function showMsg(msg, t, sub)
        if nargin < 2, t = 2; end
        if nargin < 3, sub = ''; end
        g.msg = msg; g.sub = sub; g.msgT = t;
    end

    function step(dt)
        g.cd     = max(0, g.cd - dt);
        g.flash  = max(0, g.flash - dt);
        g.recoil = max(0, g.recoil - 45 * dt);
        g.dmg    = max(0, g.dmg - 1.6 * dt);
        g.msgT   = max(0, g.msgT - dt);
        if ~g.alive || g.won, return; end

        % --- turning / movement ---
        turn = (down('rightarrow') || down('e')) - (down('leftarrow') || down('q'));
        g.ang = g.ang + turn * 2.4 * dt;
        fw = (down('w') || down('uparrow')) - (down('s') || down('downarrow'));
        st = down('d') - down('a');
        spd = 3.2 + 2.3 * down('shift');
        if fw ~= 0 || st ~= 0
            ca = cos(g.ang); sa = sin(g.ang);
            vx = fw * ca - st * sa;
            vy = fw * sa + st * ca;
            nv = hypot(vx, vy);
            vx = vx / nv * spd * dt; vy = vy / nv * spd * dt;
            if free(g.px + vx, g.py, 0.22), g.px = g.px + vx; end
            if free(g.px, g.py + vy, 0.22), g.py = g.py + vy; end
            g.bob = g.bob + 9 * dt * (spd / 3.2);
        end

        % --- firing ---
        if down('space') && g.cd <= 0
            if g.ammo > 0
                g.ammo = g.ammo - 1; g.cd = 0.32; g.flash = 0.07; g.recoil = 7;
                fire();
            else
                g.cd = 0.3;
                showMsg('OUT OF AMMO', 1);
            end
        end

        updateEnts(dt);

        % --- exit / death ---
        if lvl.exit(floor(g.px) * nr + floor(g.py) + 1)
            g.won = true;
            showMsg('LEVEL CLEARED!', 1e9, sprintf('Kills %d/%d  -  press R to play again', g.kills, g.total));
        end
        if g.hp <= 0
            g.hp = 0; g.alive = false;
            showMsg('YOU DIED', 1e9, 'press R to restart');
        end
    end

    function fire()
        ca = cos(g.ang); sa = sin(g.ang);
        wallD = dm_castray(map, g.px, g.py, ca, sa);
        best = 0; bestD = Inf;
        for k = 1:numel(g.ents)
            e = g.ents(k);
            if e.kind ~= 1, continue; end
            dx = e.x - g.px; dy = e.y - g.py;
            depth = ca * dx + sa * dy;          % along the view direction
            lat   = ca * dy - sa * dx;          % sideways offset
            if depth > 0 && depth < wallD && abs(lat) < 0.3 && depth < bestD
                best = k; bestD = depth;
            end
        end
        if best > 0
            g.ents(best).hp    = g.ents(best).hp - 40;
            g.ents(best).flash = 1;
            g.ents(best).alert = true;
            g.ents(best).tx = g.px; g.ents(best).ty = g.py;
            if g.ents(best).hp <= 0
                g.ents(best).kind = 2;
                g.kills = g.kills + 1;
                if g.kills == g.total, showMsg('ALL IMPS DEAD - FIND THE EXIT', 3); end
            end
        end
    end

    function updateEnts(dt)
        for k = 1:numel(g.ents)
            e = g.ents(k);
            if e.kind == 0, continue; end
            dx = g.px - e.x; dy = g.py - e.y; d = hypot(dx, dy);
            e.flash = max(0, e.flash - 5 * dt);
            switch e.kind
                case 1   % imp
                    seen = d < 12 && dm_los(map, e.x, e.y, g.px, g.py);
                    if seen, e.alert = true; e.tx = g.px; e.ty = g.py; end
                    if e.alert
                        if seen && d < 1.1
                            e.cd = e.cd - dt;
                            if e.cd <= 0
                                e.cd = 0.9;
                                g.hp = g.hp - (6 + randi(8));
                                g.dmg = 0.6;
                            end
                        else
                            ddx = e.tx - e.x; ddy = e.ty - e.y; dd = hypot(ddx, ddy);
                            if dd > 0.3
                                sp = 1.9 * dt;
                                mx = ddx / dd * sp; my = ddy / dd * sp;
                                if free(e.x + mx, e.y, 0.3), e.x = e.x + mx; end
                                if free(e.x, e.y + my, 0.3), e.y = e.y + my; end
                            end
                            e.cd = min(e.cd, 0.4);
                        end
                    end
                case 3   % ammo clip
                    if d < 0.6
                        g.ammo = min(99, g.ammo + 12); e.kind = 0;
                        showMsg('PICKED UP A CLIP', 1.5);
                    end
                case 4   % medikit
                    if d < 0.6
                        g.hp = min(100, g.hp + 25); e.kind = 0;
                        showMsg('PICKED UP A MEDIKIT', 1.5);
                    end
            end
            g.ents(k) = e;
        end
    end

    function ok = free(x, y, r)
        xs = floor([x - r, x + r, x - r, x + r]);
        ys = floor([y - r, y - r, y + r, y + r]);
        ok = all(xs >= 0 & ys >= 0 & xs < nc & ys < nr);
        if ok, ok = all(map(xs * nr + ys + 1) == 0); end
    end

    function d = down(k)
        d = isfield(keys, k) && keys.(k);
    end

    function onKeyDown(~, ev)
        k = ev.Key;
        if isvarname(k), keys.(k) = true; end
        switch k
            case 'escape', running = false;
            case 'r'
                if ~g.alive || g.won, resetGame(); showMsg('FIND THE EXIT', 3); end
        end
    end

    function onKeyUp(~, ev)
        k = ev.Key;
        if isvarname(k), keys.(k) = false; end
    end

    function onClose(~, ~)
        running = false;
        delete(fig);
    end
end
