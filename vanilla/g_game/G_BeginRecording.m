function G_BeginRecording(d)
%G_BEGINRECORDING  Write the demo's header.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.demodata(1:13) = uint8([d.E.VERSION, d.gameskill, d.gameepisode, d.gamemap, d.deathmatch, ...
    d.respawnparm, d.fastparm, d.nomonsters, d.consoleplayer - 1, double(d.playeringame(:)')]);
d.demo_p = 13;
end
