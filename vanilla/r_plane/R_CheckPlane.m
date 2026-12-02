function pl = R_CheckPlane(d, pl, start, stop)
%R_CHECKPLANE  The same visplane if it can hold this range of columns, otherwise a new copy of it.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

minx = d.pl_minx(pl);
maxx = d.pl_maxx(pl);
if start < minx
    intrl = minx;
    unionl = start;
else
    unionl = minx;
    intrl = start;
end

if stop > maxx
    intrh = maxx;
    unionh = stop;
else
    unionh = maxx;
    intrh = stop;
end

free = true;
for x = intrl:intrh
    if d.pl_top(x + 2, pl) ~= 255
        free = false;
        break;
    end
end

if free
    d.pl_minx(pl) = unionl;
    d.pl_maxx(pl) = unionh;

    % use the same one
    return;
end

% make a new visplane
last = d.lastvisplane + 1;
d.lastvisplane = last;
d.pl_height(last) = d.pl_height(pl);
d.pl_picnum(last) = d.pl_picnum(pl);
d.pl_lightlevel(last) = d.pl_lightlevel(pl);

pl = last;
d.pl_minx(pl) = start;
d.pl_maxx(pl) = stop;

d.pl_top(:, pl) = 255;
end
