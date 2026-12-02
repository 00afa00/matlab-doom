function ST_Drawer(d, fullscreen, refresh)
%ST_DRAWER  Draw the status bar. Updates only what changed, unless a refresh is due.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.st_statusbaron = ~fullscreen || d.automapactive;
d.st_firsttime = d.st_firsttime || refresh;

% Do red-/gold-shifts from damage/items
ST_doPaletteStuff(d);

if d.st_firsttime
    % If just after ST_Start(), refresh all
    ST_doRefresh(d);
else
    % Otherwise, update as little as possible
    ST_drawWidgets(d, false);
end
end

function ST_doPaletteStuff(d)
STARTREDPALS = 1;
STARTBONUSPALS = 9;
NUMREDPALS = 8;
NUMBONUSPALS = 4;
RADIATIONPAL = 13;
E = d.E;
p = d.st_plyr;

cnt = d.pl_damagecount(p);

if d.pl_powers(p, E.pw_strength + 1) ~= 0
    % slowly fade the berzerk out
    bzc = 12 - floor(d.pl_powers(p, E.pw_strength + 1) / 64);
    if bzc > cnt
        cnt = bzc;
    end
end

if cnt ~= 0
    palette = floor((cnt + 7) / 8);
    if palette >= NUMREDPALS
        palette = NUMREDPALS - 1;
    end
    palette = palette + STARTREDPALS;
elseif d.pl_bonuscount(p) ~= 0
    palette = floor((d.pl_bonuscount(p) + 7) / 8);
    if palette >= NUMBONUSPALS
        palette = NUMBONUSPALS - 1;
    end
    palette = palette + STARTBONUSPALS;
elseif d.pl_powers(p, E.pw_ironfeet + 1) > 4 * 32 || bitand(d.pl_powers(p, E.pw_ironfeet + 1), 8) ~= 0
    palette = RADIATIONPAL;
else
    palette = 0;
end

if palette ~= d.st_palette
    d.st_palette = palette;
    pal = W_CacheLumpNum(d, d.lu_palette);
    I_SetPalette(d, pal(palette * 768 + 1 : palette * 768 + 768));
end
end

function ST_drawWidgets(d, refresh)
% used by w_arms[] widgets
d.st_armson = d.st_statusbaron && ~d.deathmatch;

% used by w_frags widget
d.st_fragson = d.deathmatch && d.st_statusbaron;

d.w_ready = STlib_updateNum(d, d.w_ready, refresh);

for i = 1:4
    d.w_ammo(i) = STlib_updateNum(d, d.w_ammo(i), refresh);
    d.w_maxammo(i) = STlib_updateNum(d, d.w_maxammo(i), refresh);
end

d.w_health = STlib_updatePercent(d, d.w_health, refresh);
d.w_armor = STlib_updatePercent(d, d.w_armor, refresh);

d.w_armsbg = STlib_updateBinIcon(d, d.w_armsbg, refresh);

for i = 1:6
    d.w_arms(i) = STlib_updateMultIcon(d, d.w_arms(i), refresh);
end

d.w_faces = STlib_updateMultIcon(d, d.w_faces, refresh);

for i = 1:3
    d.w_keyboxes(i) = STlib_updateMultIcon(d, d.w_keyboxes(i), refresh);
end

d.w_frags = STlib_updateNum(d, d.w_frags, refresh);
end

function ST_doRefresh(d)
d.st_firsttime = false;

% draw status bar background to off-screen buff
ST_refreshBackground(d);

% and refresh all widgets
ST_drawWidgets(d, true);
end

function ST_refreshBackground(d)
if d.st_statusbaron
    V_DrawPatch(d, 0, 0, 4, d.st_sbar);

    if d.netgame
        V_DrawPatch(d, 143, 0, 4, d.st_faceback);
    end

    V_CopyRect(d, 0, 0, 4, 320, 32, 0, 168, 0);
end
end
