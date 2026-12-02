function origin = S_ButtonOrigin(i)
%S_BUTTONORIGIN  The origin for C's (mobj_t *)&buttonlist[i].soundorg, with i from 1 to 16.
%   This is not a sector's origin, it is the address of the pointer inside the button.
%   S_OriginXY reads the x and y that C finds at that address.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

origin = -1000000 - i;
end
