function WI_Drawer(d)
%WI_DRAWER  Draws the intermission directly into the screen buffer.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

switch d.wi.state
    case 0                                  % StatCount
        if d.deathmatch
            WI_drawDeathmatchStats(d);
        elseif d.netgame
            WI_drawNetgameStats(d);
        else
            WI_drawStats(d);
        end
    case 1                                  % ShowNextLoc
        WI_drawShowNextLoc(d);
    case -1                                 % NoState
        WI_drawNoState(d);
end
end

function WI_slamBackground(d)
d.scr0 = d.scr1;
end

% Draws "<Levelname> Finished!"
function WI_drawLF(d)
y = 2;                                      % WI_TITLEY
L = d.wi.lnames(d.wminfo.last + 1);
% draw <LevelName>
V_DrawPatch(d, fix((320 - L.width) / 2), y, 0, L.lump);
% draw "Finished!"
y = y + fix((5 * L.height) / 4);
V_DrawPatch(d, fix((320 - d.wi.finished.width) / 2), y, 0, d.wi.finished.lump);
end

% Draws "Entering <LevelName>"
function WI_drawEL(d)
y = 2;                                      % WI_TITLEY
% draw "Entering"
V_DrawPatch(d, fix((320 - d.wi.entering.width) / 2), y, 0, d.wi.entering.lump);
% draw level
L = d.wi.lnames(d.wminfo.next + 1);
y = y + fix((5 * L.height) / 4);
V_DrawPatch(d, fix((320 - L.width) / 2), y, 0, L.lump);
end

function WI_drawOnLnode(d, n, c)
e = d.wminfo.epsd + 1;
lx = d.wi.lnodes(e, n + 1, 1);
ly = d.wi.lnodes(e, n + 1, 2);
fits = false;
i = 1;
while true
    left = lx - c(i).leftoffset;
    top = ly - c(i).topoffset;
    right = left + c(i).width;
    bottom = top + c(i).height;
    if left >= 0 && right < 320 && top >= 0 && bottom < 200
        fits = true;
    else
        i = i + 1;
    end
    % A lone splat has no second picture. C would read the next variable.
    if fits || i == 3 || i > numel(c), break; end
end
if fits && i < 3
    V_DrawPatch(d, lx, ly, 0, c(i).lump);
else
    % DEBUG
    fprintf('Could not place patch on level %d', n + 1);
end
end

function WI_drawAnimatedBack(d) %#ok<INUSD>
% C's line is if (commercial) return, which tests the enum constant, not gamemode. It is never
% zero, so this source never draws these animations.
end

% Draws a number. If digits > 0, then use that many digits minimum, otherwise only use as many
% as necessary. Returns new x position.
function x = WI_drawNum(d, x, y, n, digits)
fontwidth = d.wi.num(1).width;
if digits < 0
    if ~n
        % make variable-length zeros 1 digit long
        digits = 1;
    else
        % figure out # of digits in #
        digits = 0;
        temp = n;
        while temp
            temp = fix(temp / 10);
            digits = digits + 1;
        end
    end
end

neg = n < 0;
if neg
    n = -n;
end

% if non-number, do not draw it
if n == 1994
    x = 0;
    return;
end

% draw the new number
while digits > 0
    digits = digits - 1;
    x = x - fontwidth;
    V_DrawPatch(d, x, y, 0, d.wi.num(mod(n, 10) + 1).lump);
    n = fix(n / 10);
end

% draw a minus sign if necessary
if neg
    x = x - 8;
    V_DrawPatch(d, x, y, 0, d.wi.wiminus.lump);
end
end

function WI_drawPercent(d, x, y, p)
if p < 0
    return;
end
V_DrawPatch(d, x, y, 0, d.wi.percent.lump);
WI_drawNum(d, x, y, p, -1);
end

% Display level completion time and par, or "sucks" message if overflow.
function WI_drawTime(d, x, y, t)
if t < 0
    return;
end
if t <= 61 * 59
    dv = 1;
    while true
        n = mod(fix(t / dv), 60);
        x = WI_drawNum(d, x, y, n, 2) - d.wi.colon.width;
        dv = dv * 60;
        % draw
        if dv == 60 || fix(t / dv)
            V_DrawPatch(d, x, y, 0, d.wi.colon.lump);
        end
        if ~fix(t / dv), break; end
    end
else
    % "sucks"
    V_DrawPatch(d, x - d.wi.sucks.width, y, 0, d.wi.sucks.lump);
end
end

function WI_drawShowNextLoc(d)
WI_slamBackground(d);
% draw animated background
WI_drawAnimatedBack(d);
wbs = d.wminfo;
if ~strcmp(d.gamemode, 'commercial')
    if wbs.epsd > 2
        WI_drawEL(d);
        return;
    end
    if wbs.last == 8
        last = wbs.next - 1;
    else
        last = wbs.last;
    end
    % draw a splat on taken cities.
    for i = 0:last
        WI_drawOnLnode(d, i, d.wi.splat);
    end
    % splat the secret level?
    if wbs.didsecret
        WI_drawOnLnode(d, 8, d.wi.splat);
    end
    % draw flashing ptr
    if d.wi.snl_pointeron
        WI_drawOnLnode(d, wbs.next, d.wi.yah);
    end
