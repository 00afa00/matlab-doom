function M_DrawNewGame(d)
%M_DRAWNEWGAME  The titles of the skill page.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

V_DrawPatchDirect(d, 96, 14, 0, 'M_NEWG');
V_DrawPatchDirect(d, 54, 38, 0, 'M_SKILL');
end
