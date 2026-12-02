function R_VideoErase(d, ofs, count)
%R_VIDEOERASE  Copy count bytes from screen 1 to screen 0, at the offset ofs in C's row order.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if count <= 0, return; end
lin = ofs : ofs + count - 1;
row = floor(lin / 320);
ind = (lin - row * 320) * 200 + row + 1;
d.scr0(ind) = d.scr1(ind);
end
