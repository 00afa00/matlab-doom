function G_DoLoadLevel(d)
%G_DOLOADLEVEL  Load the current map.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.skyflatnum = R_FlatNumForName(d, 'F_SKY1');

% DOOM determines the sky texture to be used depending on the current episode, and the game version.
% C also tests gamemode == pack_plut, from another enum, whose number is that of retail. So this
% holds in the retail game too, where every episode gets SKY1.
if strcmp(d.gamemode, 'commercial') || strcmp(d.gamemode, 'retail')
    d.skytexture = R_TextureNumForName(d, 'SKY3');
    if d.gamemap < 12
        d.skytexture = R_TextureNumForName(d, 'SKY1');
    elseif d.gamemap < 21
        d.skytexture = R_TextureNumForName(d, 'SKY2');
    end
end

d.levelstarttic = d.gametic;                % for time calculation

if d.wipegamestate == d.E.GS_LEVEL
    d.wipegamestate = -1;                   % force a wipe
end

d.gamestate = d.E.GS_LEVEL;

for i = 1:4
    if d.playeringame(i) && d.pl_playerstate(i) == d.E.PST_DEAD
        d.pl_playerstate(i) = d.E.PST_REBORN;
    end
    d.pl_frags(i, :) = 0;
end

P_SetupLevel(d, d.gameepisode, d.gamemap, 0, d.gameskill);
d.displayplayer = d.consoleplayer;          % view the guy you are playing
if d.ui_ready
    d.starttime = I_GetTime(d);
end
d.gameaction = d.E.ga_nothing;

% clear cmd building stuff
d.gamekeydown(:) = false;
d.joyxmove = 0;
d.joyymove = 0;
d.mousex = 0;
d.mousey = 0;
d.sendpause = false;
d.sendsave = false;
d.paused = false;
% C clears sizeof(mousebuttons) bytes, and that is a pointer: only the first button goes.
d.mousearray(2) = 0;
d.joyarray(2) = 0;
end
