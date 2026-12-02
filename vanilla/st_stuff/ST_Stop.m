function ST_Stop(d)
%ST_STOP  Put back the normal palette.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.st_stopped
    return;
end
pal = W_CacheLumpNum(d, d.lu_palette);
I_SetPalette(d, pal(1:768));
d.st_stopped = true;
end
