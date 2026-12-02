function a = R_PointToAngle2(d, x1, y1, x2, y2)
%R_POINTTOANGLE2  Angle between two points. Like Doom, this also moves the view point.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.viewx = x1;
d.viewy = y1;
a = R_PointToAngle(d, x2, y2);
end
