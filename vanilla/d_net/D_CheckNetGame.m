function D_CheckNetGame(d)
%D_CHECKNETGAME  Single player: one node, player one, one tic per tic.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.consoleplayer = 1;
d.displayplayer = 1;
d.netgame = false;
fprintf('startskill %d  deathmatch: %d  startmap: %d  startepisode: %d\n', ...
    d.startskill, d.deathmatch, d.startmap, d.startepisode);
d.ticdup = 1;
d.playeringame(1) = true;
fprintf('player %d of %d (%d nodes)\n', d.consoleplayer, 1, 1);
end
