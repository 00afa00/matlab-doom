function P_AddActiveCeiling(d, c)
%P_ADDACTIVECEILING  Add an active ceiling. As in C, it is silently dropped if the array is full.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for i = 1:d.E.MAXCEILINGS
    if d.activeceilings(i) == 0
        d.activeceilings(i) = c;
        return;
    end
end
end
