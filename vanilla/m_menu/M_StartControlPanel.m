function M_StartControlPanel(d)
%M_STARTCONTROLPANEL  Intro might call this repeatedly.
if d.menuactive
    return;
end
d.menuactive = true;
d.currentMenu = 'MainDef';                  % JDC
d.itemOn = d.menus.MainDef.lastOn;          % JDC
end
