function M_NewGame(d, choice) %#ok<INUSD>
%M_NEWGAME  Selected from DOOM menu.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.netgame && ~d.demoplayback
    M_StartMessage(d, sprintf('you can''t start a new game\nwhile in a network game.\n\npress a key.'), [], false);
    return;
end
if strcmp(d.gamemode, 'commercial')
    M_SetupNextMenu(d, 'NewDef');
else
    M_SetupNextMenu(d, 'EpiDef');
end
end
