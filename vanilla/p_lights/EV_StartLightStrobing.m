function EV_StartLightStrobing(d, line)
%EV_STARTLIGHTSTROBING  Start strobing lights (usually from a trigger).

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

secnum = -1;
while true
    secnum = P_FindSectorFromLineTag(d, line, secnum);
    if secnum < 0
        break;
    end
    sec = secnum + 1;
    if d.sec_specialdata(sec) ~= 0
        continue;
    end

    P_SpawnStrobeFlash(d, sec, d.E.SLOWDARK, 0);
end
end
