function G_DoWorldDone(d)
%G_DOWORLDDONE  Go on to the next level.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.gamestate = d.E.GS_LEVEL;
d.gamemap = d.wminfo.next + 1;
G_DoLoadLevel(d);
d.gameaction = d.E.ga_nothing;
d.viewactive = true;
end
