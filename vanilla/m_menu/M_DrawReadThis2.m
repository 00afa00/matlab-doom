function M_DrawReadThis2(d)
%M_DRAWREADTHIS2  Read This! page 2.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

d.inhelpscreens = true;
switch d.gamemode
    case {'retail', 'commercial'}
        % This hack keeps us from having to change menus.
        V_DrawPatchDirect(d, 0, 0, 0, 'CREDIT');
    case {'shareware', 'registered'}
        V_DrawPatchDirect(d, 0, 0, 0, 'HELP2');
end
end
