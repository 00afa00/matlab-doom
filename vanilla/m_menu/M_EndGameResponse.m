function M_EndGameResponse(d, ch)
%M_ENDGAMERESPONSE  The answer to the end game question.
if ch ~= double('y')
    return;
end
d.menus.(d.currentMenu).lastOn = d.itemOn;
M_ClearMenus(d);
D_StartTitle(d);
end
