function HUlib_drawIText(d, it)
%HULIB_DRAWITEXT  Draw the line with a cursor, if the widget is on.
if ~it.on(d)
    return;
end
HUlib_drawTextLine(d, it.l, true);      % draw the line w/ cursor
end
