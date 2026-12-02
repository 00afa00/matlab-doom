function M_DrawOptions(d)
%M_DRAWOPTIONS  The options page.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

detailNames = {'M_GDHIGH', 'M_GDLOW'};
msgNames = {'M_MSGOFF', 'M_MSGON'};
m = d.menus.OptionsDef;
V_DrawPatchDirect(d, 108, 15, 0, 'M_OPTTTL');
V_DrawPatchDirect(d, m.x + 175, m.y + 16 * 2, 0, detailNames{d.detailLevel + 1});
V_DrawPatchDirect(d, m.x + 120, m.y + 16 * 1, 0, msgNames{d.showMessages + 1});
M_DrawThermo(d, m.x, m.y + 16 * (5 + 1), 10, d.mouseSensitivity);
M_DrawThermo(d, m.x, m.y + 16 * (3 + 1), 9, d.screenSize);
end
