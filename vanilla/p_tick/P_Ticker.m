function P_Ticker(d)
%P_TICKER  One tic of the game world.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.paused, return; end
% Pause if in the menu and at least one tic has been run.
if ~d.netgame && d.menuactive && ~d.demoplayback && d.pl_viewz(d.consoleplayer) ~= 1
    return;
end
for i = 1:4
    if d.playeringame(i), P_PlayerThink(d, i); end
end
P_RunThinkers(d);
P_UpdateSpecials(d);
P_RespawnSpecials(d);
d.leveltime = d.leveltime + 1;
end
