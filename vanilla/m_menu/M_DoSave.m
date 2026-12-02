function M_DoSave(d, slot)
%M_DOSAVE  M_Responder calls this when user is finished.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

G_SaveGame(d, slot, d.savegamestrings{slot + 1});
M_ClearMenus(d);
% PICK QUICKSAVE SLOT YET?
if d.quickSaveSlot == -2
    d.quickSaveSlot = slot;
end
end
