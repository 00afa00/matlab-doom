function S_Start(d)
%S_START  Per level startup: kills playing sounds, and changes the music.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

E = d.E;

% Kill all playing sounds at start of level.
for cnum = 1:d.numChannels
    if d.ch_sfx(cnum)
        S_StopChannel(d, cnum);
    end
end

% Start new music for the level.
d.mus_paused = false;

if strcmp(d.gamemode, 'commercial')
    mnum = E.mus_runnin + d.gamemap - 1;
elseif d.gameepisode < 4
    mnum = E.mus_e1m1 + (d.gameepisode - 1) * 9 + d.gamemap - 1;
else
    spmus = [E.mus_e3m4 E.mus_e3m2 E.mus_e3m3 E.mus_e1m5 E.mus_e2m7 E.mus_e2m4 E.mus_e2m6 E.mus_e2m5 E.mus_e1m9];
    mnum = spmus(d.gamemap);
end

S_ChangeMusic(d, mnum, true);

d.nextcleanup = 15;
end
