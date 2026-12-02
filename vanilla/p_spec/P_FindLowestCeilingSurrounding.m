function height = P_FindLowestCeilingSurrounding(d, sec)
%P_FINDLOWESTCEILINGSURROUNDING  Lowest ceiling in the surrounding sectors.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

height = d.E.MAXINT;

for i = 0:d.sec_linecount(sec) - 1
    check = d.sec_linelist(d.sec_linestart(sec) + i);
    other = getNextSector(d, check, sec);

    if other == 0
        continue;
    end

    if d.sec_ceilingheight(other) < height
        height = d.sec_ceilingheight(other);
    end
end
end
