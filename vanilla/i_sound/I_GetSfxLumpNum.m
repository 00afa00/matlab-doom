function lump = I_GetSfxLumpNum(d, sfx)
%I_GETSFXLUMPNUM  The lump of a sound, DSPISTOL if the WAD has none. 0 in a test, as the reference.
%   Doom II's sounds are asked for by name even with shareware. C's getsfx has the same fallback.
if d.fakeclock
    lump = 0;
    return;
end
lump = W_CheckNumForName(d, ['ds' d.sfx_name{sfx + 1}]);
if lump == -1
    lump = W_GetNumForName(d, 'dspistol');
end
end
