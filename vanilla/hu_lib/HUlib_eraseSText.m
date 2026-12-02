function s = HUlib_eraseSText(d, s)
%HULIB_ERASESTEXT  Erase the lines. When the widget was just turned off, they all need it.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

on = s.on(d);
for i = 1:s.h
    if s.laston && ~on
        s.l(i).needsupdate = 4;
    end
    s.l(i) = HUlib_eraseTextLine(d, s.l(i));
end
s.laston = on;
end
