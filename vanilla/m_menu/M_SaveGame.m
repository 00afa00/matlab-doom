function M_SaveGame(d, choice) %#ok<INUSD>
%M_SAVEGAME  Selected from DOOM menu.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~d.usergame
    M_StartMessage(d, sprintf('you can''t save if you aren''t playing!\n\npress a key.'), [], false);
    return;
end
if d.gamestate ~= d.E.GS_LEVEL
    return;
end
M_SetupNextMenu(d, 'SaveDef');
M_ReadSaveStrings(d);
end
