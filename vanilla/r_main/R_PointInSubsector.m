function ss = R_PointInSubsector(d, x, y)
%R_POINTINSUBSECTOR  The subsector containing a point, found through the BSP tree.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.numnodes == 0
    ss = 1;
    return;
end
n = d.numnodes - 1;
while n < 32768
    node = n + 1;
    n = d.nd_children(node, R_PointOnSide(d, x, y, node) + 1);
end
ss = n - 32768 + 1;
end
