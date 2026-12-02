function box = M_ClearBox()
%M_CLEARBOX  An empty bounding box: [top bottom left right].

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

box = [-2147483648 2147483647 2147483647 -2147483648];
end
