function it = HUlib_eraseIText(d, it)
%HULIB_ERASEITEXT  Erase the line. When the widget was just turned off, it needs it.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

on = it.on(d);
if it.laston && ~on
    it.l.needsupdate = 4;
end
it.l = HUlib_eraseTextLine(d, it.l);
it.laston = on;
end
