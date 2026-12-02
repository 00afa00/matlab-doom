function i = STlib_initMultIcon(d, x, y, il, inum, on) %#ok<INUSL>
%STLIB_INITMULTICON  A widget showing one of several pictures. il has their lump numbers.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

i = struct('x', x, 'y', y, 'oldinum', -1, 'inum', inum, 'on', on, 'p', il);
end
