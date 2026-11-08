function M_LoadSelect(d, choice)
%M_LOADSELECT  User wants to load this game.
G_LoadGame(d, G_SaveName(d, choice));
M_ClearMenus(d);
end
