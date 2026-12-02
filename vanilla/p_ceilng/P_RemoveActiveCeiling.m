function P_RemoveActiveCeiling(d, c)
%P_REMOVEACTIVECEILING  Remove a ceiling's thinker.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

for i = 1:d.E.MAXCEILINGS
    if d.activeceilings(i) == c
        d.sec_specialdata(d.th_data{d.activeceilings(i)}.sector) = 0;
        P_RemoveThinker(d, d.activeceilings(i));
        d.activeceilings(i) = 0;
        break;
    end
end
end
