function [t, added] = HUlib_addCharToTextLine(d, t, ch) %#ok<INUSL>
%HULIB_ADDCHARTOTEXTLINE  Add a character, if the line has room for it. HU_MAXLINELENGTH is 80.

% Based on Doom's C source (linuxdoom-1.10), Copyright (C) 1993-1996 by id Software, Inc.
% Changed: translated to MATLAB and adapted for matlab-doom, 2026-11-05.
% Free software under the GNU General Public License version 2, with no warranty. See COPYING.

if t.len == 80
    added = false;
else
    t.len = t.len + 1;
    t.l(t.len) = double(ch);
    t.needsupdate = 4;
    added = true;
end
end
