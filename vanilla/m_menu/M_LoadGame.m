function M_LoadGame(d, choice) %#ok<INUSD>
%M_LOADGAME  Selected from DOOM menu.
if d.netgame
    M_StartMessage(d, sprintf('you can''t do load while in a net game!\n\npress a key.'), [], false);
    return;
end
M_SetupNextMenu(d, 'LoadDef');
M_ReadSaveStrings(d);
end
