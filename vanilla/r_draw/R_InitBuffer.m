function R_InitBuffer(d, width, height)
%R_INITBUFFER  Where the view window lies on the screen. columnofs keeps old values past width,
%   as in C. Rows are y + viewwindowy, so there is no ylookup.
% Handle resize, e.g. smaller view windows with border and/or status bar.
d.viewwindowx = floor((320 - width) / 2);

% Column offset. For windows.
d.columnofs(1:width) = d.viewwindowx + (0 : width - 1);

% Same with base row offset.
if width == 320
    d.viewwindowy = 0;
else
    d.viewwindowy = floor((200 - 32 - height) / 2);
end
end
