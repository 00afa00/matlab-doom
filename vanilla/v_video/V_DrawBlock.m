function V_DrawBlock(d, x, y, scrn, width, height, src)
%V_DRAWBLOCK  Draw a linear block of pixels, row after row, into a screen.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if x < 0 || x + width > 320 || y < 0 || y + height > 200 || scrn < 0 || scrn > 4
    error('doom:V_DrawBlock', 'Bad V_DrawBlock');
end
if width <= 0 || height <= 0, return; end
block = reshape(uint8(src(1 : width * height)), width, height)';
rows = y + 1 : y + height;
cols = x + 1 : x + width;
switch scrn
    case 0, d.scr0(rows, cols) = block;
    case 1, d.scr1(rows, cols) = block;
    case 2, d.scr2(rows, cols) = block;
    case 3, d.scr3(rows, cols) = block;
    case 4, d.scr4(rows, cols) = block;
end
end
