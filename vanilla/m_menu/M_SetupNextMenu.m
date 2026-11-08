function M_SetupNextMenu(d, menudef)
%M_SETUPNEXTMENU  Go to another page.
d.currentMenu = menudef;
d.itemOn = d.menus.(menudef).lastOn;
end
