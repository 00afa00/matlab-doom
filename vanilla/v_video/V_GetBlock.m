function dest = V_GetBlock(d, x, y, scrn, width, height)
%V_GETBLOCK  A linear block of pixels from a screen, row after row, as a uint8 column.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if x < 0 || x + width > 320 || y < 0 || y + height > 200 || scrn < 0 || scrn > 4
    error('doom:V_GetBlock', 'Bad V_DrawBlock');
end
rows = y + 1 : y + height;
cols = x + 1 : x + width;
switch scrn
    case 0, block = d.scr0(rows, cols);
    case 1, block = d.scr1(rows, cols);
    case 2, block = d.scr2(rows, cols);
    case 3, block = d.scr3(rows, cols);
    case 4, block = d.scr4(rows, cols);
end
dest = reshape(block', [], 1);
end
