function AM_Drawer(d)
%AM_DRAWER  Draw the automap into screen 0.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

BLACK = 0;
GRAYS = 96;
GRAYSRANGE = 16;
GREENS = 112;
GREENRANGE = 16;

if ~d.automapactive
    return;
end

% AM_clearFB. C's memset covers f_w * f_h bytes from the start of the screen.
d.scr0(1:d.f_h, 1:d.f_w) = BLACK;

if d.am_grid
    AM_drawGrid(d, GRAYS + floor(GRAYSRANGE / 2));
end
AM_drawWalls(d);
AM_drawPlayers(d);
if d.am_cheating == 2
    AM_drawThings(d, GREENS, GREENRANGE);
end

% AM_drawCrosshair: a single point for now
k = fix(d.f_w * (d.f_h + 1) / 2);
d.scr0(floor(k / d.f_w) + 1, rem(k, d.f_w) + 1) = GRAYS;

AM_drawMarks(d);

% V_MarkRect has no effect here.
end

function AM_getIslope(ml) %#ok<DEFNU>
% Calculates the slope and slope according to the x-axis of a line segment in map coordinates.
% Nothing calls it, in C either. ml is [ax ay bx by].
dy = ml(2) - ml(4);
dx = ml(3) - ml(1);
if dy == 0
    if dx < 0, islp = -2147483647; else, islp = 2147483647; end %#ok<NASGU>
else
    islp = FixedDiv(dx, dy); %#ok<NASGU>
end
if dx == 0
    if dy < 0, slp = -2147483647; else, slp = 2147483647; end %#ok<NASGU>
else
    slp = FixedDiv(dy, dx); %#ok<NASGU>
end
end

function AM_drawMline(d, ax, ay, bx, by, color)
% Clip lines, draw visible parts of lines.

% AM_clipMline: Cohen-Sutherland, with a slightly faster reject and precalculated slopes.
LEFT = 1;
RIGHT = 2;
BOTTOM = 4;
TOP = 8;
m_x = d.m_x;
m_y = d.m_y;
m_x2 = d.m_x2;
m_y2 = d.m_y2;
f_w = d.f_w;
f_h = d.f_h;
mtof = d.scale_mtof;

outcode1 = 0;
outcode2 = 0;

% do trivial rejects and outcodes
if ay > m_y2
    outcode1 = TOP;
elseif ay < m_y
    outcode1 = BOTTOM;
end

if by > m_y2
    outcode2 = TOP;
elseif by < m_y
    outcode2 = BOTTOM;
end

if outcode1 ~= 0 && outcode1 == outcode2
    return;     % trivially outside
end

if ax < m_x
    outcode1 = outcode1 + LEFT;
elseif ax > m_x2
    outcode1 = outcode1 + RIGHT;
end

if bx < m_x
    outcode2 = outcode2 + LEFT;
elseif bx > m_x2
    outcode2 = outcode2 + RIGHT;
end

if bitand(outcode1, outcode2) ~= 0
    return;     % trivially outside
end

% transform to frame-buffer coordinates. CXMTOF, CYMTOF.
x1 = d.f_x + floor(FixedMul(wrap32(ax - m_x), mtof) / 65536);
y1 = d.f_y + (f_h - floor(FixedMul(wrap32(ay - m_y), mtof) / 65536));
x2 = d.f_x + floor(FixedMul(wrap32(bx - m_x), mtof) / 65536);
y2 = d.f_y + (f_h - floor(FixedMul(wrap32(by - m_y), mtof) / 65536));

outcode1 = DOOUTCODE(x1, y1, f_w, f_h);
outcode2 = DOOUTCODE(x2, y2, f_w, f_h);

if bitand(outcode1, outcode2) ~= 0
    return;
end

