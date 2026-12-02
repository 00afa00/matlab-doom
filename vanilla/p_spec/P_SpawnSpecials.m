function P_SpawnSpecials(d)
%P_SPAWNSPECIALS  After the map has been loaded, scan for specials that spawn thinkers.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

episode = 1; %#ok<NASGU>
if W_CheckNumForName(d, 'texture2') >= 0
    episode = 2; %#ok<NASGU>
end

% See if -TIMER needs to be used.
d.levelTimer = false;

i = M_CheckParm(d, '-avg');
if i && d.deathmatch
    d.levelTimer = true;
    d.levelTimeCount = 20 * 60 * 35;
end

i = M_CheckParm(d, '-timer');
if i && d.deathmatch
    d.levelTimer = true;
    d.levelTimeCount = fix(str2double(d.myargv{i + 2})) * 60 * 35;
end

% Init special SECTORs.
for i = 0:d.numsectors - 1
    sector = i + 1;
    if d.sec_special(sector) == 0
        continue;
    end

    switch d.sec_special(sector)
        case 1
            % FLICKERING LIGHTS
            P_SpawnLightFlash(d, sector);

        case 2
            % STROBE FAST
            P_SpawnStrobeFlash(d, sector, E.FASTDARK, 0);

        case 3
            % STROBE SLOW
            P_SpawnStrobeFlash(d, sector, E.SLOWDARK, 0);

        case 4
            % STROBE FAST/DEATH SLIME
            P_SpawnStrobeFlash(d, sector, E.FASTDARK, 0);
            d.sec_special(sector) = 4;

        case 8
            % GLOWING LIGHT
            P_SpawnGlowingLight(d, sector);

        case 9
            % SECRET SECTOR
            d.totalsecret = d.totalsecret + 1;

        case 10
            % DOOR CLOSE IN 30 SECONDS
            P_SpawnDoorCloseIn30(d, sector);

        case 12
            % SYNC STROBE SLOW
            P_SpawnStrobeFlash(d, sector, E.SLOWDARK, 1);

        case 13
            % SYNC STROBE FAST
            P_SpawnStrobeFlash(d, sector, E.FASTDARK, 1);

        case 14
            % DOOR RAISE IN 5 MINUTES
            P_SpawnDoorRaiseIn5Mins(d, sector, i);

        case 17
            P_SpawnFireFlicker(d, sector);
    end
end

% Init line EFFECTs
d.numlinespecials = 0;
for i = 1:d.numlines
    switch d.ln_special(i)
        case 48
            % EFFECT FIRSTCOL SCROLL+
            d.linespeciallist(d.numlinespecials + 1) = i;
            d.numlinespecials = d.numlinespecials + 1;
    end
end

% Init other misc stuff
d.activeceilings = zeros(1, E.MAXCEILINGS);
d.activeplats = zeros(1, E.MAXPLATS);

d.btn_line = zeros(1, E.MAXBUTTONS);
d.btn_where = zeros(1, E.MAXBUTTONS);
d.btn_btexture = zeros(1, E.MAXBUTTONS);
d.btn_btimer = zeros(1, E.MAXBUTTONS);
d.btn_soundorg = zeros(1, E.MAXBUTTONS);

% UNUSED: no horizonal sliders.
end
