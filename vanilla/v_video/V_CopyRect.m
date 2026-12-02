function V_CopyRect(d, srcx, srcy, srcscrn, width, height, destx, desty, destscrn)
%V_COPYRECT  Copy a rectangle from one screen to another.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if srcx < 0 || srcx + width > 320 || srcy < 0 || srcy + height > 200 ...
        || destx < 0 || destx + width > 320 || desty < 0 || desty + height > 200 ...
        || srcscrn < 0 || srcscrn > 4 || destscrn < 0 || destscrn > 4
    error('doom:V_CopyRect', 'Bad V_CopyRect');
end
if width <= 0 || height <= 0, return; end
rows = srcy + 1 : srcy + height;
cols = srcx + 1 : srcx + width;
switch srcscrn
    case 0, block = d.scr0(rows, cols);
    case 1, block = d.scr1(rows, cols);
    case 2, block = d.scr2(rows, cols);
    case 3, block = d.scr3(rows, cols);
    case 4, block = d.scr4(rows, cols);
end
rows = desty + 1 : desty + height;
cols = destx + 1 : destx + width;
switch destscrn
    case 0, d.scr0(rows, cols) = block;
    case 1, d.scr1(rows, cols) = block;
    case 2, d.scr2(rows, cols) = block;
    case 3, d.scr3(rows, cols) = block;
    case 4, d.scr4(rows, cols) = block;
end
end
