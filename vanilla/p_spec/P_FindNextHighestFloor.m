function m = P_FindNextHighestFloor(d, sec, currentheight)
%P_FINDNEXTHIGHESTFLOOR  Next highest floor in the surrounding sectors, 20 adjoining sectors at most.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

height = currentheight;
heightlist = zeros(1, d.E.MAX_ADJOINING_SECTORS);
h = 0;

for i = 0:d.sec_linecount(sec) - 1
    check = d.sec_linelist(d.sec_linestart(sec) + i);
    other = getNextSector(d, check, sec);

    if other == 0
        continue;
    end

    if d.sec_floorheight(other) > height
        heightlist(h + 1) = d.sec_floorheight(other);
        h = h + 1;
    end

    % Check for overflow. Exit.
    if h >= d.E.MAX_ADJOINING_SECTORS
        fprintf(2, 'Sector with more than 20 adjoining sectors\n');
        break;
    end
end

% Find lowest height in list
if h == 0
    m = currentheight;
    return;
end

m = heightlist(1);

% Range checking?
for i = 1:h - 1
    if heightlist(i + 1) < m
        m = heightlist(i + 1);
    end
end
end
