function M_QuickLoad(d)
%M_QUICKLOAD  Load the game of the quicksave slot.
if d.netgame
    M_StartMessage(d, sprintf('you can''t quickload during a netgame!\n\npress a key.'), [], false);
    return;
end
if d.quickSaveSlot < 0
    M_StartMessage(d, sprintf('you haven''t picked a quicksave slot yet!\n\npress a key.'), [], false);
    return;
end
d.tempstring = sprintf('do you want to quickload the game named\n\n''%s''?\n\npress y or n.', ...
    d.savegamestrings{d.quickSaveSlot + 1});
M_StartMessage(d, d.tempstring, @M_QuickLoadResponse, true);
end