end
% draws which level you are entering..
if ~strcmp(d.gamemode, 'commercial') || wbs.next ~= 30
    WI_drawEL(d);
end
end

function WI_drawNoState(d)
d.wi.snl_pointeron = true;
WI_drawShowNextLoc(d);
end

function WI_drawDeathmatchStats(d)
wi = d.wi;
WI_slamBackground(d);
% draw animated background
WI_drawAnimatedBack(d);
WI_drawLF(d);
% draw stat titles (top line)
V_DrawPatch(d, 269 - fix(wi.total.width / 2), 68 - 33 + 10, 0, wi.total.lump);
V_DrawPatch(d, 10, 100, 0, wi.killers.lump);
V_DrawPatch(d, 5, 50, 0, wi.victims.lump);
% draw P?
x = 42 + 40;
y = 68;
for i = 1:4
    if d.playeringame(i)
        pw = fix(wi.p(i).width / 2);
        V_DrawPatch(d, x - pw, 68 - 33, 0, wi.p(i).lump);
        V_DrawPatch(d, 42 - pw, y, 0, wi.p(i).lump);
        if i - 1 == wi.me
            V_DrawPatch(d, x - pw, 68 - 33, 0, wi.bstar.lump);
            V_DrawPatch(d, 42 - pw, y, 0, wi.star.lump);
        end
    end
    x = x + 40;
    y = y + 33;
end
% draw stats
y = 68 + 10;
w = wi.num(1).width;
for i = 1:4
    x = 42 + 40;
    if d.playeringame(i)
        for j = 1:4
            if d.playeringame(j)
                WI_drawNum(d, x + w, y, wi.dm_frags(i, j), 2);
            end
            x = x + 40;
        end
        WI_drawNum(d, 269 + w, y, wi.dm_totals(i), 2);
    end
    y = y + 33;
end
end

function WI_drawNetgameStats(d)
wi = d.wi;
pwidth = wi.percent.width;
statsx = 32 + fix(wi.star.width / 2) + 32 * double(~wi.dofrags);   % NG_STATSX
WI_slamBackground(d);
% draw animated background
WI_drawAnimatedBack(d);
WI_drawLF(d);
% draw stat titles (top line)
V_DrawPatch(d, statsx + 64 - wi.kills.width, 50, 0, wi.kills.lump);
V_DrawPatch(d, statsx + 2 * 64 - wi.items.width, 50, 0, wi.items.lump);
V_DrawPatch(d, statsx + 3 * 64 - wi.secret.width, 50, 0, wi.secret.lump);
if wi.dofrags
    V_DrawPatch(d, statsx + 4 * 64 - wi.frags.width, 50, 0, wi.frags.lump);
end
% draw stats
y = 50 + wi.kills.height;
for i = 1:4
    if ~d.playeringame(i)
        continue;
    end
    x = statsx;
    V_DrawPatch(d, x - wi.p(i).width, y, 0, wi.p(i).lump);
    if i - 1 == wi.me
        V_DrawPatch(d, x - wi.p(i).width, y, 0, wi.star.lump);
    end
    x = x + 64;
    WI_drawPercent(d, x - pwidth, y + 10, wi.cnt_kills(i));
    x = x + 64;
    WI_drawPercent(d, x - pwidth, y + 10, wi.cnt_items(i));
    x = x + 64;
    WI_drawPercent(d, x - pwidth, y + 10, wi.cnt_secret(i));
    x = x + 64;
    if wi.dofrags
        WI_drawNum(d, x, y + 10, wi.cnt_frags(i), -1);
    end
    y = y + 33;
end
end

function WI_drawStats(d)
wi = d.wi;
% line height
lh = fix((3 * wi.num(1).height) / 2);
WI_slamBackground(d);
% draw animated background
WI_drawAnimatedBack(d);
WI_drawLF(d);
V_DrawPatch(d, 50, 50, 0, wi.kills.lump);
WI_drawPercent(d, 320 - 50, 50, wi.cnt_kills(1));
V_DrawPatch(d, 50, 50 + lh, 0, wi.items.lump);
WI_drawPercent(d, 320 - 50, 50 + lh, wi.cnt_items(1));
V_DrawPatch(d, 50, 50 + 2 * lh, 0, wi.sp_secret.lump);
WI_drawPercent(d, 320 - 50, 50 + 2 * lh, wi.cnt_secret(1));
V_DrawPatch(d, 16, 200 - 32, 0, wi.time.lump);
WI_drawTime(d, fix(320 / 2) - 16, 200 - 32, wi.cnt_time);
if d.wminfo.epsd < 3
    V_DrawPatch(d, fix(320 / 2) + 16, 200 - 32, 0, wi.par.lump);
    WI_drawTime(d, 320 - 16, 200 - 32, wi.cnt_par);
end
end
