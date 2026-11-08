function M_EndGame(d, choice) %#ok<INUSD>
%M_ENDGAME  Selected from the options.
if ~d.usergame
    S_StartSound(d, 0, d.E.sfx_oof);
    return;
end
if d.netgame
    M_StartMessage(d, sprintf('you can''t end a netgame!\n\npress a key.'), [], false);
    return;
end
M_StartMessage(d, sprintf('are you sure you want to end the game?\n\npress y or n.'), @M_EndGameResponse, true);
end
