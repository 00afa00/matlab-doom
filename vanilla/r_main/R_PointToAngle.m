function a = R_PointToAngle(d, x, y)
%R_POINTTOANGLE  Angle from the view point to a point, as an unsigned 32-bit number.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

x = wrap32(x - d.viewx);
y = wrap32(y - d.viewy);
if x == 0 && y == 0
    a = 0;
    return;
end
t = d.tantoangle;
if x >= 0
    if y >= 0
        if x > y
            a = t(SlopeDiv(y, x) + 1);                                  % octant 0
        else
            a = 1073741824 - 1 - t(SlopeDiv(x, y) + 1);                 % octant 1
        end
    else
        y = -y;
        if x > y
            a = mod(-t(SlopeDiv(y, x) + 1), 4294967296);                % octant 8
        else
            a = 3221225472 + t(SlopeDiv(x, y) + 1);                     % octant 7
        end
    end
else
    x = -x;
    if y >= 0
        if x > y
            a = 2147483648 - 1 - t(SlopeDiv(y, x) + 1);                 % octant 3
        else
            a = 1073741824 + t(SlopeDiv(x, y) + 1);                     % octant 2
        end
    else
        y = -y;
        if x > y
            a = 2147483648 + t(SlopeDiv(y, x) + 1);                     % octant 4
        else
            a = 3221225472 - 1 - t(SlopeDiv(x, y) + 1);                 % octant 5
        end
    end
end
end