while outcode1 ~= 0 || outcode2 ~= 0
    % may be partially inside box. find an outside point
    if outcode1 ~= 0
        outside = outcode1;
    else
        outside = outcode2;
    end

    % clip to each side
    if bitand(outside, TOP) ~= 0
        dy = y1 - y2;
        dx = x2 - x1;
        tx = wrap32(x1 + fix(wrap32(dx * y1) / dy));
        ty = 0;
    elseif bitand(outside, BOTTOM) ~= 0
        dy = y1 - y2;
        dx = x2 - x1;
        tx = wrap32(x1 + fix(wrap32(dx * (y1 - f_h)) / dy));
        ty = f_h - 1;
    elseif bitand(outside, RIGHT) ~= 0
        dy = y2 - y1;
        dx = x2 - x1;
        ty = wrap32(y1 + fix(wrap32(dy * (f_w - 1 - x1)) / dx));
        tx = f_w - 1;
    else    % LEFT
        dy = y2 - y1;
        dx = x2 - x1;
        ty = wrap32(y1 + fix(wrap32(dy * (-x1)) / dx));
        tx = 0;
    end

    if outside == outcode1
        x1 = tx;
        y1 = ty;
        outcode1 = DOOUTCODE(x1, y1, f_w, f_h);
    else
        x2 = tx;
        y2 = ty;
        outcode2 = DOOUTCODE(x2, y2, f_w, f_h);
    end

    if bitand(outcode1, outcode2) ~= 0
        return;     % trivially outside
    end
end

AM_drawFline(d, x1, y1, x2, y2, color);
end

function oc = DOOUTCODE(mx, my, f_w, f_h)
oc = 0;
if my < 0
    oc = 8;     % TOP
elseif my >= f_h
    oc = 4;     % BOTTOM
end
if mx < 0
    oc = oc + 1;    % LEFT
elseif mx >= f_w
    oc = oc + 2;    % RIGHT
end
end

function AM_drawFline(d, ax, ay, bx, by, color)
% Classic Bresenham w/ whatever optimizations needed for speed. The dots of a line have one
% colour, so they are collected and written together.
f_w = d.f_w;
f_h = d.f_h;

% For debugging only
if ax < 0 || ax >= f_w || ay < 0 || ay >= f_h || bx < 0 || bx >= f_w || by < 0 || by >= f_h
    return;
end

dx = bx - ax;
if dx < 0
    adx = -dx;
    sx = -1;
else
    adx = dx;
    sx = 1;
end
xa = 2 * adx;

dy = by - ay;
if dy < 0
    ady = -dy;
    sy = -1;
else
    ady = dy;
    sy = 1;
end
ya = 2 * ady;

x = ax;
y = ay;

if xa > ya
    idx = zeros(1, adx + 1);
    e = ya - fix(xa / 2);
    for k = 1:adx + 1
        idx(k) = x * 200 + y + 1;   % PUTDOT
        if e >= 0
            y = y + sy;
            e = e - xa;
        end
        x = x + sx;
        e = e + ya;
    end
else
    idx = zeros(1, ady + 1);
    e = xa - fix(ya / 2);
    for k = 1:ady + 1
        idx(k) = x * 200 + y + 1;   % PUTDOT
        if e >= 0
            x = x + sx;
            e = e - ya;
        end
        y = y + sy;
        e = e + xa;
    end
end
d.scr0(idx) = color;
end

function AM_drawGrid(d, color)
% Draws flat (floor/ceiling tile) aligned grid lines.
UNIT = 8388608;     % MAPBLOCKUNITS<<FRACBITS

% Figure out start of vertical gridlines
start = d.m_x;
r = rem(wrap32(start - d.bmaporgx), UNIT);
if r ~= 0
    start = start + UNIT - r;
end
stop = wrap32(d.m_x + d.m_w);

% draw vertical gridlines
ay = d.m_y;
by = wrap32(d.m_y + d.m_h);
x = start;
while x < stop
    AM_drawMline(d, x, ay, x, by, color);
    x = x + UNIT;
end

% Figure out start of horizontal gridlines
start = d.m_y;
r = rem(wrap32(start - d.bmaporgy), UNIT);
if r ~= 0
    start = start + UNIT - r;
end
stop = wrap32(d.m_y + d.m_h);

% draw horizontal gridlines
ax = d.m_x;
bx = wrap32(d.m_x + d.m_w);
y = start;
while y < stop
    AM_drawMline(d, ax, y, bx, y, color);
    y = y + UNIT;
end
end

