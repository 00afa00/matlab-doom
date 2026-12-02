function dist = R_PointToDist(d, x, y)
%R_POINTTODIST  Distance from the view point to a point.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

dx = abs(wrap32(x - d.viewx));
dy = abs(wrap32(y - d.viewy));
if dy > dx
    temp = dx;
    dx = dy;
    dy = temp;
end
if dx == 0
    % FixedDiv saturates and C reads far outside tantoangle. Keep inside the table.
    k = 2048;
else
    k = floor(FixedDiv(dy, dx) / 32);
end
angle = floor(mod(d.tantoangle(k + 1) + 1073741824, 4294967296) / 524288);
% use as cosine
dist = FixedDiv(dx, d.finesine(angle + 1));
end
