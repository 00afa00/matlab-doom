function AM_Start(d)
%AM_START  Open the automap.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~d.am_stopped
    AM_Stop(d);
end
d.am_stopped = false;
if d.am_lastlevel ~= d.gamemap || d.am_lastepisode ~= d.gameepisode
    AM_LevelInit(d);
    d.am_lastlevel = d.gamemap;
    d.am_lastepisode = d.gameepisode;
end
AM_initVariables(d);
AM_loadPics(d);
end

function AM_initVariables(d)
ev_keyup = 1;
AM_MSGENTERED = 97 * 16777216 + 109 * 65536 + 101 * 256;

d.automapactive = true;

d.f_oldloc_x = d.E.MAXINT;
d.amclock = 0;
d.am_lightlev = 0;

d.m_paninc_x = 0;
d.m_paninc_y = 0;
d.ftom_zoommul = 65536;
d.mtof_zoommul = 65536;

d.m_w = FixedMul(wrap32(d.f_w * 65536), d.scale_ftom);
d.m_h = FixedMul(wrap32(d.f_h * 65536), d.scale_ftom);

% find player to center on initially
pnum = d.consoleplayer;
if ~d.playeringame(pnum)
    pnum = 1;
    while pnum <= 4 && ~d.playeringame(pnum)
        pnum = pnum + 1;
    end
end

d.am_plr = pnum;
mo = d.pl_mo(pnum);
d.m_x = wrap32(d.mo_x(mo) - fix(d.m_w / 2));
d.m_y = wrap32(d.mo_y(mo) - fix(d.m_h / 2));
AM_changeWindowLoc(d);

% for saving & restoring
d.old_m_x = d.m_x;
d.old_m_y = d.m_y;
d.old_m_w = d.m_w;
d.old_m_h = d.m_h;

% inform the status bar of the change
ST_Responder(d, struct('type', ev_keyup, 'data1', AM_MSGENTERED, 'data2', 0, 'data3', 0));
end

function AM_loadPics(d)
d.marknums = zeros(1, 10);
for i = 0:9
    d.marknums(i + 1) = W_GetNumForName(d, sprintf('AMMNUM%d', i));
end
end

function AM_LevelInit(d)
% should be called at the start of every level. right now, i figure it out myself
d.am_leveljuststarted = 0;

d.f_x = 0;
d.f_y = 0;
d.f_w = d.finit_width;
d.f_h = d.finit_height;

AM_clearMarks(d);

AM_findMinMaxBoundaries(d);
d.scale_mtof = FixedDiv(d.min_scale_mtof, 45875);     % (int) (0.7*FRACUNIT)
if d.scale_mtof > d.max_scale_mtof
    d.scale_mtof = d.min_scale_mtof;
end
d.scale_ftom = FixedDiv(65536, d.scale_mtof);
end

function AM_findMinMaxBoundaries(d)
% Determines bounding box of all vertices, sets global variables controlling zoom range.
PLAYERRADIUS = 16 * 65536;
minx = d.E.MAXINT;
miny = d.E.MAXINT;
maxx = -d.E.MAXINT;
maxy = -d.E.MAXINT;
vx = d.vx;
vy = d.vy;
for i = 1:d.numvertexes
    if vx(i) < minx
        minx = vx(i);
    elseif vx(i) > maxx
        maxx = vx(i);
    end

    if vy(i) < miny
        miny = vy(i);
    elseif vy(i) > maxy
        maxy = vy(i);
    end
end
d.min_x = minx;
d.min_y = miny;
d.max_x = maxx;
d.max_y = maxy;

d.max_w = wrap32(maxx - minx);
d.max_h = wrap32(maxy - miny);

d.min_w = 2 * PLAYERRADIUS;     % const? never changed?
d.min_h = 2 * PLAYERRADIUS;

a = FixedDiv(wrap32(d.f_w * 65536), d.max_w);
b = FixedDiv(wrap32(d.f_h * 65536), d.max_h);

if a < b
    d.min_scale_mtof = a;
else
    d.min_scale_mtof = b;
end
d.max_scale_mtof = FixedDiv(wrap32(d.f_h * 65536), 2 * PLAYERRADIUS);
end
