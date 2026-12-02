function ST_Start(d)
%ST_START  Wake up the status bar for a level.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if isempty(d.st_tallnum)
    if isempty(d.patchcache), V_Init(d); end
    ST_Init(d);     % a test of the game logic alone has no D_DoomMain to do this
end
if ~d.st_stopped
    ST_Stop(d);
end
ST_initData(d);
ST_createWidgets(d);
d.st_stopped = false;
end

function ST_initData(d)
d.st_firsttime = true;
d.st_plyr = d.consoleplayer;

d.st_clock = 0;
d.st_chatstate = 0;         % StartChatState
d.st_gamestate = 1;         % FirstPersonState

d.st_statusbaron = true;
d.st_oldchat = false;
d.st_chat = false;
d.st_cursoron = false;

d.st_faceindex = 0;
d.st_palette = -1;

d.st_oldhealth = -1;

d.oldweaponsowned = d.pl_weaponowned(d.st_plyr, :);

d.keyboxes = [-1 -1 -1];

STlib_init(d);
end

function ST_createWidgets(d)
p = d.st_plyr;
on = @(d) d.st_statusbaron;

% ready weapon ammo. For a weapon with no ammo C points past the end of ammo[], at maxammo[1].
a = d.wi_ammo(d.pl_readyweapon(p) + 1);
if a == d.E.am_noammo
    num = @(d) d.pl_maxammo(p, 2);
else
    num = @(d) d.pl_ammo(p, a + 1);
end
d.w_ready = STlib_initNum(d, 44, 171, d.st_tallnum, num, on, 3);

% the last weapon type
d.w_ready.data = d.pl_readyweapon(p);

% health percentage
d.w_health = STlib_initPercent(d, 90, 171, d.st_tallnum, @(d) d.pl_health(p), on, d.st_tallpercent);

% arms background
d.w_armsbg = STlib_initBinIcon(d, 104, 168, d.st_armsbg, @(d) d.st_notdeathmatch, on);

% weapons owned
for i = 0:5
    w = i + 2;      % the column of weaponowned[i + 1]
    icon = STlib_initMultIcon(d, 111 + rem(i, 3) * 12, 172 + fix(i / 3) * 10, d.st_arms(i + 1, :), ...
        @(d) d.pl_weaponowned(p, w), @(d) d.st_armson);
    if i == 0
        arms = icon;
    else
        arms(i + 1) = icon; %#ok<AGROW>
    end
end
d.w_arms = arms;

% frags sum
d.w_frags = STlib_initNum(d, 138, 171, d.st_tallnum, @(d) d.st_fragscount, @(d) d.st_fragson, 2);

% faces
d.w_faces = STlib_initMultIcon(d, 143, 168, d.st_faces, @(d) d.st_faceindex, on);

% armor percentage - should be colored later
d.w_armor = STlib_initPercent(d, 221, 171, d.st_tallnum, @(d) d.pl_armorpoints(p), on, d.st_tallpercent);

% keyboxes 0-2
boxes = STlib_initMultIcon(d, 239, 171, d.st_keys, @(d) d.keyboxes(1), on);
boxes(2) = STlib_initMultIcon(d, 239, 181, d.st_keys, @(d) d.keyboxes(2), on);
boxes(3) = STlib_initMultIcon(d, 239, 191, d.st_keys, @(d) d.keyboxes(3), on);
d.w_keyboxes = boxes;

% ammo count (all four kinds), and max ammo count
ammoy = [173 179 191 185];
for i = 1:4
    k = i;
    n = STlib_initNum(d, 288, ammoy(i), d.st_shortnum, @(d) d.pl_ammo(p, k), on, 3);
    m = STlib_initNum(d, 314, ammoy(i), d.st_shortnum, @(d) d.pl_maxammo(p, k), on, 3);
    if i == 1
        ammo = n;
        maxammo = m;
    else
        ammo(i) = n; %#ok<AGROW>
        maxammo(i) = m; %#ok<AGROW>
    end
end
d.w_ammo = ammo;
d.w_maxammo = maxammo;
end