function AM_drawWalls(d)
% Determines visible lines, draws them. This is LineDef based, not LineSeg based.
REDS = 176;
REDRANGE = 16;
GRAYS = 96;
BROWNS = 64;
YELLOWS = 231;
WALLCOLORS = REDS;
WALLRANGE = REDRANGE;
TSWALLCOLORS = GRAYS;
FDWALLCOLORS = BROWNS;
CDWALLCOLORS = YELLOWS;
SECRETWALLCOLORS = WALLCOLORS;
ML_SECRET = 32;
ML_DONTDRAW = 128;      % LINE_NEVERSEE
ML_MAPPED = 256;

cheating = d.am_cheating;
lightlev = d.am_lightlev;
allmap = d.pl_powers(d.am_plr, d.E.pw_allmap + 1) ~= 0;
flags = d.ln_flags;
vx = d.vx;
vy = d.vy;
v1 = d.ln_v1;
v2 = d.ln_v2;
back = d.ln_backsector;
front = d.ln_frontsector;
special = d.ln_special;
floorh = d.sec_floorheight;
ceilh = d.sec_ceilingheight;

for i = 1:d.numlines
    ax = vx(v1(i));
    ay = vy(v1(i));
    bx = vx(v2(i));
    by = vy(v2(i));
    f = flags(i);
    if cheating ~= 0 || bitand(f, ML_MAPPED) ~= 0
        if bitand(f, ML_DONTDRAW) ~= 0 && cheating == 0
            continue;
        end
        if back(i) == 0
            AM_drawMline(d, ax, ay, bx, by, WALLCOLORS + lightlev);
        else
            if special(i) == 39
                % teleporters
                AM_drawMline(d, ax, ay, bx, by, WALLCOLORS + floor(WALLRANGE / 2));
            elseif bitand(f, ML_SECRET) ~= 0    % secret door
                if cheating ~= 0
                    AM_drawMline(d, ax, ay, bx, by, SECRETWALLCOLORS + lightlev);
                else
                    AM_drawMline(d, ax, ay, bx, by, WALLCOLORS + lightlev);
                end
            elseif floorh(back(i)) ~= floorh(front(i))
                AM_drawMline(d, ax, ay, bx, by, FDWALLCOLORS + lightlev);   % floor level change
            elseif ceilh(back(i)) ~= ceilh(front(i))
                AM_drawMline(d, ax, ay, bx, by, CDWALLCOLORS + lightlev);   % ceiling level change
            elseif cheating ~= 0
                AM_drawMline(d, ax, ay, bx, by, TSWALLCOLORS + lightlev);
            end
        end
    elseif allmap
        if bitand(f, ML_DONTDRAW) == 0
            AM_drawMline(d, ax, ay, bx, by, GRAYS + 3);
        end
    end
end
end

function [x, y] = AM_rotate(d, x, y, a)
% Rotation in 2D. Used to rotate player arrow line character.
fine = floor(a / 524288) + 1;
c = d.finecosine(fine);
s = d.finesine(fine);
tmpx = wrap32(FixedMul(x, c) - FixedMul(y, s));
y = wrap32(FixedMul(x, s) + FixedMul(y, c));
x = tmpx;
end

function AM_drawLineCharacter(d, lineguy, scale, angle, color, x, y)
% lineguy has a row [ax ay bx by] for each line.
for i = 1:size(lineguy, 1)
    ax = lineguy(i, 1);
    ay = lineguy(i, 2);

    if scale ~= 0
        ax = FixedMul(scale, ax);
        ay = FixedMul(scale, ay);
    end

    if angle ~= 0
        [ax, ay] = AM_rotate(d, ax, ay, angle);
    end

    ax = wrap32(ax + x);
    ay = wrap32(ay + y);

    bx = lineguy(i, 3);
    by = lineguy(i, 4);

    if scale ~= 0
        bx = FixedMul(scale, bx);
        by = FixedMul(scale, by);
    end

    if angle ~= 0
        [bx, by] = AM_rotate(d, bx, by, angle);
    end

    bx = wrap32(bx + x);
    by = wrap32(by + y);

    AM_drawMline(d, ax, ay, bx, by, color);
end
end

