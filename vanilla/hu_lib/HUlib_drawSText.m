function HUlib_drawSText(d, s)
%HULIB_DRAWSTEXT  Draw the lines, newest first, if the widget is on.
if ~s.on(d)
    return;     % if not on, don't draw
end

% draw everything
for i = 0:s.h - 1
    idx = s.cl - i;
    if idx < 0
        idx = idx + s.h;    % handle queue of lines
    end
    % need a decision made here on whether to skip the draw
    HUlib_drawTextLine(d, s.l(idx + 1), false);     % no cursor, please
end
end
