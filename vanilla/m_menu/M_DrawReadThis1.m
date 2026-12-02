function M_DrawReadThis1(d)
%M_DRAWREADTHIS1  Read This! page 1.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.inhelpscreens = true;
switch d.gamemode
    case 'commercial'
        V_DrawPatchDirect(d, 0, 0, 0, 'HELP');
    case {'shareware', 'registered', 'retail'}
        V_DrawPatchDirect(d, 0, 0, 0, 'HELP1');
end
end
