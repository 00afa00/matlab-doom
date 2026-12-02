function M_QuickSave(d)
%M_QUICKSAVE  Save in the slot picked before, or pick one now.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~d.usergame
    S_StartSound(d, 0, d.E.sfx_oof);
    return;
end
if d.gamestate ~= d.E.GS_LEVEL
    return;
end
if d.quickSaveSlot < 0
    M_StartControlPanel(d);
    M_ReadSaveStrings(d);
    M_SetupNextMenu(d, 'SaveDef');
    d.quickSaveSlot = -2;                   % means to pick a slot now
    return;
end
d.tempstring = sprintf('quicksave over your game named\n\n''%s''?\n\npress y or n.', ...
    d.savegamestrings{d.quickSaveSlot + 1});
M_StartMessage(d, d.tempstring, @M_QuickSaveResponse, true);
end
