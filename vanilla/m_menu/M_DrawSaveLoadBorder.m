function M_DrawSaveLoadBorder(d, x, y)
%M_DRAWSAVELOADBORDER  Draw border for the savegame description.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

V_DrawPatchDirect(d, x - 8, y + 7, 0, 'M_LSLEFT');
for i = 1:24
    V_DrawPatchDirect(d, x, y + 7, 0, 'M_LSCNTR');
    x = x + 8;
end
V_DrawPatchDirect(d, x, y + 7, 0, 'M_LSRGHT');
end
