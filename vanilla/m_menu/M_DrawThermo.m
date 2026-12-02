function M_DrawThermo(d, x, y, thermWidth, thermDot)
%M_DRAWTHERMO  A slider.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

xx = x;
V_DrawPatchDirect(d, xx, y, 0, 'M_THERML');
xx = xx + 8;
for i = 1:thermWidth
    V_DrawPatchDirect(d, xx, y, 0, 'M_THERMM');
    xx = xx + 8;
end
V_DrawPatchDirect(d, xx, y, 0, 'M_THERMR');
V_DrawPatchDirect(d, (x + 8) + thermDot * 8, y, 0, 'M_THERMO');
end
