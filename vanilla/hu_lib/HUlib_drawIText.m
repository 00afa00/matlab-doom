function HUlib_drawIText(d, it)
%HULIB_DRAWITEXT  Draw the line with a cursor, if the widget is on.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if ~it.on(d)
    return;
end
HUlib_drawTextLine(d, it.l, true);      % draw the line w/ cursor
end
