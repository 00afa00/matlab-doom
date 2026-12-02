function r = P_AproxDistance(dx, dy)
%P_APROXDISTANCE  Gives an estimation of distance (not exact).
% abs of the lowest int stays negative in C, which wrap32 keeps.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

dx = wrap32(abs(dx));
dy = wrap32(abs(dy));
if dx < dy
    r = wrap32(dx + dy - floor(dx / 2));
    return;
end
r = wrap32(dx + dy - floor(dy / 2));
end
