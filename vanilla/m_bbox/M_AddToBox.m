function box = M_AddToBox(box, x, y)
%M_ADDTOBOX  Grow a box to hold a point. The "else" is Doom's: the first point sets only
%   left and bottom, so a box of one point is left with top and right still empty.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if x < box(3)
    box(3) = x;
elseif x > box(4)
    box(4) = x;
end
if y < box(2)
    box(2) = y;
elseif y > box(1)
    box(1) = y;
end
end
