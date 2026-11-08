function M_SaveGame(d, choice) %#ok<INUSD>
%M_SAVEGAME  Selected from DOOM menu.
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
