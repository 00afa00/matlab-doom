function b = STlib_initBinIcon(d, x, y, i, val, on) %#ok<INUSL>
%STLIB_INITBINICON  A widget showing a picture or nothing.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

b = struct('x', x, 'y', y, 'oldval', 0, 'val', val, 'on', on, 'p', i);
end
