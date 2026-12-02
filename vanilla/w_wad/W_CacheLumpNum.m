function b = W_CacheLumpNum(d, n)
%W_CACHELUMPNUM  The bytes of a lump, as a uint8 column.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

b = d.wad_bytes(d.lump_pos(n) + 1 : d.lump_pos(n) + d.lump_size(n));
end
