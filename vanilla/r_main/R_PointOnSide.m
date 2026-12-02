function s = R_PointOnSide(d, x, y, node)
%R_POINTONSIDE  Which side of a BSP node's partition a point is on: 0 front, 1 back.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

ndx = d.nd_dx(node);
ndy = d.nd_dy(node);
if ndx == 0
    if x <= d.nd_x(node)
        s = double(ndy > 0);
    else
        s = double(ndy < 0);
    end
    return;
end
if ndy == 0
    if y <= d.nd_y(node)
        s = double(ndx < 0);
    else
        s = double(ndx > 0);
    end
    return;
end
dx = wrap32(x - d.nd_x(node));
dy = wrap32(y - d.nd_y(node));
% The sign bits decide it quickly, and also when the product below would overflow.
if xor(xor(xor(ndy < 0, ndx < 0), dx < 0), dy < 0)
    s = double(xor(ndy < 0, dx < 0));
    return;
end
left = FixedMul(floor(ndy / 65536), dx);
right = FixedMul(dy, floor(ndx / 65536));
if right < left
    s = 0;
else
    s = 1;
end
end
