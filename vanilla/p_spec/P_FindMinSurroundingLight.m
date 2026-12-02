function min = P_FindMinSurroundingLight(d, sector, max)
%P_FINDMINSURROUNDINGLIGHT  Minimum light from an adjacent sector.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

min = max;
for i = 0:d.sec_linecount(sector) - 1
    line = d.sec_linelist(d.sec_linestart(sector) + i);
    check = getNextSector(d, line, sector);

    if check == 0
        continue;
    end

    if d.sec_lightlevel(check) < min
        min = d.sec_lightlevel(check);
    end
end
end
