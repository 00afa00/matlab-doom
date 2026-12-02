function [x, y] = S_OriginXY(d, origin)
%S_ORIGINXY  What C reads as origin->x and origin->y for a mobj, sector or button origin.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if origin > 0
    x = d.mo_x(origin);
    y = d.mo_y(origin);
elseif origin > -1000000
    x = d.sec_soundorg_x(-origin);
    y = d.sec_soundorg_y(-origin);
else
    % mobj_t has x 12 bytes in and y 16 bytes in. Counted from the soundorg field of a 20 byte
    % button_t, those are the btexture and btimer of the next button in the array.
    i = -origin - 1000000;
    if i < d.E.MAXBUTTONS
        x = d.btn_btexture(i + 1);
        y = d.btn_btimer(i + 1);
    else
        x = 0;      % past the end of the array, which sixteen active buttons would need
        y = 0;
    end
end
end
