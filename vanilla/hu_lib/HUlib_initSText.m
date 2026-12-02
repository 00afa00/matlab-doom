function s = HUlib_initSText(d, x, y, h, font, startchar, on)
%HULIB_INITSTEXT  A scrolling text widget of h lines. on is a function handle of d.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

first = HUlib_initTextLine(d, x, y, font, startchar);
s = struct('l', first, 'h', h, 'cl', 0, 'on', on, 'laston', true);
for i = 1:h - 1
    s.l(i + 1) = HUlib_initTextLine(d, x, y - i * (d.hu_fontheight + 1), font, startchar);
end
end
