function M_EndGameResponse(d, ch)
%M_ENDGAMERESPONSE  The answer to the end game question.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ch ~= double('y')
    return;
end
d.menus.(d.currentMenu).lastOn = d.itemOn;
M_ClearMenus(d);
D_StartTitle(d);
end
