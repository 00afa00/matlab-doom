function s = R_PointOnSegSide(d, x, y, line)
%R_POINTONSEGSIDE  Which side of a seg a point is on: 0 front, 1 back.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

v1 = d.seg_v1(line);
v2 = d.seg_v2(line);
lx = d.vx(v1);
ly = d.vy(v1);
ldx = wrap32(d.vx(v2) - lx);
ldy = wrap32(d.vy(v2) - ly);
if ldx == 0
    if x <= lx
        s = double(ldy > 0);
    else
        s = double(ldy < 0);
    end
    return;
end
if ldy == 0
    if y <= ly
        s = double(ldx < 0);
    else
        s = double(ldx > 0);
    end
    return;
end
dx = wrap32(x - lx);
dy = wrap32(y - ly);
% Try to quickly decide by looking at sign bits.
if xor(xor(xor(ldy < 0, ldx < 0), dx < 0), dy < 0)
    s = double(xor(ldy < 0, dx < 0));
    return;
end
left = FixedMul(floor(ldy / 65536), dx);
right = FixedMul(dy, floor(ldx / 65536));
if right < left
    s = 0;              % front side
else
    s = 1;              % back side
end
end
