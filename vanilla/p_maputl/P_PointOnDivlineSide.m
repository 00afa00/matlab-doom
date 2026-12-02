function s = P_PointOnDivlineSide(x, y, dl)
%P_POINTONDIVLINESIDE  Which side of a divline a point is on: 0 front, 1 back.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if dl.dx == 0
    if x <= dl.x
        s = double(dl.dy > 0);
    else
        s = double(dl.dy < 0);
    end
    return;
end
if dl.dy == 0
    if y <= dl.y
        s = double(dl.dx < 0);
    else
        s = double(dl.dx > 0);
    end
    return;
end
dx = wrap32(x - dl.x);
dy = wrap32(y - dl.y);
% try to quickly decide by looking at sign bits
if xor(xor(xor(dl.dy < 0, dl.dx < 0), dx < 0), dy < 0)
    if xor(dl.dy < 0, dx < 0)
        s = 1;      % (left is negative)
    else
        s = 0;
    end
    return;
end
left = FixedMul(floor(dl.dy / 256), floor(dx / 256));
right = FixedMul(floor(dy / 256), floor(dl.dx / 256));
if right < left
    s = 0;      % front side
else
    s = 1;      % back side
end
end
