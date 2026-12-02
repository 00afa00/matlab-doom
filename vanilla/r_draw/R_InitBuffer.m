function R_InitBuffer(d, width, height)
%R_INITBUFFER  Where the view window lies on the screen. columnofs keeps old values past width,
%   as in C. Rows are y + viewwindowy, so there is no ylookup.
% Handle resize, e.g. smaller view windows with border and/or status bar.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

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
