function M_StartControlPanel(d)
%M_STARTCONTROLPANEL  Intro might call this repeatedly.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.menuactive
    return;
end
d.menuactive = true;
d.currentMenu = 'MainDef';                  % JDC
d.itemOn = d.menus.MainDef.lastOn;          % JDC
end
