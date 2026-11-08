function M_NewGame(d, choice) %#ok<INUSD>
%M_NEWGAME  Selected from DOOM menu.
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
