function G_LoadGame(d, name)
%G_LOADGAME  Load a game at the next tic. Called by the startup code or the menu task.
d.savename = name;
d.gameaction = d.E.ga_loadgame;
end
