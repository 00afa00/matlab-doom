function M_LoadGame(d, choice) %#ok<INUSD>
%M_LOADGAME  Selected from DOOM menu.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if d.netgame
    M_StartMessage(d, sprintf('you can''t do load while in a net game!\n\npress a key.'), [], false);
    return;
end
M_SetupNextMenu(d, 'LoadDef');
M_ReadSaveStrings(d);
end
