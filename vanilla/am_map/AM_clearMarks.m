function AM_clearMarks(d)
%AM_CLEARMARKS  No marks on the map.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.markpoints_x(:) = -1;     % means empty
d.markpointnum = 0;
end
