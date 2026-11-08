function HU_Drawer(d)
%HU_DRAWER  Draw the message, the chat line, and the map's title on the automap.
HUlib_drawSText(d, d.w_message);
HUlib_drawIText(d, d.w_chat);
if d.automapactive
    HUlib_drawTextLine(d, d.w_title, false);
end
end
