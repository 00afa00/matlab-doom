function per = STlib_updatePercent(d, per, refresh)
%STLIB_UPDATEPERCENT  Draw a percent widget. The sign is drawn only on a refresh.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if refresh && per.n.on(d)
    V_DrawPatch(d, per.n.x, per.n.y, 0, per.p);
end
per.n = STlib_updateNum(d, per.n, refresh);
end
