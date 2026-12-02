function G_DoNewGame(d)
%G_DONEWGAME  Start the game asked for.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.demoplayback = false;
d.netdemo = false;
d.netgame = false;
d.deathmatch = 0;
d.playeringame(2:4) = false;
d.respawnparm = false;
d.fastparm = false;
d.nomonsters = false;
d.consoleplayer = 1;
G_InitNew(d, d.d_skill, d.d_episode, d.d_map);
d.gameaction = d.E.ga_nothing;
end
