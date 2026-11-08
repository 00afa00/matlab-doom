function M_DoSave(d, slot)
%M_DOSAVE  M_Responder calls this when user is finished.
G_SaveGame(d, slot, d.savegamestrings{slot + 1});
M_ClearMenus(d);
% PICK QUICKSAVE SLOT YET?
if d.quickSaveSlot == -2
    d.quickSaveSlot = slot;
end
end
