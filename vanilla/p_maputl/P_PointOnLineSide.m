function s = P_PointOnLineSide(d, x, y, ln)
%P_POINTONLINESIDE  Which side of a line a point is on: 0 front, 1 back.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

v1 = d.ln_v1(ln);
ldx = d.ln_dx(ln);
ldy = d.ln_dy(ln);
if ldx == 0
    if x <= d.vx(v1)
        s = double(ldy > 0);
    else
        s = double(ldy < 0);
    end
    return;
end
if ldy == 0
    if y <= d.vy(v1)
        s = double(ldx < 0);
    else
        s = double(ldx > 0);
    end
    return;
end
dx = wrap32(x - d.vx(v1));
dy = wrap32(y - d.vy(v1));
left = FixedMul(floor(ldy / 65536), dx);
right = FixedMul(dy, floor(ldx / 65536));
if right < left
    s = 0;      % front side
else
    s = 1;      % back side
end
end
