function V_DrawPatchDirect(d, x, y, scrn, patch)
%V_DRAWPATCHDIRECT  The same as V_DrawPatch, as in this version of C.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

V_DrawPatch(d, x, y, scrn, patch);
end
