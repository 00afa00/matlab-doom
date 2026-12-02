function r = P_BlockThingsIterator(d, x, y, func)
%P_BLOCKTHINGSITERATOR  Calls func(d, thing) for the things of a map block, until it returns false.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if x < 0 || y < 0 || x >= d.bmapwidth || y >= d.bmapheight
    r = true;
    return;
end
mobj = d.blocklinks(y * d.bmapwidth + x + 1);
while mobj > 0
    if ~func(d, mobj)
        r = false;
        return;
    end
    % read after the call, as in C, even if func removed the thing
    mobj = d.mo_bnext(mobj);
end
r = true;
end
