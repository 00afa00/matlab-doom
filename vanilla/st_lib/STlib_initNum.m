function n = STlib_initNum(d, x, y, pl, num, on, width)
%STLIB_INITNUM  A number widget. pl has the lump numbers of the digits. num and on are
%   function handles of d, standing for C's pointers.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

P = W_CachePatch(d, pl(1));
n = struct('x', x, 'y', y, 'oldnum', 0, 'width', width, 'num', num, 'on', on, 'p', pl, ...
    'w', P.width, 'h', P.height);
end
