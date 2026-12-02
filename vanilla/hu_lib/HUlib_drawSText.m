function HUlib_drawSText(d, s)
%HULIB_DRAWSTEXT  Draw the lines, newest first, if the widget is on.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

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