function t = player_arrow()
% A line drawing of the player pointing right, starting from the middle.
R = 1198372;    % (8 * PLAYERRADIUS) / 7
R2 = fix(R / 2);
R4 = fix(R / 4);
R8 = fix(R / 8);
R38 = fix(3 * R / 8);
t = [-R + R8, 0, R, 0           % -----
    R, 0, R - R2, R4            % ----->
    R, 0, R - R2, -R4
    -R + R8, 0, -R - R8, R4     % >---->
    -R + R8, 0, -R - R8, -R4
    -R + R38, 0, -R + R8, R4    % >>--->
    -R + R38, 0, -R + R8, -R4];
end

function t = cheat_player_arrow()
R = 1198372;    % (8 * PLAYERRADIUS) / 7
R2 = fix(R / 2);
R4 = fix(R / 4);
R6 = fix(R / 6);
R7 = fix(R / 7);
R8 = fix(R / 8);
R10 = fix(R / 10);
R32 = fix(R / 32);
R38 = fix(3 * R / 8);
t = [-R + R8, 0, R, 0           % -----
    R, 0, R - R2, R6            % ----->
    R, 0, R - R2, -R6
    -R + R8, 0, -R - R8, R6     % >----->
    -R + R8, 0, -R - R8, -R6
    -R + R38, 0, -R + R8, R6    % >>----->
    -R + R38, 0, -R + R8, -R6
    -R2, 0, -R2, -R6            % >>-d--->
    -R2, -R6, -R2 + R6, -R6
    -R2 + R6, -R6, -R2 + R6, R4
    -R6, 0, -R6, -R6            % >>-dd-->
    -R6, -R6, 0, -R6
    0, -R6, 0, R4
    R6, R4, R6, -R7             % >>-ddt->
    R6, -R7, R6 + R32, -R7 - R32
    R6 + R32, -R7 - R32, R6 + R10, -R7];
end

function t = thintriangle_guy()
% C's doubles become integers by dropping the fraction: .5*R is 32768, .7*R is 45875.
R = 65536;
H = 32768;
S = 45875;
t = [-H, -S, R, 0
    R, 0, -H, S
    -H, S, -H, -S];
end

function AM_drawPlayers(d)
WHITE = 209;
their_colors = [112 96 64 176];     % GREENS, GRAYS, BROWNS, REDS

if ~d.netgame
    mo = d.pl_mo(d.am_plr);
    if d.am_cheating ~= 0
        AM_drawLineCharacter(d, cheat_player_arrow(), 0, d.mo_angle(mo), WHITE, d.mo_x(mo), d.mo_y(mo));
    else
        AM_drawLineCharacter(d, player_arrow(), 0, d.mo_angle(mo), WHITE, d.mo_x(mo), d.mo_y(mo));
    end
    return;
end

for i = 1:4
    if d.deathmatch && ~d.singledemo && i ~= d.am_plr
        continue;
    end

    if ~d.playeringame(i)
        continue;
    end

    if d.pl_powers(i, d.E.pw_invisibility + 1) ~= 0
        color = 246;    % *close* to black
    else
        color = their_colors(i);
    end

    mo = d.pl_mo(i);
    AM_drawLineCharacter(d, player_arrow(), 0, d.mo_angle(mo), color, d.mo_x(mo), d.mo_y(mo));
end
end

function AM_drawThings(d, colors, colorrange) %#ok<INUSD>
guy = thintriangle_guy();
for i = 1:d.numsectors
    t = d.sec_thinglist(i);
    while t > 0
        AM_drawLineCharacter(d, guy, 16 * 65536, d.mo_angle(t), colors + d.am_lightlev, d.mo_x(t), d.mo_y(t));
        t = d.mo_snext(t);
    end
end
end

function AM_drawMarks(d)
mtof = d.scale_mtof;
for i = 1:10
    if d.markpoints_x(i) ~= -1
        w = 5;      % because something's wrong with the wad, i guess
        h = 6;      % because something's wrong with the wad, i guess
        fx = d.f_x + floor(FixedMul(wrap32(d.markpoints_x(i) - d.m_x), mtof) / 65536);
        fy = d.f_y + (d.f_h - floor(FixedMul(wrap32(d.markpoints_y(i) - d.m_y), mtof) / 65536));
        if fx >= d.f_x && fx <= d.f_w - w && fy >= d.f_y && fy <= d.f_h - h
            V_DrawPatch(d, fx, fy, 0, d.marknums(i));
        end
    end
end
end
